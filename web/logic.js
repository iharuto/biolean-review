export const reviewFields = ['semantic_fidelity', 'assumptions_complete', 'source_support', 'biological_scope'];
export const choices = ['yes', 'no', 'uncertain', 'not_applicable'];
export const labels = {
  semantic_fidelity: 'The natural-language claim matches the Lean statement',
  assumptions_complete: 'Necessary assumptions and conditions are explicit',
  source_support: 'The cited source supports the attributed claim',
  biological_scope: 'The stated biological scope is appropriate'
};
export const choiceLabels = { yes: 'Yes', no: 'No', uncertain: 'Uncertain', not_applicable: 'Not applicable' };
export const domainLabels = {genetics: 'Genetics', population: 'Population & reactions', neuroscience: 'Neuroscience'};

export function filterClaims(claims, {query = '', domain = '', kind = '', review = ''} = {}, drafts = {}) {
  const terms = query.toLocaleLowerCase().trim().split(/\s+/u).filter(Boolean);
  return claims.filter(c => (!domain || c.domain === domain) && (!kind || c.kind === kind) &&
    (!review || (review === 'draft' ? Boolean(drafts[c.id]) : review === c.review_status)) &&
    terms.every(term => [c.id, c.title, c.statement, c.explanation, ...c.tags, ...c.assumptions].join(' ').toLocaleLowerCase().includes(term)));
}

export function validateDraft(draft, claim) {
  return !!draft && draft.claim_id === claim.id && draft.claim_digest === claim.claim_digest &&
    reviewFields.every(k => choices.includes(draft[k])) && typeof draft.comment === 'string' && draft.comment.trim().length > 0 && draft.comment.length <= 8000;
}

export function reviewPayload(draft, claim) {
  if (!validateDraft(draft, claim)) throw new Error('Complete all four review dimensions and add a rationale. Drafts from an earlier revision require reconfirmation.');
  return {schema_version: 1, claim_id: claim.id, claim_digest: claim.claim_digest, ...Object.fromEntries(reviewFields.map(k => [k, draft[k]])), comment: draft.comment.trim()};
}

export function makeIssueURL(repository, draft, claim) {
  if (!/^[A-Za-z0-9_.-]+\/[A-Za-z0-9_.-]+$/.test(repository || '')) throw new Error('No GitHub repository is configured. You can export the review as JSON.');
  const payload = reviewPayload(draft, claim);
  const body = '<!-- biolean-review:v1 -->\n\n' + '## Review of ' + claim.id + '\n\n' +
    'This review concerns the exact claim and module revision below. Review dimensions are independent opinions, not a proof of biological truth.\n\n```json\n' + JSON.stringify(payload, null, 2) + '\n```\n';
  const params = new URLSearchParams({title: `[Review] ${claim.id} ${claim.title}`, body});
  const url = `https://github.com/${repository}/issues/new?${params}`;
  if (url.length > 7800) throw new Error('This review is too long for a URL. Export it as JSON and paste it into the JSON import issue form.');
  return url;
}

export function mergeImportedDrafts(existing, input, claims) {
  const byId = new Map(claims.map(c => [c.id, c]));
  const incoming = Array.isArray(input) ? input : Array.isArray(input?.reviews) ? input.reviews : [input];
  if (incoming.length > 1000) throw new Error('Import at most 1,000 drafts at a time.');
  const merged = {...existing}; let accepted = 0, stale = 0;
  for (const row of incoming) {
    if (!row || typeof row !== 'object') continue;
    const claim = byId.get(row.claim_id);
    if (!claim || typeof row.comment !== 'string' || row.comment.length > 8000) continue;
    if (!reviewFields.every(k => row[k] === undefined || row[k] === '' || choices.includes(row[k]))) continue;
    if (!/^[a-f0-9]{64}$/.test(row.claim_digest || '')) continue;
    const clean = {schema_version: 1, claim_id: row.claim_id, claim_digest: row.claim_digest, comment: row.comment, ...Object.fromEntries(reviewFields.map(k => [k, row[k] || '']))};
    merged[row.claim_id] = clean;
    accepted++; if (row.claim_digest !== claim.claim_digest) stale++;
  }
  return {drafts: merged, accepted, stale};
}
