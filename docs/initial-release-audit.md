# Initial corpus audit

Audit date: 2026-12-09. Scope: the initial claim records, Lean declarations, and source metadata.

This record describes cross-checks among AI-assisted corpus contributors. It is not an independent human expert review. No initial record is designated as human verified.

## Counts and checks performed

| Domain | Model theorems | Empirical claim definitions | Total | Source records |
| --- | ---: | ---: | ---: | ---: |
| Genetics and sequences | 35 | 15 | 50 | 18 |
| Population and reaction models | 35 | 15 | 50 | 10 |
| Neuroscience | 35 | 15 | 50 | 10 |
| **Total** | **105** | **45** | **150** | **38** |

- Counts were recomputed directly from `data/claims` and `data/sources`. IDs run from 001 to 050 within each domain, with no duplicates, and every referenced source ID exists.
- The 38 source records contain 38 distinct URL strings. Sources include official databases, a glossary, and mathematical-model literature; they are not 38 independent experimental studies.
- All 150 marked declaration blocks were checked. The 105 model records correspond to actual `theorem` declarations; the 45 empirical records correspond to actual `def` declarations.
- The corpus passed the structural checks in `load_corpus()`.
- Each module was recompiled with Lean 4.19.0: `lean BioLean/Genetics.lean`, `lean BioLean/Population.lean`, and `lean BioLean/Neuroscience.lean`. All three commands completed with exit code 0 and no output. Dependencies are the bundled `Std` and, in the population module, `Std.Internal.Rat`.

These checks concern the corpus and its compilation. They do not establish the status of a public deployment.

## Corrections and clarifications from cross-checks

- **GEN-009:** The natural-language statement was aligned with the theorem's preservation of sequence length under base substitution. The convention for positions outside the sequence was moved to the limitations rather than presented as part of the theorem's conclusion.
- **GEN-046:** The empirical predicate now requires the typed identifier `jinek2012Long` for the effective long chimeric guide. This avoids generalization to arbitrary guide designs. See [Jinek et al. (2012), Fig. 5B–D](https://doi.org/10.1126/science.1225829).
- **NEU-038/039:** The formal conditions now specify locus coeruleus stimulation during light-phase NREM sleep at 5 Hz for 5 seconds, and inhibition during the dark phase for one hour. Frequency alone does not identify the intervention. See [Carter et al. (2010), Fig. 2–3 and Supplementary Movie 1](https://www.nature.com/articles/nn.2682).
- **NEU-036/037 and NEU-043:** Orexin stimulation duration is explicitly 10 seconds. Metadata states that awakening latency was measured from the end of stimulation and that awakenings during stimulation were excluded. Dorsal raphe cells are identified as putative serotonergic cells, preserving the distinction from molecular identification, and inhibition is specified as 60 seconds during the light phase. See [Adamantidis et al. (2007), Methods and Fig. 3](https://pmc.ncbi.nlm.nih.gov/articles/PMC6744371/) and [Tsunematsu et al. (2011), Fig. 7](https://pmc.ncbi.nlm.nih.gov/articles/PMC3864636/).
- **GEN-048/049:** The base-editing predicates are explicitly described as partial observation specifications. Their types do not fully verify the correspondence between the intended editor, cell line, target sequence, measurement protocol, and the primary study. See [Komor et al. (2016)](https://www.nature.com/articles/nature17946) and [Gaudelli et al. (2017)](https://www.nature.com/articles/nature24644).

## Remaining limitations

**The corpus contains no measured-data instances.** Its 45 empirical records define propositions over observation records. They do not reanalyze observations, reproduce effect sizes, uncertainty, or statistical significance, or prove experimental results. Some species, cell, and protocol constraints are represented in types; other conditions require inspection of the metadata and primary source.

The 105 model theorems include auxiliary results about sequence operations, finite-table queries, balances, logic circuits, and counts. They are not 105 independent biological discoveries or experimental laws. An integer balance identity does not by itself establish nonnegative populations or feasible events. A path sign does not establish the net causal effect of a biological circuit. Source roles distinguish simplified models defined for this corpus from experimental findings reported in the literature.

Successful Lean compilation checks derivability from definitions and the well-typedness of declarations. Agreement among the English description, Lean representation, and source, together with appropriate limits on generalization, remains a subject for review. The audit did not reanalyze every figure or table, and some records rely on inspected abstracts. It does not establish a systematic literature review, replication, or comprehensive coverage for research use.

## Examples for initial review

| ID | Review focus | Questions to examine |
| --- | --- | --- |
| **GEN-009** | Direct correspondence between prose and a small sequence-operation theorem. | Does base substitution match the intended operation, as distinct from mutation concepts that include insertions and deletions? Are out-of-range position conventions separated from the theorem's scope? |
| **POP-026** | A conservation theorem for an arbitrary finite migration trace. | Is total-count conservation distinguished from nonnegativity after each transfer? The [official definitions of components of population change](https://www.census.gov/programs-surveys/popest/about/glossary/national.html) provide background, not a source for this theorem. |
| **GEN-046** | Precision when encoding an experimental design as a typed identifier. | Does [Fig. 5B–D](https://doi.org/10.1126/science.1225829) support the selected long guide, matching DNA and PAM, and control comparison? An identifier alone does not verify the nucleotide sequence. |
| **NEU-038** | Dependence on stimulation frequency, duration, sleep state, and light phase. | Do the conditions and awakening-probability comparison match mouse light-phase NREM, LC ChR2 stimulation at 5 Hz for 5 seconds in [Fig. 3 and Supplementary Movie 1](https://www.nature.com/articles/nn.2682)? Should further conditions retained in metadata, such as 10 ms pulses, be formalized? |

Assess semantic fidelity, assumptions, source support, and biological scope separately. AI-assisted checks are not added to human review counts.
