import {filterClaims, makeIssueURL, mergeImportedDrafts, reviewPayload, reviewFields, labels, choiceLabels, choices, domainLabels} from './logic.js';

const $ = id => document.getElementById(id);
const esc = value => String(value ?? '').replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const safeURL = value => {try {const u = new URL(value); return u.protocol === 'https:' ? u.href : '#';} catch {return '#';}};
const storageKey = 'biolean-review-drafts-v1';
let corpus, selected, tab = 'overview', drafts = {}, storageOK = true, toastTimeout;
const filters = {query:'', domain:'', kind:'', review:''};
const noSelection = '<div class="empty">No records match the current filters.</div>';

function notify(message) { $('toast').textContent = message; $('toast').hidden = false; clearTimeout(toastTimeout); toastTimeout = setTimeout(() => {$('toast').hidden = true;}, 5500); }
function saveStorage() { try {localStorage.setItem(storageKey, JSON.stringify(drafts)); storageOK = true;} catch {storageOK = false; notify('Local storage is unavailable. Export your drafts as JSON to save them.');} }
function download(name, value, type = 'application/json') { const text = typeof value === 'string' ? value : JSON.stringify(value, null, 2); const url = URL.createObjectURL(new Blob([text], {type})); const a = document.createElement('a'); a.href = url; a.download = name; a.click(); setTimeout(() => URL.revokeObjectURL(url), 1000); }
function currentClaim() { return corpus.claims.find(c => c.id === selected); }
function currentDraft(claim) { return drafts[claim.id] || {schema_version:1, claim_id:claim.id, claim_digest:claim.claim_digest, comment:''}; }
function syncHash() { const hash = '#' + selected + (tab === 'overview' ? '' : '/' + tab); if (location.hash !== hash) history.replaceState(null, '', hash); }
function formalBadge(c) { return c.verification.status === 'theorem_verified' ? '<span class="badge verified">Lean theorem verified</span>' : c.verification.status === 'statement_checked' ? '<span class="badge statement">Lean definition checked</span>' : '<span class="badge statement">Lean verification pending</span>'; }
function reviewBadge(c) { return c.reviews.length ? `<span class="badge">${c.reviews.length} human review${c.reviews.length === 1 ? '' : 's'}</span>` : '<span class="badge unreviewed">No human reviews</span>'; }

function renderList() {
  const results = filterClaims(corpus.claims, filters, drafts);
  $('result-count').textContent = `${results.length} / ${corpus.claims.length}`;
  $('claim-list').innerHTML = results.length ? results.map(c => `<button class="claim-card${c.id === selected ? ' selected' : ''}" data-claim="${esc(c.id)}" aria-pressed="${c.id === selected}"><div class="card-top"><span class="claim-id">${esc(c.id)}</span><span class="kind-label${c.kind === 'empirical_claim' ? ' empirical' : ''}">${c.kind === 'model_theorem' ? 'Model theorem' : 'Empirical specification'}</span></div><h3>${esc(c.title)}</h3><div class="card-bottom"><span>${esc(domainLabels[c.domain])}</span><span>${drafts[c.id] ? '<span class="draft-tag">Draft</span> ' : ''}${c.reviews.length ? c.reviews.length + ' review' + (c.reviews.length === 1 ? '' : 's') : 'No human reviews'}</span></div></button>`).join('') : '<div class="no-results">No records match. Try another keyword or filter.</div>';
  $('claim-list').querySelectorAll('[data-claim]').forEach(button => button.addEventListener('click', () => selectClaim(button.dataset.claim)));
  if (results.length && !results.some(c => c.id === selected)) { selected = results[0].id; renderList(); renderDetail(); }
  else if (!results.length) $('detail').innerHTML = noSelection;
}

function selectClaim(id) { selected = id; renderList(); renderDetail(); }

function overview(c) {
  const empirical = c.kind === 'empirical_claim';
  return `<section class="detail-section"><h3>Interpretation</h3><p>${esc(c.explanation)}</p></section>
    <div class="assumption-box"><h3>Assumptions and conditions</h3><ul>${c.assumptions.map(x => `<li>${esc(x)}</li>`).join('')}</ul></div>
    <section class="detail-section"><h3>Scope and limitations</h3><ul class="limitations">${c.limitations.map(x => `<li>${esc(x)}</li>`).join('')}</ul></section>
    <p class="notice${empirical ? ' amber' : ''}">${empirical ? '<strong>This definition does not prove the experimental result.</strong> It specifies a relation between observations under the stated conditions. Type checking does not establish that actual measurements satisfy it or that it faithfully represents the source.' : '<strong>The proof applies to the stated model.</strong> Its relevance to a biological system depends on the model assumptions and the supporting evidence.'}</p>
    <div class="code-top"><div class="section-label">Lean declaration</div><div class="code-actions"><button class="textbutton" data-action="copy-code">Copy code</button><button class="textbutton" data-action="full-code">View definitions</button></div></div><pre><code>${esc(c.lean_code)}</code></pre><div class="code-info">${esc(c.lean_declaration)}</div>`;
}

function formal(c) {
  const moduleFile = c.lean_module.split('.').at(-1) + '.lean';
  const checked = c.verification.status !== 'unverified';
  return `<section class="detail-section"><h3>${c.kind === 'model_theorem' ? 'Model theorem verification' : 'Empirical specification checking'}</h3><p>${c.kind === 'model_theorem' ? 'Lean checks that the conclusion follows from the formal definitions and assumptions. Fidelity to the natural-language statement and the biological source is assessed separately by reviewers.' : 'The definition describes a proposition about observations and experimental context. No measured dataset or proof that the observations satisfy this proposition is supplied.'}</p></section>
    <p class="notice">${checked ? `Toolchain: ${esc(corpus.verification.toolchain)}<br>Checked: ${esc(new Date(corpus.verification.checked_at).toLocaleString('en-GB', {timeZone:'UTC'}))} UTC<br>Core axiom dependencies: ${c.verification.axioms.length ? esc(c.verification.axioms.join(', ')) : 'none'}<br>The audit rejects unfinished proofs and additional biological axioms.` : 'Lean verification has not completed for this build.'}</p>
    <div class="code-top"><div class="section-label">${esc(c.id)} / Declaration</div><div class="code-actions"><button class="textbutton" data-action="copy-code">Copy code</button><a class="textbutton" download href="./lean/${esc(moduleFile)}">Download module</a></div></div><pre><code>${esc(c.lean_code)}</code></pre>
    <details class="definitions-toggle" open><summary>Complete module, including definitions</summary><p>The module also contains other records. Use your browser's find function to locate a definition.</p><pre><code>${esc(corpus.modules[c.lean_module])}</code></pre></details>
    ${checked ? '<p style="margin-top:16px"><a href="./lean-audit.txt" target="_blank" rel="noopener noreferrer">Axiom audit log</a> · <a href="./verification.json" target="_blank" rel="noopener noreferrer">Verification report</a></p>' : ''}`;
}

function evidence(c) {
  return `<section class="detail-section"><h3>Sources and attribution</h3><p>Each reference identifies the relevant passage and its role. Check whether the source supports the attributed statement and whether the formalization preserves its conditions.</p></section>` + c.source_refs.map(ref => {
    const source = corpus.sources.find(s => s.id === ref.id);
    return `<section class="source-card"><div class="source-meta">${esc(source.id)} · ${esc(source.year)} · ${esc(source.kind)}</div><h4>${esc(source.title)}</h4><span class="role-label">${esc(ref.role.replaceAll('_', ' '))}</span><p><strong>Location:</strong> ${esc(ref.locator)}</p><p>${esc(ref.note)}</p><a href="${esc(safeURL(source.url))}" target="_blank" rel="noopener noreferrer">Open source</a>${source.notes ? `<p class="limitations">${esc(source.notes)}</p>` : ''}</section>`;
  }).join('');
}

function annotation(c) {
  const draft = currentDraft(c), stale = draft.claim_digest !== c.claim_digest;
  return `<div class="review-intro"><div><h3>Review this record</h3><p>Assess each dimension independently. Select “Uncertain” or “Not applicable” when appropriate.</p></div><span class="badge">${drafts[c.id] ? 'Draft saved' : 'No draft'}</span></div>
    ${stale ? '<p class="notice amber">This draft refers to an earlier revision. Recheck the record and confirm the current revision before submitting.</p><button id="adopt-revision" class="secondarybutton" style="margin-top:12px">Confirm current revision</button>' : ''}
    <form id="review-form">${reviewFields.map((field, i) => `<fieldset class="review-question"><legend>${i + 1}. ${esc(labels[field])}</legend><div class="choice-row">${choices.map(value => `<label><input type="radio" name="${field}" value="${value}"${draft[field] === value ? ' checked' : ''}><span>${esc(choiceLabels[value])}</span></label>`).join('')}</div></fieldset>`).join('')}
    <label class="comment-label" for="review-comment">Rationale and proposed corrections <span class="limitations">(required)</span></label><textarea id="review-comment" name="comment" maxlength="8000" placeholder="Identify the assumptions, source passages, or definitions you checked. Describe missing conditions or propose specific corrections.">${esc(draft.comment)}</textarea>
    <p class="save-hint" id="save-hint">${storageOK ? 'Drafts are saved in this browser. They are not shared until submitted.' : 'Local storage is unavailable. Export drafts as JSON to save them.'}</p>
    <div class="form-footer"><button class="primarybutton" type="button" id="submit-review" ${corpus.config.repository ? '' : 'disabled'}>${corpus.config.repository ? 'Preview issue on GitHub' : 'GitHub not configured'}</button><button class="secondarybutton" type="button" id="download-review">Export review JSON</button><button class="textbutton" type="button" id="clear-review">Delete draft</button></div>
    <p class="notice">${corpus.config.repository ? 'The button opens a GitHub issue draft for you to check and submit. Submitted reviews appear on the site after GitHub Actions rebuilds it.' : 'A repository has not been configured. You can save and import local reviews as JSON.'} Your GitHub username is displayed with published reviews.${corpus.config.repository ? `<br>For a long review, export the JSON and paste it into the <a href="https://github.com/${esc(corpus.config.repository)}/issues/new?template=review-json.yml" target="_blank" rel="noopener noreferrer">JSON review form</a>.` : ''}</p></form>
    <section class="detail-section" style="margin-top:30px"><h3>Community reviews <span class="limitations">(${c.reviews.length})</span></h3><p class="limitations">For each GitHub account, the most recently created review issue for this revision is shown. Review counts do not certify biological validity.</p>${c.reviews.length ? c.reviews.map(renderReview).join('') : '<div class="empty">No human reviews for this revision.</div>'}</section>
    ${c.stale_reviews.length ? `<details><summary>Reviews of earlier revisions (${c.stale_reviews.length})</summary>${c.stale_reviews.map(renderReview).join('')}</details>` : ''}`;
}

function renderReview(r) {
  const shortLabels = {semantic_fidelity:'Fidelity', assumptions_complete:'Assumptions', source_support:'Source support', biological_scope:'Scope'};
  return `<section class="review-card"><header><a href="${esc(safeURL(r.url))}" target="_blank" rel="noopener noreferrer">@${esc(r.reviewer)}</a><span class="limitations">${esc(String(r.updated_at).slice(0, 10))}</span>${r.stale ? '<span class="badge statement">Earlier revision</span>' : ''}</header><div class="review-scores">${reviewFields.map(k => `<span class="${r[k] === 'no' ? 'no' : ''}">${shortLabels[k]}: ${esc(choiceLabels[r[k]])}</span>`).join('')}</div><p>${esc(r.comment)}</p></section>`;
}

function renderDetail() {
  if (!filterClaims(corpus.claims, filters, drafts).some(c => c.id === selected)) { $('detail').innerHTML = noSelection; return; }
  const c = currentClaim(); if (!c) return;
  syncHash();
  const tabs = {overview:'Claim & assumptions', formal:'Lean', evidence:'Sources', annotation:'Review'};
  $('detail').innerHTML = `<header class="detail-header"><div class="detail-topline"><span class="claim-id">${esc(c.id)} / ${esc(domainLabels[c.domain])}</span>${formalBadge(c)}${reviewBadge(c)}</div><h2>${esc(c.title)}</h2><p class="statement">${esc(c.statement)}</p><div class="tags">${c.tags.map(t => `<span class="tag">${esc(t)}</span>`).join('')}</div></header><div class="tabbar" role="tablist" aria-label="Record details">${Object.entries(tabs).map(([key, title]) => `<button role="tab" id="tab-${key}" aria-selected="${tab === key}" aria-controls="panel" tabindex="${tab === key ? 0 : -1}" data-tab="${key}">${title}${key === 'annotation' && c.reviews.length ? ' (' + c.reviews.length + ')' : ''}</button>`).join('')}</div><div class="tab-panel" id="panel" role="tabpanel" aria-labelledby="tab-${tab}">${({overview, formal, evidence, annotation})[tab](c)}</div><div class="revision-strip"><span>Claim SHA-256 ${esc(c.claim_digest.slice(0, 16))}…</span><span>AI-assisted · ${c.reviews.length ? 'Human reviews available' : 'Human review pending'}</span></div>`;
  $('detail').querySelectorAll('[data-tab]').forEach(button => {
    button.addEventListener('click', () => {tab = button.dataset.tab; renderDetail(); $('tab-' + tab).focus();});
    button.addEventListener('keydown', event => { if (!['ArrowLeft', 'ArrowRight', 'Home', 'End'].includes(event.key)) return; event.preventDefault(); const keys = Object.keys(tabs), index = keys.indexOf(tab); tab = event.key === 'Home' ? keys[0] : event.key === 'End' ? keys.at(-1) : keys[(index + (event.key === 'ArrowRight' ? 1 : -1) + keys.length) % keys.length]; renderDetail(); $('tab-' + tab).focus(); });
  });
  $('detail').querySelectorAll('[data-action="copy-code"]').forEach(b => b.addEventListener('click', async () => {try {await navigator.clipboard.writeText(c.lean_code); notify('Lean code copied.');} catch {download(c.id + '.lean', c.lean_code, 'text/plain'); notify('Clipboard unavailable. The code has been downloaded.');}}));
  $('detail').querySelectorAll('[data-action="full-code"]').forEach(b => b.addEventListener('click', () => {tab = 'formal'; renderDetail();}));
  if (tab === 'annotation') wireAnnotation(c);
}

function wireAnnotation(c) {
  const form = $('review-form');
  const save = () => { const input = new FormData(form), prior = currentDraft(c); drafts[c.id] = {...prior, comment:input.get('comment') || '', ...Object.fromEntries(reviewFields.map(k => [k, input.get(k) || '']))}; saveStorage(); $('save-hint').textContent = storageOK ? 'Draft saved in this browser. It has not been submitted.' : 'Local storage is unavailable. Export the draft as JSON.'; };
  form.addEventListener('input', save);
  form.addEventListener('change', () => {save(); renderList();});
  form.addEventListener('submit', e => e.preventDefault());
  $('adopt-revision')?.addEventListener('click', () => {drafts[c.id] = {...currentDraft(c), claim_digest:c.claim_digest}; saveStorage(); renderDetail();});
  $('submit-review').addEventListener('click', () => {try {save(); const url = makeIssueURL(corpus.config.repository, drafts[c.id], c); window.open(url, '_blank', 'noopener,noreferrer');} catch (error) {notify(error.message);}});
  $('download-review').addEventListener('click', () => {try {save(); download(c.id + '-review.json', reviewPayload(drafts[c.id], c)); notify('Review exported as JSON.'); renderList();} catch (error) {notify(error.message);}});
  $('clear-review').addEventListener('click', () => {if (!drafts[c.id]) return; if (window.confirm('Delete this local draft? Published GitHub issues will remain unchanged.')) {delete drafts[c.id]; saveStorage(); renderDetail(); renderList();}});
}

function showAbout(guide = false) {
  $('about-content').innerHTML = guide ? `<p>Review the dimensions you can assess. “Uncertain” and “Not applicable” are valid responses.</p><ol><li>Select a record using search and filters.</li><li>Read the natural-language statement, assumptions, and limitations.</li><li>Inspect the Lean declaration and its definitions. Follow the references to the original sources.</li><li>Assess all four review dimensions and add a rationale or proposed correction.</li><li>Export the review as JSON, or preview and submit a GitHub issue. A local draft is not shared.</li></ol><h3>Disagreement and revisions</h3><p>Conflicting assessments remain visible and can be discussed in the corresponding issues. Reviews are tied to the exact statement, source metadata, and module revision. A change to any of these marks existing reviews as referring to an earlier revision.</p>` : `<p>BioLean Review is an open corpus of biological model theorems and empirical claim specifications. The initial entries were drafted with AI assistance and require independent human assessment.</p><h3>Record types</h3><p><strong>Model theorem:</strong> a mathematical property proved within an explicitly defined finite or discrete model. The corpus includes elementary helper results; the count is not a count of independent biological discoveries. Lean verification does not establish the model's empirical validity.</p><p><strong>Empirical specification:</strong> a candidate proposition describing observations or comparisons reported in a source. Lean checks that the declaration defines a proposition. No observed dataset or proof of the reported result is supplied.</p><h3>Reproducibility</h3><p>The project uses Lean 4.19.0 and Std. Its verification process compiles every target declaration, checks the declaration kind, and audits axiom dependencies. Complete source modules, revision hashes, and verification logs are available for inspection.</p><h3>Annotations</h3><p>Reviews assess semantic fidelity, assumptions, source support, and biological scope independently. The site does not certify reviewer expertise or infer biological truth from votes.</p><h3>Implementation and licenses</h3><p>The site is static and uses GitHub Actions and GitHub Pages. It requires no persistent server, database, or paid model API. Code is licensed under MIT; original corpus descriptions are CC BY 4.0. Referenced publications retain their own licensing terms.</p><p class="limitations">Version ${esc(corpus.config.corpus_version)} · ${corpus.claims.length} records · ${corpus.sources.length} sources<br>Corpus SHA-256: ${esc(corpus.corpus_digest)}</p>`;
  $('about-dialog').showModal();
}

async function init() {
  const response = await fetch('./data.json', {cache:'no-cache'});
  if (!response.ok) throw new Error('Could not load data.json. Check that the site build completed.');
  corpus = await response.json();
  try { const stored = JSON.parse(localStorage.getItem(storageKey) || '{}'); if (stored && typeof stored === 'object' && !Array.isArray(stored)) drafts = stored; } catch {storageOK = false;}
  const pieces = location.hash.slice(1).split('/'); selected = corpus.claims.some(c => c.id === pieces[0]) ? pieces[0] : corpus.claims[0]?.id; tab = ['overview', 'formal', 'evidence', 'annotation'].includes(pieces[1]) ? pieces[1] : 'overview';
  $('stat-total').textContent = corpus.claims.length;
  $('stat-proved').textContent = corpus.claims.filter(c => c.verification.status === 'theorem_verified').length;
  $('stat-empirical').textContent = corpus.claims.filter(c => c.kind === 'empirical_claim').length;
  $('stat-reviewed').textContent = corpus.claims.filter(c => c.reviews.length).length;
  $('build-info').textContent = 'Corpus ' + corpus.corpus_digest.slice(0, 10) + ' · ' + corpus.built_at.slice(0, 10);
  if (corpus.config.repository) { $('repo-link').href = 'https://github.com/' + corpus.config.repository; $('repo-link').hidden = false; $('connection-status').hidden = true; }
  else $('connection-status').textContent = 'Repository not configured';
  for (const [id, key] of [['search', 'query'], ['domain', 'domain'], ['kind', 'kind'], ['review-filter', 'review']]) { filters[key] = $(id).value; $(id).addEventListener(id === 'search' ? 'input' : 'change', event => {filters[key] = event.target.value; renderList(); if (filterClaims(corpus.claims, filters, drafts).length) renderDetail();}); }
  $('reset-filters').addEventListener('click', () => {for (const key of Object.keys(filters)) filters[key] = ''; for (const id of ['search', 'domain', 'kind', 'review-filter']) $(id).value = ''; renderList(); renderDetail();});
  $('about-button').addEventListener('click', () => showAbout()); $('guide-button').addEventListener('click', () => showAbout(true)); $('close-dialog').addEventListener('click', () => $('about-dialog').close());
  $('download-corpus').addEventListener('click', () => download('biolean-corpus-v' + corpus.config.corpus_version + '.json', corpus));
  $('export-drafts').addEventListener('click', () => {if (!Object.keys(drafts).length) {notify('No saved drafts.'); return;} download('biolean-review-drafts.json', {schema_version:1, exported_at:new Date().toISOString(), reviews:Object.values(drafts)});});
  $('import-drafts-button').addEventListener('click', () => $('import-drafts').click());
  $('import-drafts').addEventListener('change', async event => {const file = event.target.files[0]; if (!file) return; try {if (file.size > 5000000) throw new Error('The file must be 5 MB or smaller.'); const input = JSON.parse(await file.text()); const result = mergeImportedDrafts(drafts, input, corpus.claims); drafts = result.drafts; saveStorage(); renderList(); renderDetail(); notify(`Imported ${result.accepted} draft(s).${result.stale ? ` ${result.stale} refer to earlier revisions.` : ''}`);} catch (error) {notify('Import failed: ' + error.message);} event.target.value = '';});
  window.addEventListener('hashchange', () => {const p = location.hash.slice(1).split('/'); if (corpus.claims.some(c => c.id === p[0])) {selected = p[0]; tab = ['overview', 'formal', 'evidence', 'annotation'].includes(p[1]) ? p[1] : 'overview'; for (const key of Object.keys(filters)) filters[key] = ''; for (const id of ['search', 'domain', 'kind', 'review-filter']) $(id).value = ''; renderList(); renderDetail();}});
  window.addEventListener('keydown', event => {if (event.key === '/' && !['INPUT', 'TEXTAREA', 'SELECT'].includes(document.activeElement.tagName)) {event.preventDefault(); $('search').focus();}});
  renderList(); renderDetail();
}

init().catch(error => {$('claim-list').textContent = 'Could not load the corpus.'; $('detail').innerHTML = `<div class="empty">${esc(error.message)}<br>Open the site through an HTTP server.</div>`; console.error(error);});
