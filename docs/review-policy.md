# Review policy

A review records one contributor's assessment and reasoning about a particular claim revision. Review counts do not determine biological truth, and possession of a GitHub account does not establish scientific expertise.

## Assessment dimensions

| JSON field | Assessment |
| --- | --- |
| `semantic_fidelity` | Does the natural-language claim correspond to the meaning of its Lean definitions and proposition? |
| `assumptions_complete` | Are the necessary premises, experimental conditions, and conditions of application stated? |
| `source_support` | Does the source support the claim within the stated role and scope? |
| `biological_scope` | Are the biological applicability and limitations described appropriately? |

Answer each dimension independently with `yes`, `no`, `uncertain`, or `not_applicable`. Use `uncertain` when withholding judgment and `not_applicable` when the dimension does not apply. All four answers and a nonempty explanation are required. The explanation can contain up to 8,000 characters.

A correct model proof can still have incomplete biological assumptions. Assessing whether a primary paper reports a result also differs from assessing the result's reproducibility. When discussing reproducibility, provide evidence, counterevidence, or replication studies in the explanation.

## Submission and sharing

The site can generate an Issue submission. Long reviews can be exported as a single-review JSON object and pasted into the JSON import Issue Form. A field-based Issue Form is also available.

Local browser drafts are not shared. After an Issue is submitted, Actions imports reviews and rebuilds the static site. The site updates only after a successful build and deployment; if that process fails, the previously published content can remain visible. The Issue is the original public submission.

Reviewer identity is the Issue author returned by the GitHub API. A `reviewer` field or other self-declared identity in submitted JSON is ignored. AI-assisted preparation and source inspection are not counted as human reviews. Issues from accounts identified as bots by GitHub are excluded.

## Claim revisions

Each review contains a `claim_id` and a 64-character `claim_digest`. The digest covers:

- The complete claim metadata.
- The complete Lean module containing that claim.
- The source records referenced by the claim.

A change to a definition, natural-language statement, source URL, or another covered field makes the old review stale. Because the complete module is included, changes to a different claim in the same module can also invalidate a review. This conservatively includes dependencies on shared definitions.

Stale reviews are displayed separately and excluded from current-review counts. A draft with an old digest cannot be submitted as current until its author rechecks it and explicitly updates it to the current revision. Previous favorable judgments are not automatically transferred to revised claims.

## Multiple submissions by one reviewer

For the same current claim revision and GitHub account, the displayed review is the valid Issue with the **latest creation time**. Ties are resolved by Issue number. The `updated_at` timestamp, which can change when someone comments, relabels, or reopens an Issue, does not determine this ordering.

Editing the latest Issue updates its displayed content after the next rebuild. Editing an older Issue does not displace a newer valid Issue. To express a changed opinion unambiguously, submit a new Issue. Superseded Issues for the same revision remain available in GitHub's history.

## Withdrawal and invalid submissions

The importer excludes:

- Pull requests returned by the Issues API.
- Issues with invalid format, claim ID, digest, assessment values, or reasoning.
- Issues closed with GitHub's `not_planned` state reason.
- Issues labeled `invalid` or `withdrawn`.
- Issues without an author or created by a GitHub bot account.

Issues closed as completed remain eligible. To withdraw a review, close it as not planned or ask a maintainer to apply `withdrawn`. A deleted Issue disappears from the site after the next successful import and deployment. If another valid review by the same account remains, it can become the displayed review.

Use `invalid` for format problems, an incorrect target, or comparable submission defects. Do not apply it solely because of disagreement with the conclusion. Critical and minority assessments should remain available when they provide specific reasons.

## Licensing and interpretation

Original public review text is treated as a CC BY 4.0 corpus contribution, with attribution to the contributor's GitHub account and Issue URL. Rights in quoted primary sources remain separate.

A reviewed status means that an assessment has been submitted. It does not mean biologically verified, expert approved, or correct by majority vote. Lean model proofs, type-checking of proposition definitions, source inspection, and human assessments are separate forms of information.
