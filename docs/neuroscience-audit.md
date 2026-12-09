# Neuroscience corpus audit

Date: 2026-12-09.

## Inventory and verification

- `NEU-001`–`NEU-035`: 35 proved mathematical results about explicitly defined finite/discrete models.
- `NEU-036`–`NEU-050`: 15 experimental claim predicates. These are **definitions**, not theorems asserting that observations are true.
- 10 references: one historical model source and nine experimental papers.
- All entries require human semantic and scientific review. Literature checking and cross-review by AI are not counted as human review.
- Checked with Lean **4.19.0**, using only `import Std`: `lean BioLean/Neuroscience.lean` exits successfully, without warnings.
- No unproved placeholders, custom axioms, native-decision shortcuts, or external mathematical packages are used.

## Meaning of the model results

The proved groups are signed binary paths (8), static thresholds and Boolean gates (12), binary spike counts (5), a one-bin refractory state machine (4), and sleep-state counting (6). These include supporting algebraic and counting lemmas. The source-role field identifies the papers as `model_inspiration` or `measurement_context`; the proofs concern models explicitly defined in this project.

McCulloch and Pitts provide historical background for binary activity, fixed thresholds and inhibitory vetoes. This corpus uses several distinct small models. Sign inversion, additive inhibition and inhibitory veto have different definitions and should not be combined as one physiological model. The simple refractory update is an abstraction defined for this corpus; it does not reconstruct the complete 1943 model.

Signed paths do not establish the net causal effect of manipulating a real circuit. Branches, heterogeneous cells, gain, baseline state, recurrence and time all matter outside this model. Insertion of an excitatory relay means insertion of an identity transform, not a physiological assertion about synaptic efficacy.

`NEU-033` concerns termination of sleep as a whole, defined as a transition from sleep to wake. An NREM episode can end in either wake or REM. That distinction is explicit in the metadata. In `NEU-034`, natural-number subtraction is truncated at zero, so the transition-count bound includes empty recordings.

## Meaning of the empirical predicates

`Observation` contains a source-specific protocol tag, mouse-species flag, assay, outcome, initial state, frequency, stimulation duration, light-period indicator, and two integer summary scores. The scores are symbolic variables in common fixed-point units; no numerical measurements were invented. Each claim expresses a direction of a comparison together with selected context restrictions.

The predicates do not encode every experimental detail, variability, statistical inference or confidence interval. The protocol constructor identifies provenance; it does not simulate surgery or stimulation. No empirical observation instances have been registered. Reviewers should assess whether the English statements, formal restrictions and original experimental comparisons agree. Nonsignificant findings were not converted into equality statements.

## Sources inspected and locators

The table records the inspected material and persistent source links. Canonical source identities are retained in `data/sources/neuroscience.json`. Where direct article access encountered a challenge, the construction used indexed primary-source text or an original-paper PDF.

| Source | Publication | Inspected material |
| --- | --- | --- |
| NEU-S01 | [McCulloch and Pitts, 1943](https://doi.org/10.1007/BF02478259) | Original PDF, pages 3-4: binary propositions and idealized assumptions. The [original-paper PDF](https://www.cs.cmu.edu/~cdm/resources/McCullochPitts1943.pdf) was inspected visually because it lacks a usable text layer. |
| NEU-S02 | [Adamantidis et al., 2007](https://pmc.ncbi.nlm.nih.gov/articles/PMC6744371/) | Full-text Results, Fig. 3b-c and Methods. |
| NEU-S03 | [Carter et al., 2010](https://www.nature.com/articles/nn.2682) | Publisher abstract, Fig. 2-3 headings and Supplementary Movie 1 protocol; the [author-hosted PDF](https://med.stanford.edu/content/dam/sm/delecea/documents/Carter_2010_NatNeuro.pdf) also supports the stimulation duration and light/dark-phase conditions. |
| NEU-S04 | [Jego et al., 2013](https://www.nature.com/articles/nn.3522) | Publisher abstract, Fig. 2 and Fig. 6 headings; indexed [primary full text](https://pmc.ncbi.nlm.nih.gov/articles/PMC4974078/) for the 20 Hz protocol and timing after stable REM onset. |
| NEU-S05 | [Tsunematsu et al., 2011](https://pmc.ncbi.nlm.nih.gov/articles/PMC3864636/) | Indexed original full text and Fig. 5G-I and Fig. 7 captions, including the electrophysiological criteria for putative serotonergic cells. |
| NEU-S06 | [Tsunematsu et al., 2014](https://pmc.ncbi.nlm.nih.gov/articles/PMC4019803/) | Original abstract and full-text Methods; activation and ablation outcome descriptions. The original journal PDF abstract was also inspected. |
| NEU-S07 | [Kroeger et al., 2018](https://www.nature.com/articles/s41467-018-06590-7) | Indexed original full text, Fig. 2c, Fig. 5e-f and photoactivation Methods. |
| NEU-S08 | [Anaclet et al., 2014](https://pmc.ncbi.nlm.nih.gov/articles/PMC4214681/) | Full-text Results and the paragraph identifying Fig. 3b for the post-injection SWS comparison. |
| NEU-S09 | [Eban-Rothschild et al., 2016](https://pmc.ncbi.nlm.nih.gov/articles/PMC5519826/) | Full-text abstract, publisher Supplementary Fig. 6 description and repeated-stimulation account. |
| NEU-S10 | [Weber et al., 2015](https://www.nature.com/articles/nature14979) | Publisher abstract, Fig. 1 heading and the [author-hosted PDF](https://beierlab.com/wp-content/uploads/2018/11/weber-et-al-nature-2015.pdf) passage specifying Fig. 1d and Extended Data Fig. 4a for NREM-to-REM transitions. |

Source descriptions are concise paraphrases, and the model derivations are code for the explicitly defined abstractions. Original article bodies and figures are not included in the corpus.

## Review priorities

1. Verify meaning preservation between the English descriptions, Lean definitions and original experimental comparators.
2. Decide which omitted protocol and measurement fields deserve explicit types instead of source-specific protocol tags.
3. If scoring scientific reliability, assess replication and conflicting studies separately from whether the cited paper reports this direction.
4. Keep model theorems, empirical predicates, machine checking, source checks, and human review as distinct statuses.

## Corrections from AI cross-review

A separate AI reviewer identified LC timing conditions that were initially omitted. `NEU-038` now explicitly encodes 5 Hz for 5 seconds during light-phase NREM, and `NEU-039` encodes 1-hour inhibition during the dark phase. These conditions are documented in the [original author-hosted paper](https://med.stanford.edu/content/dam/sm/delecea/documents/Carter_2010_NatNeuro.pdf). `NEU-036` and `NEU-037` also encode their 10-second stimulation duration directly. These checks do not count as human scientific review.

The review also restricted `NEU-040/041` to the effective 20 Hz light-phase MCH protocol, `NEU-042/043` to 60-second daytime inhibition, and `NEU-043` to **putative** serotonergic identification. `NEU-036/037` metadata records latency measured from stimulus end and exclusion of awakenings during stimulation. The source descriptions above retain the original experimental conditions and measurement distinctions.

## English metadata revision

The 50 records use `title`, `statement` and `explanation` for their English text. Assumptions, limitations, tags and source notes are also in English. The revision preserves all claim IDs, Lean declarations, source identities, source roles and locators. Quantities and conditions previously expressed in the accompanying metadata remain explicit, including stimulation frequency and duration, light/dark phase, initial vigilance state and putative cell identification. The Lean definitions and proofs were not changed by this editorial revision.
