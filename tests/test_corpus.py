import copy
import json
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
from corpus import load_corpus, validate_claims, claim_digest, classify_reviews, strip_lean_comments, REVIEW_FIELDS
from sync_reviews import parse_annotation, normalize_issue


class CorpusInvariantTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.claims, cls.sources, cls.modules = load_corpus()

    def test_corpus_links_are_valid(self):
        self.assertGreaterEqual(len(self.claims), 100)
        self.assertEqual(set(c['domain'] for c in self.claims), {'genetics', 'population', 'neuroscience'})
        self.assertEqual(set(c['kind'] for c in self.claims), {'model_theorem', 'empirical_claim'})

    def test_duplicate_claim_rejected(self):
        with self.assertRaisesRegex(ValueError, 'Duplicate claim'):
            validate_claims(self.claims + [self.claims[0]], self.sources, self.modules)

    def test_unknown_source_rejected(self):
        altered = copy.deepcopy(self.claims)
        altered[0]['source_refs'][0]['id'] = 'NOT-A-SOURCE'
        with self.assertRaisesRegex(ValueError, 'unknown source'):
            validate_claims(altered, self.sources, self.modules)

    def test_review_invalidated_when_definition_changes(self):
        c = self.claims[0]
        module = self.modules[c['lean_module']]
        before = claim_digest(c, module, self.sources)
        after = claim_digest(c, module + '\ndef newPremise : Bool := true\n', self.sources)
        self.assertNotEqual(before, after)
        review = {'claim_id':c['id'], 'claim_digest':before, 'reviewer':'researcher', 'url':'https://github.com/owner/repo/issues/1', 'updated_at':'2026-12-09T00:00:00Z', **{f:'uncertain' for f in REVIEW_FIELDS}}
        changed_modules = dict(self.modules)
        changed_modules[c['lean_module']] = module + '\ndef newPremise : Bool := true\n'
        current, stale = classify_reviews([review], self.claims, changed_modules, self.sources)
        self.assertEqual(len(current), 0)
        self.assertEqual(len(stale), 1)

    def test_duplicate_reviewer_only_latest_counts(self):
        c=self.claims[0]
        base={'claim_id':c['id'],'claim_digest':claim_digest(c,self.modules[c['lean_module']],self.sources),'reviewer':'reviewer','url':'https://github.com/owner/repo/issues/1', **{f:'yes' for f in REVIEW_FIELDS}}
        older={**base,'created_at':'2026-12-07T00:00:00Z','updated_at':'2026-12-09T00:00:00Z','comment':'older'}
        newer={**base,'created_at':'2026-12-08T00:00:00Z','updated_at':'2026-12-08T00:00:00Z','comment':'newer'}
        current,stale=classify_reviews([newer,older],self.claims,self.modules,self.sources)
        self.assertEqual([r['comment'] for r in current],['newer'])

    def test_source_replacement_invalidates_review(self):
        c=self.claims[0]
        changed=copy.deepcopy(self.sources)
        sid=c['source_refs'][0]['id']
        next(s for s in changed if s['id']==sid)['url']='https://example.org/a-different-paper'
        self.assertNotEqual(claim_digest(c,self.modules[c['lean_module']],self.sources),claim_digest(c,self.modules[c['lean_module']],changed))

    def test_nested_comments_do_not_hide_forbidden_code(self):
        code='/- outer /- inner -/ outside -/\ntheorem broken : False := by sorry\n-- admit\n'
        stripped=strip_lean_comments(code)
        self.assertIn('by sorry',stripped)
        self.assertNotIn('admit',stripped)
        modules=dict(self.modules)
        modules[next(iter(modules))]+=code
        with self.assertRaisesRegex(ValueError,'forbidden token sorry'):
            validate_claims(self.claims,self.sources,modules)


class AnnotationInputTests(unittest.TestCase):
    def setUp(self):
        self.payload={'schema_version':1,'claim_id':'GEN-001','claim_digest':'a'*64,'comment':'The conditions require review.', **{f:'uncertain' for f in REVIEW_FIELDS}}
        self.body='<!-- biolean-review:v1 -->\n\n```json\n'+json.dumps(self.payload)+'\n```\n'

    def test_json_annotation(self):
        self.assertEqual(parse_annotation(self.body)['claim_id'],'GEN-001')

    def test_json_issue_form_annotation(self):
        body='### Review schema\n\nbiolean-review:v1\n\n### Review JSON\n\n```json\n'+json.dumps(self.payload)+'\n```'
        self.assertEqual(parse_annotation(body)['claim_id'],'GEN-001')

    def test_github_issue_form_annotation(self):
        pairs=[('Review schema','biolean-review:v1'),('Claim ID','GEN-001'),('Claim revision SHA-256','a'*64),('Semantic fidelity','yes'),('Assumptions complete','uncertain'),('Source support','no'),('Biological scope','not_applicable'),('Reasoning and proposed changes','Timing is missing.')]
        body='\n\n'.join('### '+key+'\n\n'+value for key,value in pairs)
        parsed=parse_annotation(body)
        self.assertIsNotNone(parsed)
        self.assertEqual(parsed['source_support'],'no')

    def test_no_marker_or_invalid_choice_rejected(self):
        self.assertIsNone(parse_annotation(self.body.replace('<!-- biolean-review:v1 -->','')))
        invalid=self.body.replace('uncertain','definitely-proven')
        self.assertIsNone(parse_annotation(invalid))

    def test_author_comes_from_github_not_payload(self):
        p={**self.payload,'reviewer':'fake-expert','author_association':'OWNER'}
        body='<!-- biolean-review:v1 -->\n```json\n'+json.dumps(p)+'\n```'
        issue={'body':body,'user':{'login':'actual-author','type':'User'},'number':12,'html_url':'https://github.com/owner/repo/issues/12','created_at':'2026-12-09','updated_at':'2026-12-09','state':'open','labels':[]}
        parsed=normalize_issue(issue,{'GEN-001'})
        self.assertEqual(parsed['reviewer'],'actual-author')
        self.assertEqual(parsed['author_association'],'NONE')
        issue['labels']=[{'name':'invalid'}]
        self.assertIsNone(normalize_issue(issue,{'GEN-001'}))


if __name__ == '__main__': unittest.main()
