# Population and reaction models: scope and source audit

## Corpus and verification

The population module contains 50 entries: 35 model theorems (`POP-001`–`POP-035`) and 15 empirical observation specifications (`POP-036`–`POP-050`). It uses Lean 4.19.0, `Std` and the distributed `Std.Internal.Rat` implementation. Automatic implicit parameters are disabled.

The module compiled successfully with Lean 4.19.0 on 2026-12-09. The repository verification script additionally checks declaration types and axiom dependencies. No measured observation instances are supplied. All entries remain pending independent human review; automated literature inspection is not counted as such a review.

## Formal scope

The proved results concern explicit count updates: compartment transfers, molecular stoichiometry, demographic events, migration and capped recruitment. Integers avoid truncated subtraction. For a physical interpretation, counts must be nonnegative and proposed events must be feasible. Those requirements are separate from algebraic conservation identities.

The SIR/SEIR definitions do not establish infection rates, contact structure, immunity efficacy or solutions of differential equations. `POP-011` requires an initially nonnegative state and feasible nonnegative flows. It permits individuals entering a compartment during a step to progress again in that same step; it does not represent a fixed latent period.

The reaction examples establish count invariants and resource constraints. They do not prove reaction kinetics, equilibrium or correctness of stochastic simulation. The stated reactions exclude additional synthesis, degradation and transport.

`POP-031`–`POP-035` use the elementary update `min(N+B,K)`, defined in this corpus. Tilman (1977) supplies biological motivation for resource limitation only. These references are marked `motivation_only`. The update is not attributed to Tilman and is not presented as a discretization of the logistic differential equation.

## Empirical specifications

`POP-036`–`POP-050` are functions from observation structures to `Prop`. They constrain study identity, species, selected experimental conditions and the direction of a comparison. Measurement fields use rational values where appropriate. No measured values have been instantiated or reanalyzed.

These predicates omit parts of the original methods, including detailed strain information, measurement thresholds, statistical inference and uncertainty. Their limitations are stated in the metadata. In particular:

- The citrate replay predicate specifies the presence or absence of successful replays. It does not test a difference in mutation probabilities or prove a causal mechanism.
- The Paine predicates describe changes within the removal plot. They do not encode a quantified counterfactual causal effect.
- The noise predicates specify positive variance components without reconstructing the measurement model or estimating their relative contributions.
- The mite experiment records a finite number of oscillation waves and does not establish indefinite coexistence.

## Sources inspected

| ID | Source | Material inspected and role |
| --- | --- | --- |
| POP-S01 | Kermack and McKendrick (1927), [A Contribution to the Mathematical Theory of Epidemics](https://pdodds.w3.uvm.edu/research/papers/others/1927/kermack1927a.pdf) | Scanned p. 701. Background for compartment bookkeeping. Vaccination and explicit SEIR updates are extensions defined in this corpus. |
| POP-S02 | Gillespie (1977), [Exact Stochastic Simulation of Coupled Chemical Reactions](https://www.cl.cam.ac.uk/teaching/2223/Bioinfo/papers/DanielGillespie1.pdf) | Sections II–III, including molecule counts and reaction channels. Background for the representation, rather than direct attribution of each derived conservation lemma. |
| POP-S03 | U.S. Census Bureau (revised 2021), [National Terms and Definitions](https://www.census.gov/programs-surveys/popest/about/glossary/national.html) | Components of Population Change and Natural Increase. Official definitions used to motivate demographic bookkeeping. |
| POP-S04 | Lenski et al. (1991), [Long-Term Experimental Evolution in Escherichia coli. I. Adaptation and Divergence During 2,000 Generations](https://www.journals.uchicago.edu/doi/abs/10.1086/285289) | Primary abstract. Figure-level extraction and reanalysis were not performed. |
| POP-S05 | Blount et al. (2008), [Historical contingency and the evolution of a key innovation in an experimental population of Escherichia coli](https://pmc.ncbi.nlm.nih.gov/articles/PMC2430337/) | Primary abstract and public article record. `POP-038` and `POP-040` refer to “Evolution of Cit+ Function in Population Ara-3” and Fig. 1. |
| POP-S06 | Elowitz et al. (2002), [Stochastic gene expression in a single cell](https://pubmed.ncbi.nlm.nih.gov/12183631/) | Primary abstract. The quantitative noise decomposition was not reproduced. |
| POP-S07 | Balaban et al. (2004), [Bacterial persistence as a phenotypic switch](https://pubmed.ncbi.nlm.nih.gov/15308767/) | Primary abstract. Strain-specific measurements were not reconstructed. |
| POP-S08 | Paine (1966), [Food Web Complexity and Species Diversity](https://faculty.fiu.edu/~trexlerj/Advanced_Ecology/Paine_1966.pdf) | Scanned p. 67, describing species-richness decline and Mytilus expansion in the removal plot. |
| POP-S09 | Huffaker (1958), [Experimental studies on predation: Dispersion factors and predator-prey oscillations](https://my.ucanr.edu/repository/view.cfm?article=152469) | The publisher's original publication record and abstract. The report describes three successive waves, not perpetual coexistence. |
| POP-S10 | Tilman (1977), [Resource Competition between Plankton Algae: An Experimental and Theoretical Approach](https://hahana.soest.hawaii.edu/cmoreserver/summercourse/2015/documents/Follows_05-30/Tilman-1977.pdf) | Scanned pp. 338 and 342–343. The competition outcomes concern the reported phosphate- and silicate-limited experimental regimes. For the capped-recruitment examples, the role is motivation only. |

Persistent source records, inspection dates and claim-level locators are stored in `data/sources/population.json` and `data/claims/population.json`. Article text and figures are not redistributed.

## Remaining review work

Priorities are to replace coarse experimental identifiers with explicit protocol fields; extract reusable observation data with provenance; and refine inequalities to include measurement definitions, effect sizes and uncertainty. Extending the event models to typed nonnegative states or dynamical rates would require additional definitions and separate scientific justification.

The English metadata migration preserves the existing statements, identifiers, Lean declarations and source links. It changes presentation and schema fields without modifying the Lean proofs.
