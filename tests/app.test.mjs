import test from 'node:test';
import assert from 'node:assert/strict';
import {filterClaims,validateDraft,makeIssueURL,mergeImportedDrafts,reviewFields} from '../web/logic.js';

const claim={id:'NEU-036',title:'Optogenetic orexin stimulation',statement:'Orexin activation shortens wake latency.',explanation:'Under the stated experimental conditions',domain:'neuroscience',kind:'empirical_claim',tags:['orexin'],assumptions:['mice'],claim_digest:'a'.repeat(64),review_status:'unreviewed'};
const draft={claim_id:claim.id,claim_digest:claim.claim_digest,comment:'Limited to a 10 s stimulus; consider α = 0.05.',...Object.fromEntries(reviewFields.map(f=>[f,'uncertain']))};

test('search intersects keywords, domain and type',()=>{
  assert.equal(filterClaims([claim],{query:'orexin mice',domain:'neuroscience',kind:'empirical_claim'}).length,1);
  assert.equal(filterClaims([claim],{query:'orexin',kind:'model_theorem'}).length,0);
});
test('stale or incomplete draft cannot be submitted',()=>{
  assert.equal(validateDraft(draft,claim),true);
  assert.equal(validateDraft({...draft,claim_digest:'b'.repeat(64)},claim),false);
  assert.equal(validateDraft({...draft,source_support:''},claim),false);
});
test('issue URL preserves Unicode text and exact revision',()=>{
  const url=new URL(makeIssueURL('owner/biolean-review',draft,claim));
  assert.equal(url.hostname,'github.com');
  assert.equal(url.pathname,'/owner/biolean-review/issues/new');
  const body=url.searchParams.get('body');
  const data=JSON.parse(body.match(/```json\n([\s\S]*?)\n```/)[1]);
  assert.equal(data.comment,draft.comment);
  assert.equal(data.claim_digest,claim.claim_digest);
});
test('unconnected repository never generates a fake submission URL',()=>{
  assert.throws(()=>makeIssueURL(null,draft,claim),/No GitHub repository/);
  assert.throws(()=>makeIssueURL('https://example.com',draft,claim),/No GitHub repository/);
});
test('import keeps stale status and discards forged reviewer identity',()=>{
  const result=mergeImportedDrafts({},[{...draft,claim_digest:'b'.repeat(64),reviewer:'forged'},null], [claim]);
  assert.equal(result.accepted,1);assert.equal(result.stale,1);
  assert.equal(result.drafts[claim.id].reviewer,undefined);
});
test('very large review cannot silently create truncated issue',()=>{
  assert.throws(()=>makeIssueURL('owner/repo',{...draft,comment:'αβ'.repeat(3500)},claim),/too long/);
});
test('partial drafts survive export/import without becoming submittable',()=>{
  const partial={...draft,source_support:'',biological_scope:'',comment:''};
  const exported=JSON.parse(JSON.stringify({schema_version:1,reviews:[partial]}));
  const restored=mergeImportedDrafts({},exported,[claim]);
  assert.equal(restored.accepted,1);
  assert.equal(restored.drafts[claim.id].source_support,'');
  assert.equal(validateDraft(restored.drafts[claim.id],claim),false);
});
