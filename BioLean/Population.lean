import Std
import Std.Internal.Rat

set_option autoImplicit false

/-!
# Discrete population and reaction bookkeeping

These are explicitly simplified count models. Integers avoid truncated
subtraction; nonnegativity and event feasibility are separate hypotheses.
The empirical predicates at the end are specifications, never proof objects.
-/
namespace BioLean.Population

open Std.Internal

structure SIR where
  susceptible : Int
  infected : Int
  removed : Int
  deriving DecidableEq, Repr

def sirTotal (p : SIR) : Int := p.susceptible + p.infected + p.removed

def infect (p : SIR) (n : Int) : SIR :=
  { p with susceptible := p.susceptible - n, infected := p.infected + n }

def recover (p : SIR) (n : Int) : SIR :=
  { p with infected := p.infected - n, removed := p.removed + n }

def vaccinate (p : SIR) (n : Int) : SIR :=
  { p with susceptible := p.susceptible - n, removed := p.removed + n }

def sirNonnegative (p : SIR) : Prop :=
  0 ≤ p.susceptible ∧ 0 ≤ p.infected ∧ 0 ≤ p.removed

-- CLAIM: POP-001
theorem infection_conserves_population (p : SIR) (n : Int) :
    sirTotal (infect p n) = sirTotal p := by
  simp only [sirTotal, infect]
  omega
-- END CLAIM: POP-001

-- CLAIM: POP-002
theorem recovery_conserves_population (p : SIR) (n : Int) :
    sirTotal (recover p n) = sirTotal p := by
  simp only [sirTotal, recover]
  omega
-- END CLAIM: POP-002

-- CLAIM: POP-003
theorem vaccination_conserves_population (p : SIR) (n : Int) :
    sirTotal (vaccinate p n) = sirTotal p := by
  simp only [sirTotal, vaccinate]
  omega
-- END CLAIM: POP-003

-- CLAIM: POP-004
theorem feasible_infection_nonnegative (p : SIR) (n : Int)
    (hp : sirNonnegative p) (hn : 0 ≤ n) (hs : n ≤ p.susceptible) :
    sirNonnegative (infect p n) := by
  simp only [sirNonnegative, infect] at *
  omega
-- END CLAIM: POP-004

-- CLAIM: POP-005
theorem feasible_recovery_nonnegative (p : SIR) (n : Int)
    (hp : sirNonnegative p) (hn : 0 ≤ n) (hi : n ≤ p.infected) :
    sirNonnegative (recover p n) := by
  simp only [sirNonnegative, recover] at *
  omega
-- END CLAIM: POP-005

inductive SIREvent where
  | infection (count : Int)
  | recovery (count : Int)
  | vaccination (count : Int)

def sirStep (p : SIR) : SIREvent → SIR
  | .infection n => infect p n
  | .recovery n => recover p n
  | .vaccination n => vaccinate p n

def sirRun (p : SIR) : List SIREvent → SIR
  | [] => p
  | e :: es => sirRun (sirStep p e) es

private theorem step_conserves (p : SIR) (e : SIREvent) :
    sirTotal (sirStep p e) = sirTotal p := by
  cases e with
  | infection n => exact infection_conserves_population p n
  | recovery n => exact recovery_conserves_population p n
  | vaccination n => exact vaccination_conserves_population p n

-- CLAIM: POP-006
theorem sir_trace_conserves_population (p : SIR) (events : List SIREvent) :
    sirTotal (sirRun p events) = sirTotal p := by
  induction events generalizing p with
  | nil => rfl
  | cons e es ih =>
    simp only [sirRun, ih, step_conserves]
-- END CLAIM: POP-006

-- CLAIM: POP-007
theorem infection_does_not_increase_susceptible (p : SIR) (n : Int) (hn : 0 ≤ n) :
    (infect p n).susceptible ≤ p.susceptible := by
  simp only [infect]
  omega
-- END CLAIM: POP-007

-- CLAIM: POP-008
theorem recovery_does_not_decrease_removed (p : SIR) (n : Int) (hn : 0 ≤ n) :
    p.removed ≤ (recover p n).removed := by
  simp only [recover]
  omega
-- END CLAIM: POP-008

-- CLAIM: POP-009
theorem infections_equal_susceptible_loss (p : SIR) (a b : Int) :
    p.susceptible - (infect (infect p a) b).susceptible = a + b := by
  simp only [infect]
  omega
-- END CLAIM: POP-009

structure SEIR where
  susceptible : Int
  exposed : Int
  infectious : Int
  removed : Int
  deriving Repr

def seirTotal (p : SEIR) : Int :=
  p.susceptible + p.exposed + p.infectious + p.removed

def seirStep (p : SEIR) (exposures progression removals : Int) : SEIR :=
  ⟨p.susceptible - exposures, p.exposed + exposures - progression,
   p.infectious + progression - removals, p.removed + removals⟩

-- CLAIM: POP-010
theorem seir_conserves_population (p : SEIR) (e i r : Int) :
    seirTotal (seirStep p e i r) = seirTotal p := by
  simp only [seirTotal, seirStep]
  omega
-- END CLAIM: POP-010

-- CLAIM: POP-011
theorem seir_feasible_step_nonnegative (p : SEIR) (e i r : Int)
    (hp : 0 ≤ p.susceptible ∧ 0 ≤ p.exposed ∧ 0 ≤ p.infectious ∧ 0 ≤ p.removed)
    (he : 0 ≤ e ∧ e ≤ p.susceptible)
    (hi : 0 ≤ i ∧ i ≤ p.exposed + e)
    (hr : 0 ≤ r ∧ r ≤ p.infectious + i) :
    let q := seirStep p e i r
    0 ≤ q.susceptible ∧ 0 ≤ q.exposed ∧ 0 ≤ q.infectious ∧ 0 ≤ q.removed := by
  simp only [seirStep]
  omega
-- END CLAIM: POP-011

-- CLAIM: POP-012
theorem seir_infectious_grows_iff_progression_exceeds_removal
    (p : SEIR) (e i r : Int) :
    p.infectious < (seirStep p e i r).infectious ↔ r < i := by
  simp only [seirStep]
  omega
-- END CLAIM: POP-012

structure Association where
  a : Int
  b : Int
  complex : Int
  deriving Repr

def associate (p : Association) (n : Int) : Association :=
  ⟨p.a - n, p.b - n, p.complex + n⟩

-- CLAIM: POP-013
theorem association_conserves_a_moiety (p : Association) (n : Int) :
    (associate p n).a + (associate p n).complex = p.a + p.complex := by
  simp only [associate]
  omega
-- END CLAIM: POP-013

-- CLAIM: POP-014
theorem association_conserves_b_moiety (p : Association) (n : Int) :
    (associate p n).b + (associate p n).complex = p.b + p.complex := by
  simp only [associate]
  omega
-- END CLAIM: POP-014

-- CLAIM: POP-015
theorem association_reduces_particle_count (p : Association) (n : Int) :
    (associate p n).a + (associate p n).b + (associate p n).complex =
      p.a + p.b + p.complex - n := by
  simp only [associate]
  omega
-- END CLAIM: POP-015

structure EnzymeState where
  enzyme : Int
  substrate : Int
  complex : Int
  product : Int
  deriving Repr

def enzymeTotal (p : EnzymeState) : Int := p.enzyme + p.complex

def substrateTotal (p : EnzymeState) : Int := p.substrate + p.complex + p.product

def bind (p : EnzymeState) (n : Int) : EnzymeState :=
  ⟨p.enzyme - n, p.substrate - n, p.complex + n, p.product⟩

def catalyse (p : EnzymeState) (n : Int) : EnzymeState :=
  ⟨p.enzyme + n, p.substrate, p.complex - n, p.product + n⟩

-- CLAIM: POP-016
theorem binding_conserves_enzyme (p : EnzymeState) (n : Int) :
    enzymeTotal (bind p n) = enzymeTotal p := by
  simp only [enzymeTotal, bind]
  omega
-- END CLAIM: POP-016

-- CLAIM: POP-017
theorem binding_conserves_substrate_moiety (p : EnzymeState) (n : Int) :
    substrateTotal (bind p n) = substrateTotal p := by
  simp only [substrateTotal, bind]
  omega
-- END CLAIM: POP-017

-- CLAIM: POP-018
theorem catalysis_conserves_enzyme (p : EnzymeState) (n : Int) :
    enzymeTotal (catalyse p n) = enzymeTotal p := by
  simp only [enzymeTotal, catalyse]
  omega
-- END CLAIM: POP-018

-- CLAIM: POP-019
theorem catalysis_conserves_substrate_moiety (p : EnzymeState) (n : Int) :
    substrateTotal (catalyse p n) = substrateTotal p := by
  simp only [substrateTotal, catalyse]
  omega
-- END CLAIM: POP-019

-- CLAIM: POP-020
theorem catalytic_cycle_transfers_substrate_to_product (p : EnzymeState) (n : Int) :
    let q := catalyse (bind p n) n
    q.enzyme = p.enzyme ∧ q.complex = p.complex ∧
    q.substrate = p.substrate - n ∧ q.product = p.product + n := by
  simp [catalyse, bind]
-- END CLAIM: POP-020

structure DimerState where
  monomers : Int
  dimers : Int
  deriving Repr

def dimerise (p : DimerState) (n : Int) : DimerState :=
  ⟨p.monomers - 2 * n, p.dimers + n⟩

-- CLAIM: POP-021
theorem dimerisation_conserves_subunits (p : DimerState) (n : Int) :
    (dimerise p n).monomers + 2 * (dimerise p n).dimers =
    p.monomers + 2 * p.dimers := by
  simp only [dimerise]
  omega
-- END CLAIM: POP-021

-- CLAIM: POP-022
theorem feasible_dimerisation_limits_events (p : DimerState) (n : Int)
    (h : 0 ≤ (dimerise p n).monomers) :
    2 * n ≤ p.monomers := by
  simp only [dimerise] at h
  omega
-- END CLAIM: POP-022

structure Patches where
  first : Int
  second : Int
  deriving DecidableEq, Repr

def migrate (p : Patches) (n : Int) : Patches :=
  ⟨p.first - n, p.second + n⟩

def patchTotal (p : Patches) : Int := p.first + p.second

-- CLAIM: POP-023
theorem migration_conserves_total (p : Patches) (n : Int) :
    patchTotal (migrate p n) = patchTotal p := by
  simp only [patchTotal, migrate]
  omega
-- END CLAIM: POP-023

-- CLAIM: POP-024
theorem feasible_migration_nonnegative (p : Patches) (n : Int)
    (hp : 0 ≤ p.first ∧ 0 ≤ p.second) (hn : 0 ≤ n ∧ n ≤ p.first) :
    0 ≤ (migrate p n).first ∧ 0 ≤ (migrate p n).second := by
  simp only [migrate]
  omega
-- END CLAIM: POP-024

-- CLAIM: POP-025
theorem reverse_migration_restores_counts (p : Patches) (n : Int) :
    migrate (migrate p n) (-n) = p := by
  cases p
  simp [migrate, Int.add_assoc]
  omega
-- END CLAIM: POP-025

def migrateRun (p : Patches) : List Int → Patches
  | [] => p
  | n :: ns => migrateRun (migrate p n) ns

-- CLAIM: POP-026
theorem migration_trace_conserves_total (p : Patches) (moves : List Int) :
    patchTotal (migrateRun p moves) = patchTotal p := by
  induction moves generalizing p with
  | nil => rfl
  | cons n ns ih => simp only [migrateRun, ih, migration_conserves_total]
-- END CLAIM: POP-026

structure DemographicEvents where
  births : Int
  deaths : Int
  immigrants : Int
  emigrants : Int
  deriving Repr

def demographicStep (n : Int) (e : DemographicEvents) : Int :=
  n + e.births - e.deaths + e.immigrants - e.emigrants

-- CLAIM: POP-027
theorem demographic_growth_iff_entries_exceed_exits (n : Int) (e : DemographicEvents) :
    n < demographicStep n e ↔ e.deaths + e.emigrants < e.births + e.immigrants := by
  simp only [demographicStep]
  omega
-- END CLAIM: POP-027

-- CLAIM: POP-028
theorem demographic_stationarity_iff_balance (n : Int) (e : DemographicEvents) :
    demographicStep n e = n ↔ e.births + e.immigrants = e.deaths + e.emigrants := by
  simp only [demographicStep]
  omega
-- END CLAIM: POP-028

-- CLAIM: POP-029
theorem demographic_two_period_balance (n : Int) (a b : DemographicEvents) :
    demographicStep (demographicStep n a) b - n =
    (a.births + b.births) + (a.immigrants + b.immigrants) -
      (a.deaths + b.deaths) - (a.emigrants + b.emigrants) := by
  simp only [demographicStep]
  omega
-- END CLAIM: POP-029

-- CLAIM: POP-030
theorem demographic_feasibility (n : Int) (e : DemographicEvents)
    (h : e.deaths + e.emigrants ≤ n + e.births + e.immigrants) :
    0 ≤ demographicStep n e := by
  simp only [demographicStep]
  omega
-- END CLAIM: POP-030

/- A deliberately simple finite-capacity recruitment model, not logistic ODE dynamics. -/
def recruitWithCapacity (population recruits capacity : Nat) : Nat :=
  min (population + recruits) capacity

-- CLAIM: POP-031
theorem recruitment_respects_capacity (n b k : Nat) :
    recruitWithCapacity n b k ≤ k := by
  exact Nat.min_le_right _ _
-- END CLAIM: POP-031

-- CLAIM: POP-032
theorem recruitment_preserves_existing_below_capacity (n b k : Nat) (h : n ≤ k) :
    n ≤ recruitWithCapacity n b k := by
  simp only [recruitWithCapacity, Nat.min_def]
  split <;> omega
-- END CLAIM: POP-032

-- CLAIM: POP-033
theorem recruitment_below_capacity_is_additive (n b k : Nat) (h : n + b ≤ k) :
    recruitWithCapacity n b k = n + b := by
  exact Nat.min_eq_left h
-- END CLAIM: POP-033

-- CLAIM: POP-034
theorem recruitment_at_capacity_is_saturated (b k : Nat) :
    recruitWithCapacity k b k = k := by
  apply Nat.min_eq_right
  omega
-- END CLAIM: POP-034

-- CLAIM: POP-035
theorem two_patches_respect_joint_capacity (n₁ n₂ b₁ b₂ k₁ k₂ : Nat) :
    recruitWithCapacity n₁ b₁ k₁ + recruitWithCapacity n₂ b₂ k₂ ≤ k₁ + k₂ := by
  have h₁ := recruitment_respects_capacity n₁ b₁ k₁
  have h₂ := recruitment_respects_capacity n₂ b₂ k₂
  omega
-- END CLAIM: POP-035

/-!
Empirical statements below express what an appropriately curated record must
satisfy. No data records are fabricated and no universal biological theorem is
asserted. Units are named in each record; Rat permits exact rational encodings.
-/

structure EvolutionObservation where
  organism : String
  experiment : String
  startGeneration : Nat
  endGeneration : Nat
  initialMeanFitness : Rat
  finalMeanFitness : Rat
  earlyGainPerGeneration : Rat
  lateGainPerGeneration : Rat
  deriving Repr

-- CLAIM: POP-036
def lenskiFitnessIncreased (o : EvolutionObservation) : Prop :=
  o.organism = "Escherichia coli" ∧ o.experiment = "LTEE-2000-generations" ∧
  o.startGeneration = 0 ∧ o.endGeneration = 2000 ∧
  o.initialMeanFitness < o.finalMeanFitness
-- END CLAIM: POP-036

-- CLAIM: POP-037
def lenskiFitnessGainDecelerated (o : EvolutionObservation) : Prop :=
  o.organism = "Escherichia coli" ∧ o.experiment = "LTEE-2000-generations" ∧
  o.startGeneration = 0 ∧ o.endGeneration = 2000 ∧
  o.lateGainPerGeneration < o.earlyGainPerGeneration
-- END CLAIM: POP-037

structure CitrateObservation where
  organism : String
  experiment : String
  oxic : Bool
  glucoseLimited : Bool
  citrateAvailable : Bool
  testedPopulations : Nat
  citrateUsingPopulations : Nat
  detectionGeneration : Nat
  ancestralReplaySuccess : Nat
  lateCloneReplaySuccess : Nat
  initialPopulationSize : Rat
  postInnovationPopulationSize : Rat
  deriving Repr

-- CLAIM: POP-038
def citrateInnovationDetected (o : CitrateObservation) : Prop :=
  o.organism = "Escherichia coli" ∧ o.experiment = "LTEE-Cit-plus-2008" ∧
  o.oxic = true ∧ o.glucoseLimited = true ∧ o.citrateAvailable = true ∧
  o.testedPopulations = 12 ∧ o.citrateUsingPopulations = 1 ∧
  30000 < o.detectionGeneration ∧ o.detectionGeneration ≤ 31500
-- END CLAIM: POP-038

-- CLAIM: POP-039
def citrateReplayPositiveOnlyInLaterClones (o : CitrateObservation) : Prop :=
  o.organism = "Escherichia coli" ∧ o.experiment = "LTEE-Cit-plus-2008" ∧
  o.oxic = true ∧ o.glucoseLimited = true ∧ o.citrateAvailable = true ∧
  o.ancestralReplaySuccess = 0 ∧ 0 < o.lateCloneReplaySuccess
-- END CLAIM: POP-039

-- CLAIM: POP-040
def citratePopulationExpansion (o : CitrateObservation) : Prop :=
  o.organism = "Escherichia coli" ∧ o.experiment = "LTEE-Cit-plus-2008" ∧
  o.oxic = true ∧ o.glucoseLimited = true ∧ o.citrateAvailable = true ∧
  o.initialPopulationSize < o.postInnovationPopulationSize
-- END CLAIM: POP-040

structure NoiseObservation where
  organism : String
  experiment : String
  dualReporter : Bool
  intrinsicVariance : Rat
  extrinsicVariance : Rat
  deriving Repr

-- CLAIM: POP-041
def intrinsicExpressionNoiseDetected (o : NoiseObservation) : Prop :=
  o.organism = "Escherichia coli" ∧ o.experiment = "Elowitz-2002-dual-reporter" ∧
  o.dualReporter = true ∧ 0 < o.intrinsicVariance
-- END CLAIM: POP-041

-- CLAIM: POP-042
def extrinsicExpressionNoiseDetected (o : NoiseObservation) : Prop :=
  o.organism = "Escherichia coli" ∧ o.experiment = "Elowitz-2002-dual-reporter" ∧
  o.dualReporter = true ∧ 0 < o.extrinsicVariance
-- END CLAIM: POP-042

structure PersistenceObservation where
  organism : String
  experiment : String
  microfluidicLineages : Bool
  persisterGrowthRate : Rat
  normalGrowthRate : Rat
  regrownSurvivorsSensitive : Bool
  antibioticSurvivors : Nat
  exposedCells : Nat
  deriving Repr

-- CLAIM: POP-043
def persistersGrowMoreSlowly (o : PersistenceObservation) : Prop :=
  o.organism = "Escherichia coli" ∧ o.experiment = "Balaban-2004" ∧
  o.microfluidicLineages = true ∧ o.persisterGrowthRate < o.normalGrowthRate
-- END CLAIM: POP-043

-- CLAIM: POP-044
def persistenceIsNotInheritedResistance (o : PersistenceObservation) : Prop :=
  o.organism = "Escherichia coli" ∧ o.experiment = "Balaban-2004" ∧
  0 < o.antibioticSurvivors ∧ o.antibioticSurvivors < o.exposedCells ∧
  o.regrownSurvivorsSensitive = true
-- END CLAIM: POP-044

structure PredatorRemovalObservation where
  experiment : String
  predator : String
  predatorRemoved : Bool
  initialRichness : Nat
  finalRichness : Nat
  initialMusselCover : Rat
  finalMusselCover : Rat
  deriving Repr

-- CLAIM: POP-045
def starfishRemovalReducesRichness (o : PredatorRemovalObservation) : Prop :=
  o.experiment = "Paine-1966-Mukkaw-Bay" ∧ o.predator = "Pisaster ochraceus" ∧
  o.predatorRemoved = true ∧ o.finalRichness < o.initialRichness
-- END CLAIM: POP-045

-- CLAIM: POP-046
def starfishRemovalPermitsMusselExpansion (o : PredatorRemovalObservation) : Prop :=
  o.experiment = "Paine-1966-Mukkaw-Bay" ∧ o.predator = "Pisaster ochraceus" ∧
  o.predatorRemoved = true ∧ o.initialMusselCover < o.finalMusselCover
-- END CLAIM: POP-046

structure MitePredationObservation where
  experiment : String
  prey : String
  predator : String
  heterogeneousArena : Bool
  completelyProtectedRefuge : Bool
  successiveWaves : Nat
  relationEventuallyEnded : Bool
  deriving Repr

-- CLAIM: POP-047
def heterogeneousMiteSystemOscillated (o : MitePredationObservation) : Prop :=
  o.experiment = "Huffaker-1958-complex-arena" ∧
  o.prey = "Eotetranychus sexmaculatus" ∧ o.predator = "Typhlodromus occidentalis" ∧
  o.heterogeneousArena = true ∧ o.successiveWaves = 3
-- END CLAIM: POP-047

-- CLAIM: POP-048
def oscillationDidNotRequireCompleteRefuge (o : MitePredationObservation) : Prop :=
  o.experiment = "Huffaker-1958-complex-arena" ∧
  o.prey = "Eotetranychus sexmaculatus" ∧ o.predator = "Typhlodromus occidentalis" ∧
  o.heterogeneousArena = true ∧ o.completelyProtectedRefuge = false ∧
  1 < o.successiveWaves
-- END CLAIM: POP-048

structure AlgalCompetitionObservation where
  experiment : String
  firstSpecies : String
  secondSpecies : String
  limitingResource : String
  outcome : String
  siliconPhosphorusRatioRegime : String
  deriving Repr

-- CLAIM: POP-049
def asterionellaWinsPhosphorusLimitation (o : AlgalCompetitionObservation) : Prop :=
  o.experiment = "Tilman-1977" ∧ o.firstSpecies = "Asterionella formosa" ∧
  o.secondSpecies = "Cyclotella meneghiniana" ∧ o.limitingResource = "phosphate" ∧
  o.siliconPhosphorusRatioRegime = "high" ∧ o.outcome = "Asterionella persists; Cyclotella excluded"
-- END CLAIM: POP-049

-- CLAIM: POP-050
def cyclotellaWinsSilicateLimitation (o : AlgalCompetitionObservation) : Prop :=
  o.experiment = "Tilman-1977" ∧ o.firstSpecies = "Asterionella formosa" ∧
  o.secondSpecies = "Cyclotella meneghiniana" ∧ o.limitingResource = "silicate" ∧
  o.siliconPhosphorusRatioRegime = "low" ∧ o.outcome = "Cyclotella persists; Asterionella excluded"
-- END CLAIM: POP-050

end BioLean.Population
