# Contributing

Contributions should identify the particular statement, definition, assumption, or source passage that needs review. Both biological expertise and knowledge of Lean are relevant. Use `uncertain` when you cannot assess a dimension, and `not_applicable` when that dimension does not apply.

## Reviewing an existing record

1. Read the statement, assumptions, and limitations to identify the intended system and conditions.
2. Read the Lean declaration and the definitions it uses in the complete module.
3. Inspect the cited passage in the primary source.
4. Assess each of the four review dimensions separately and explain your reasoning or proposed changes.
5. Inspect the generated GitHub Issue and submit it.

Drafts are stored in the browser. Export JSON to transfer a draft to another device, import it back into the site, or submit it through the JSON import Issue Form. Local storage and export do not share a review.

Give a location and reason, such as an omitted stimulation duration, a quantifier broader than the source supports, or an intervention claim supported only by correlational evidence. Disagreement with a conclusion is not, by itself, a reason to invalidate a review. The [review policy](docs/review-policy.md) describes aggregation, stale revisions, and withdrawal.

## Correcting claims or code

Submit a pull request that updates the corresponding metadata and Lean source as needed. Keep each correction focused enough to review.

- `data/claims/<domain>.json`: update the English `title`, `statement`, and `explanation`, assumptions, limitations, and source references.
- `BioLean/<Domain>.lean`: update definitions and propositions when their meaning changes.
- `data/sources/<domain>.json`: add or correct bibliographic records and source-inspection notes.

Preserve matching declaration markers, such as `-- CLAIM: POP-001` and `-- END CLAIM: POP-001`. Do not reuse an existing ID for a different claim.

Model results use `theorem`. Specifications of empirical claims use `def ... : Prop` or functions from observation records to `Prop`. A published claim is not a reason to add an axiom. Checks reject `sorry`, `admit`, added `axiom` declarations, `unsafe`, `native_decide`, and `implemented_by`.

Explain what the proof derives. Avoid making a conclusion provable merely by assuming that same conclusion. Type-checking an observation predicate without measured values does not prove an experimental claim.

## Adding records

Provide a stable ID, English `title`, `statement`, and `explanation`, a Lean declaration name, assumptions, limitations, sources, and source locators. Choose a unit that warrants separate review. Repeating a result with mechanically varied parameters does not establish a distinct scientific contribution.

Prefer primary papers or official scientific databases. Use `source_refs.role` to distinguish direct empirical support, model background, and motivation. If only an abstract was inspected, record that limitation in the source notes. Supply a concise original description and a source locator rather than reproducing long passages.

For empirical claims, retain conditions that affect interpretation: comparison groups, species or strain, intervention, initial state, timing, and measurement. Do not turn a statistically nonsignificant difference into equality or generalize a specific experiment into an unrestricted universal statement.

Keep new claim metadata marked `unreviewed`. Human assessments belong in independent Issue reviews, not in preassigned approval flags within the corpus.

## Checking changes

Run from the project root:

```bash
python3 -m unittest discover -s tests
node --test tests/app.test.mjs
python3 scripts/verify.py
python3 scripts/build.py
```

Use Lean 4.19.0 as specified in `lean-toolchain`. If `lake` is not on `PATH`, run `verify.py --lake /absolute/path/to/lake`. To inspect the built site locally:

```bash
python3 -m http.server 8000 --directory dist
```

In the pull request description, state what was inaccurate, how the meaning changes, and which checks passed. Do not commit generated `build/` or `dist/` files. Claim metadata, Lean module, and referenced-source changes intentionally invalidate reviews of previous revisions.

## Contribution licensing

Submit code contributions under MIT and original corpus descriptions, documentation, and public reviews under CC BY 4.0. Public reviews are attributed to the author's GitHub account and Issue URL. Third-party text, figures, and datasets remain subject to their own rights and license conditions.
