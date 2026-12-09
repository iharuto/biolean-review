# Genetics corpus audit

Created 2026-12-09. Scope: GEN-001–GEN-050, 35 model theorems and 15 unproved empirical observation predicates, 18 sources. All records remain unreviewed by humans.

## Verification

`lean BioLean/Genetics.lean` exits 0 with Lean 4.19.0. The module imports only Std. There are no unfinished proofs or custom axioms. Each claim has one matching CLAIM/END CLAIM block and a fully qualified declaration in the metadata.

Theorems cover sequence transformations and invariants (15), finite translation tables and frame arithmetic (13), and Mendelian outcome spaces (7). Source-linked observation predicates have no fabricated measurement values or proof terms. Their successful elaboration does not establish that a real observation exists or that a paper supports the predicate.

## Semantic boundaries for reviewers

- Canonical DNA models exclude modified/ambiguous bases and mismatched pairing. Reverse complement includes strand direction; simple complementation does not reverse list order.
- The distance is the positional mismatch count, with unmatched suffix characters counted as one each for unequal lengths. It is not an optimal alignment or evolutionary distance. Its reference is a mathematical model reference, not empirical biological evidence.
- Transcription is an ideal coding-strand alphabet map (T to U). It excludes splicing, editing, and end modification. Reversibility is a data transformation property, not an assertion about cellular reverse transcription.
- Codon assignments are copied from the AAs rows in NCBI tables 1 and 2. Initiation rules are deliberately outside the model. The table-2 stop count is a claim about table entries, not a claim that every vertebrate mitochondrion recognizes AGA/AGG through an identical termination mechanism.
- Mendelian counts are equally weighted outcome-space entries. They are not observed population frequencies. Independent loci and complete dominance are additional conditions where used; linkage and imprinting are not represented.
- The replication predicates use sampling times 1.0 and 1.9 generations, represented in tenths. They do not silently round the latter to an exact two-generation result.
- RNAi comparison uses equal RNA mass, as stated in Fire et al.'s methods, rather than equal molarity. The specificity predicate is restricted to lacZ and the PD4251 reporter system.
- Cas9 predicates require a compatible target and PAM. GEN-046 additionally requires the typed `ChimericGuideDesign.jinek2012Long` design, excluding the shorter and other guide designs from that predicate. The design identifier is not a complete nucleotide-sequence encoding. GEN-045 compares dual RNA with crRNA alone and intentionally does not constrain the unused chimeric-guide field.
- GEN-048/049 are partial observation predicates, not complete encodings of the reported base-editing experiments. Editor variant, source cell line, target identity, activity window, and assay protocol remain in metadata; the generic nonempty target string and method tag alone do not verify their match to the paper. Source-specific instantiation requires review.
- Empirical predicates are coarse observation schemas. Bool classifications conceal detection thresholds; fixed-unit integers omit uncertainty. Cell-line, guide and assay details often remain in metadata instead of the formal type. These are explicitly review candidates, not fully modeled experiments.

## Source retrieval provenance

Canonical publication links are recorded in data/sources/genetics.json. The primary-text locations inspected during construction are listed below with section, figure, or table locators.

| Source | Inspected location |
| --- | --- |
| GEN-S01 | https://inters.org/files/watsoncrick1953.pdf — specific pairing and opposite chain directions, p.737 |
| GEN-S02 | https://www.ncbi.nlm.nih.gov/Taxonomy/Utils/wprintgc.cgi — tables 1 and 2, AAs rows |
| GEN-S03 | https://www-archiv.fdm.uni-hamburg.de/b-online/e08_mend/mendel.htm — original Mendel English translation |
| GEN-S04 | https://www.genome.gov/genetics-glossary/Point-Mutation — Definition |
| GEN-S05 | https://onlinelibrary.wiley.com/doi/10.1002/j.1538-7305.1950.tb00463.x — bibliography; original Section 5 transcript at https://tamnd.github.io/papers-reader/p/hamming-1950-codes/en/ |
| GEN-S06 | https://www.genome.gov/genetics-glossary/Transcription — Definition |
| GEN-S07 | https://www.genome.gov/genetics-glossary/Codon — Definition |
| GEN-S08 | https://www.phys.ens.psl.eu/~hakim/BIBLIOM2ICFPCOURS/meselsonstahl1958pnas.pdf — Fig. 4, sampled generation times |
| GEN-S09 | https://pubmed.ncbi.nlm.nih.gov/12981234/ — primary abstract, point 4 |
| GEN-S10 | https://pubmed.ncbi.nlm.nih.gov/19871520/ — primary abstract retrieved by search |
| GEN-S11 | https://njc.rockefeller.edu/pdf4/Class3-AveryMacLeodMcCarty1944.pdf — original p.146 enzyme paragraph |
| GEN-S12 | https://njc.rockefeller.edu/pdf3/NirenbergMatthaeiPNAS1961.pdf — Tables 6–8 and accompanying results |
| GEN-S13 | https://cdn.serc.carleton.edu/files/curenet/institutes/ccri/examples/1998_fire...mello_rnai_c._elegans.pdf — Table 1, Fig. 2, methods |
| GEN-S14 | https://computingbiology.github.io/docs/jinek2012.pdf — Fig. 1, Fig. 5 and text |
| GEN-S15 | https://stacks.cdc.gov/view/cdc/29753/cdc_29753_DS1.pdf — original author manuscript, Fig. 1D–E and 293FT/EMX1 methods |
| GEN-S16 | https://innovativegenomics.org/wp-content/uploads/2024/08/Komor-2016.pdf — Abstract and Fig. 2 |
| GEN-S17 | https://www.nature.com/articles/nature24644 — primary abstract and figure captions, retrieved by search |
| GEN-S18 | https://pubmed.ncbi.nlm.nih.gov/31634902/ — primary abstract, targeted insertions and deletions |

Some PMC and Nature direct page opens returned a challenge or access error. In those cases the primary paper text was inspected through an original-PDF mirror or indexed primary-source abstract, as recorded above. The original publications remain linked in the dataset; no paywall access or human verification is claimed.
