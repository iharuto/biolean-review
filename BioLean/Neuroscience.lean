import Std

/-!
Small, explicitly defined discrete neuroscience models.
The mathematical results below concern these models, not biological truth.
The final empirical declarations are open predicates on observations; no data
or evidence is fabricated and no empirical claim is asserted as a theorem.
-/
namespace BioLean.Neuroscience

inductive Sign where
  | excitatory | inhibitory
  deriving DecidableEq, Repr

def combine : Sign → Sign → Sign
  | .excitatory, s => s
  | .inhibitory, .excitatory => .inhibitory
  | .inhibitory, .inhibitory => .excitatory

def signal (s : Sign) (x : Bool) : Bool :=
  match s with
  | .excitatory => x
  | .inhibitory => !x

def pathSign : List Sign → Sign
  | [] => .excitatory
  | s :: ss => combine s (pathSign ss)

-- CLAIM: NEU-001
theorem combine_associative (a b c : Sign) :
    combine (combine a b) c = combine a (combine b c) := by
  cases a <;> cases b <;> cases c <;> rfl
-- END CLAIM: NEU-001

-- CLAIM: NEU-002
theorem signal_composition (a b : Sign) (x : Bool) :
    signal (combine a b) x = signal a (signal b x) := by
  cases a <;> cases b <;> cases x <;> rfl
-- END CLAIM: NEU-002

-- CLAIM: NEU-003
theorem concatenated_path (p q : List Sign) :
    pathSign (p ++ q) = combine (pathSign p) (pathSign q) := by
  induction p with
  | nil => rfl
  | cons a p ih => simp only [List.cons_append, pathSign, ih, combine_associative]
-- END CLAIM: NEU-003

-- CLAIM: NEU-004
theorem double_inhibition (x : Bool) :
    signal (pathSign [.inhibitory, .inhibitory]) x = x := by
  cases x <;> rfl
-- END CLAIM: NEU-004

-- CLAIM: NEU-005
theorem excitatory_relay (p : List Sign) (x : Bool) :
    signal (pathSign (.excitatory :: p)) x = signal (pathSign p) x := by
  rfl
-- END CLAIM: NEU-005

-- CLAIM: NEU-006
theorem inhibitory_relay (p : List Sign) (x : Bool) :
    signal (pathSign (.inhibitory :: p)) x = !(signal (pathSign p) x) := by
  cases h : pathSign p <;> cases x <;> simp [pathSign, h, combine, signal]
-- END CLAIM: NEU-006

-- CLAIM: NEU-007
theorem duplicated_path_positive (p : List Sign) :
    pathSign (p ++ p) = .excitatory := by
  rw [concatenated_path]
  cases pathSign p <;> rfl
-- END CLAIM: NEU-007

-- CLAIM: NEU-008
theorem inserted_inhibitory_pair (p q : List Sign) :
    pathSign (p ++ [.inhibitory, .inhibitory] ++ q) = pathSign (p ++ q) := by
  simp only [concatenated_path]
  cases pathSign p <;> cases pathSign q <;> rfl
-- END CLAIM: NEU-008

/- Integer-valued currents are scaled discrete model units, not measured pA. -/
def fires (exc inh threshold : Int) : Prop := threshold ≤ exc - inh

-- CLAIM: NEU-009
theorem excitation_monotone (e₁ e₂ i θ : Int)
    (he : e₁ ≤ e₂) (hf : fires e₁ i θ) : fires e₂ i θ := by
  unfold fires at *
  omega
-- END CLAIM: NEU-009

-- CLAIM: NEU-010
theorem inhibition_monotone (e i₁ i₂ θ : Int)
    (hi : i₁ ≤ i₂) (hf : fires e i₂ θ) : fires e i₁ θ := by
  unfold fires at *
  omega
-- END CLAIM: NEU-010

-- CLAIM: NEU-011
theorem threshold_monotone (e i θ₁ θ₂ : Int)
    (hθ : θ₁ ≤ θ₂) (hf : fires e i θ₂) : fires e i θ₁ := by
  unfold fires at *
  omega
-- END CLAIM: NEU-011

-- CLAIM: NEU-012
theorem common_input_offset (e i θ c : Int) :
    fires (e + c) (i + c) θ ↔ fires e i θ := by
  unfold fires
  omega
-- END CLAIM: NEU-012

-- CLAIM: NEU-013
theorem balanced_inputs_silent (e θ : Int) (hθ : 0 < θ) :
    ¬ fires e e θ := by
  unfold fires
  omega
-- END CLAIM: NEU-013

def bit (b : Bool) : Nat := if b then 1 else 0
def threshold2 (a b : Bool) (θ : Nat) : Bool := decide (θ ≤ bit a + bit b)
def gate (exc inh : Bool) : Bool := exc && !inh

-- CLAIM: NEU-014
theorem conjunction_neuron (a b : Bool) :
    threshold2 a b 2 = (a && b) := by
  cases a <;> cases b <;> decide
-- END CLAIM: NEU-014

-- CLAIM: NEU-015
theorem disjunction_neuron (a b : Bool) :
    threshold2 a b 1 = (a || b) := by
  cases a <;> cases b <;> decide
-- END CLAIM: NEU-015

-- CLAIM: NEU-016
theorem inhibitory_veto (exc : Bool) : gate exc true = false := by
  cases exc <;> rfl
-- END CLAIM: NEU-016

-- CLAIM: NEU-017
theorem serial_veto (exc i j : Bool) :
    gate (gate exc i) j = gate exc (i || j) := by
  cases exc <;> cases i <;> cases j <;> rfl
-- END CLAIM: NEU-017

-- CLAIM: NEU-018
theorem shared_inhibition_branches (a b i : Bool) :
    gate (a || b) i = (gate a i || gate b i) := by
  cases a <;> cases b <;> cases i <;> rfl
-- END CLAIM: NEU-018

-- CLAIM: NEU-019
theorem exclusive_response (a b : Bool) :
    gate (a || b) (a && b) = (a != b) := by
  cases a <;> cases b <;> rfl
-- END CLAIM: NEU-019

-- CLAIM: NEU-020
theorem threshold_above_capacity (a b : Bool) (θ : Nat) (hθ : 2 < θ) :
    threshold2 a b θ = false := by
  cases a <;> cases b <;> simp [threshold2, bit] <;> omega
-- END CLAIM: NEU-020

def spikeCount : List Bool → Nat
  | [] => 0
  | b :: bs => bit b + spikeCount bs

-- CLAIM: NEU-021
theorem spike_count_append (xs ys : List Bool) :
    spikeCount (xs ++ ys) = spikeCount xs + spikeCount ys := by
  induction xs with
  | nil => simp [spikeCount]
  | cons b xs ih => simp only [List.cons_append, spikeCount, ih, Nat.add_assoc]
-- END CLAIM: NEU-021

-- CLAIM: NEU-022
theorem spike_count_bound (xs : List Bool) : spikeCount xs ≤ xs.length := by
  induction xs with
  | nil => simp [spikeCount]
  | cons b xs ih => cases b <;> simp [spikeCount, bit] <;> omega
-- END CLAIM: NEU-022

-- CLAIM: NEU-023
theorem silent_train (n : Nat) : spikeCount (List.replicate n false) = 0 := by
  induction n with
  | zero => rfl
  | succ n ih => simp [List.replicate_succ, spikeCount, bit, ih]
-- END CLAIM: NEU-023

-- CLAIM: NEU-024
theorem complemented_spike_bins (xs : List Bool) :
    spikeCount xs + spikeCount (xs.map Bool.not) = xs.length := by
  induction xs with
  | nil => rfl
  | cons b xs ih => cases b <;> simp [spikeCount, bit] <;> omega
-- END CLAIM: NEU-024

-- CLAIM: NEU-025
theorem reversed_spike_count (xs : List Bool) :
    spikeCount xs.reverse = spikeCount xs := by
  induction xs with
  | nil => rfl
  | cons b xs ih => simp [List.reverse_cons, spike_count_append, spikeCount, ih, Nat.add_comm]
-- END CLAIM: NEU-025

/- A one-bin absolute refractory model: after emission the next bin is blocked. -/
def emit (ready input : Bool) : Bool := ready && input
def nextReady (ready input : Bool) : Bool := !(emit ready input)

-- CLAIM: NEU-026
theorem no_consecutive_spikes (r input nextInput : Bool) :
    (emit r input && emit (nextReady r input) nextInput) = false := by
  cases r <;> cases input <;> cases nextInput <;> rfl
-- END CLAIM: NEU-026

-- CLAIM: NEU-027
theorem refractory_two_bin_bound (r input nextInput : Bool) :
    bit (emit r input) + bit (emit (nextReady r input) nextInput) ≤ 1 := by
  cases r <;> cases input <;> cases nextInput <;> decide
-- END CLAIM: NEU-027

-- CLAIM: NEU-028
theorem sustained_drive_one_per_pair (r : Bool) :
    bit (emit r true) + bit (emit (nextReady r true) true) = 1 := by
  cases r <;> rfl
-- END CLAIM: NEU-028

-- CLAIM: NEU-029
theorem refractory_period_two (r : Bool) :
    nextReady (nextReady r true) true = r := by
  cases r <;> rfl
-- END CLAIM: NEU-029

inductive Vigilance where
  | wake | nrem | rem
  deriving DecidableEq, BEq, Repr

def stateCount (s : Vigilance) : List Vigilance → Nat
  | [] => 0
  | x :: xs => (if x = s then 1 else 0) + stateCount s xs

def sleeping (s : Vigilance) : Bool := match s with
  | .wake => false
  | .nrem | .rem => true

def sleepOnset (before after : Vigilance) : Bool := !sleeping before && sleeping after
def sleepTermination (before after : Vigilance) : Bool := sleeping before && !sleeping after

def transitionCount : List Vigilance → Nat
  | [] | [_] => 0
  | a :: b :: xs => (if a = b then 0 else 1) + transitionCount (b :: xs)

-- CLAIM: NEU-030
theorem vigilance_partition (xs : List Vigilance) :
    stateCount .wake xs + stateCount .nrem xs + stateCount .rem xs = xs.length := by
  induction xs with
  | nil => rfl
  | cons a xs ih => cases a <;> simp [stateCount] <;> omega
-- END CLAIM: NEU-030

-- CLAIM: NEU-031
theorem sleep_count_from_complement (xs : List Vigilance) :
    stateCount .nrem xs + stateCount .rem xs = xs.length - stateCount .wake xs := by
  have h := vigilance_partition xs
  omega
-- END CLAIM: NEU-031

-- CLAIM: NEU-032
theorem onset_termination_disjoint (a b : Vigilance) :
    (sleepOnset a b && sleepTermination a b) = false := by
  cases a <;> cases b <;> rfl
-- END CLAIM: NEU-032

-- CLAIM: NEU-033
theorem nrem_to_rem_is_not_sleep_termination :
    sleepTermination .nrem .rem = false := by
  rfl
-- END CLAIM: NEU-033

-- CLAIM: NEU-034
theorem transition_count_bound : (xs : List Vigilance) →
    transitionCount xs ≤ xs.length - 1
  | [] => by decide
  | [a] => by simp [transitionCount]
  | a :: b :: xs => by
      have ih := transition_count_bound (b :: xs)
      simp only [transitionCount, List.length_cons] at *
      split <;> omega
-- END CLAIM: NEU-034

-- CLAIM: NEU-035
theorem constant_vigilance_no_transitions (s : Vigilance) :
    (n : Nat) → transitionCount (List.replicate n s) = 0
  | 0 => rfl
  | 1 => rfl
  | n + 2 => by
      have ih := constant_vigilance_no_transitions s (n + 1)
      simp only [List.replicate_succ, transitionCount, ↓reduceIte] at *
      omega
-- END CLAIM: NEU-035

/- Empirical observation schema. Context tags refer to source-specific protocols.
    Scores are paired/group summaries in identical fixed-point units; they are
    variables, not invented numbers. Statistical uncertainty is not encoded. -/
inductive Protocol where
  | orexinChR2_2007 | locusCoeruleusChR2_2010 | locusCoeruleusHalo_2010
  | mchChETA_2013 | mchTerminalTMN_2013 | orexinHalo_2011
  | mchChR2_2014 | mchAblation_2014 | vlpoGalaninChR2_2018
  | vlpoGalaninDREADD_2018 | parafacialDREADD_2014
  | vtaDopamineChR2_2016 | ventralMedullaChR2_2015
  deriving DecidableEq, Repr

inductive Outcome where
  | wakeLatencyAfterStimulation | wakeProbability | wakeBoutDuration | remBoutDuration
  | swsProbability | putativeSerotonergicDRFiring | nremToRemProbability | wakeTime
  | nremTime | bodyTemperature | swsTime | remProbability
  deriving DecidableEq, Repr

inductive Assay where
  | eegEmg | extracellular | telemetry
  deriving DecidableEq, Repr

structure Observation where
  protocol : Protocol
  speciesMouse : Bool
  assay : Assay
  outcome : Outcome
  initialState : Vigilance
  frequencyHz : Nat
  stimulusDurationSeconds : Nat
  lightPeriod : Bool
  interventionScore : Int
  comparatorScore : Int

def comparison (o : Observation) (p : Protocol) (a : Assay) (m : Outcome)
    (increase : Bool) : Prop :=
  o.speciesMouse = true ∧ o.protocol = p ∧ o.assay = a ∧ o.outcome = m ∧
  (if increase then o.comparatorScore < o.interventionScore
   else o.interventionScore < o.comparatorScore)

-- CLAIM: NEU-036
def orexin_nrem_wake_latency (o : Observation) : Prop :=
  comparison o .orexinChR2_2007 .eegEmg .wakeLatencyAfterStimulation false ∧
  o.initialState = .nrem ∧ o.frequencyHz = 20 ∧
  o.stimulusDurationSeconds = 10 ∧ o.lightPeriod = true
-- END CLAIM: NEU-036

-- CLAIM: NEU-037
def orexin_rem_wake_latency (o : Observation) : Prop :=
  comparison o .orexinChR2_2007 .eegEmg .wakeLatencyAfterStimulation false ∧
  o.initialState = .rem ∧ o.frequencyHz = 20 ∧
  o.stimulusDurationSeconds = 10 ∧ o.lightPeriod = true
-- END CLAIM: NEU-037

-- CLAIM: NEU-038
def locus_coeruleus_awakening (o : Observation) : Prop :=
  comparison o .locusCoeruleusChR2_2010 .eegEmg .wakeProbability true ∧
  o.initialState = .nrem ∧ o.frequencyHz = 5 ∧
  o.stimulusDurationSeconds = 5 ∧ o.lightPeriod = true
-- END CLAIM: NEU-038

-- CLAIM: NEU-039
def locus_coeruleus_wake_maintenance (o : Observation) : Prop :=
  comparison o .locusCoeruleusHalo_2010 .eegEmg .wakeBoutDuration false ∧
  o.stimulusDurationSeconds = 3600 ∧ o.lightPeriod = false
-- END CLAIM: NEU-039

-- CLAIM: NEU-040
def mch_rem_maintenance (o : Observation) : Prop :=
  comparison o .mchChETA_2013 .eegEmg .remBoutDuration true ∧
  o.initialState = .rem ∧ o.frequencyHz = 20 ∧ o.lightPeriod = true
-- END CLAIM: NEU-040

-- CLAIM: NEU-041
def mch_tmn_rem_maintenance (o : Observation) : Prop :=
  comparison o .mchTerminalTMN_2013 .eegEmg .remBoutDuration true ∧
  o.initialState = .rem ∧ o.frequencyHz = 20 ∧ o.lightPeriod = true
-- END CLAIM: NEU-041

-- CLAIM: NEU-042
def orexin_silencing_daytime_sws (o : Observation) : Prop :=
  comparison o .orexinHalo_2011 .eegEmg .swsProbability true ∧
  o.initialState = .wake ∧ o.stimulusDurationSeconds = 60 ∧ o.lightPeriod = true
-- END CLAIM: NEU-042

-- CLAIM: NEU-043
def orexin_silencing_raphe_firing (o : Observation) : Prop :=
  comparison o .orexinHalo_2011 .extracellular .putativeSerotonergicDRFiring false ∧
  o.initialState = .wake ∧ o.stimulusDurationSeconds = 60 ∧ o.lightPeriod = true
-- END CLAIM: NEU-043

-- CLAIM: NEU-044
def mch_nrem_rem_transition (o : Observation) : Prop :=
  comparison o .mchChR2_2014 .eegEmg .nremToRemProbability true ∧
  o.initialState = .nrem ∧ o.frequencyHz = 10
-- END CLAIM: NEU-044

-- CLAIM: NEU-045
def mch_ablation_wake_time (o : Observation) : Prop :=
  comparison o .mchAblation_2014 .eegEmg .wakeTime true
-- END CLAIM: NEU-045

-- CLAIM: NEU-046
def vlpo_galanin_low_frequency_sleep (o : Observation) : Prop :=
  comparison o .vlpoGalaninChR2_2018 .eegEmg .nremTime true ∧
  o.frequencyHz = 2 ∧ o.lightPeriod = false
-- END CLAIM: NEU-046

-- CLAIM: NEU-047
def vlpo_galanin_heat_loss (o : Observation) : Prop :=
  comparison o .vlpoGalaninDREADD_2018 .telemetry .bodyTemperature false
-- END CLAIM: NEU-047

-- CLAIM: NEU-048
def parafacial_slow_wave_sleep (o : Observation) : Prop :=
  comparison o .parafacialDREADD_2014 .eegEmg .swsTime true
-- END CLAIM: NEU-048

-- CLAIM: NEU-049
def vta_dopamine_wake_maintenance (o : Observation) : Prop :=
  comparison o .vtaDopamineChR2_2016 .eegEmg .wakeTime true
-- END CLAIM: NEU-049

-- CLAIM: NEU-050
def ventral_medulla_rem_promotion (o : Observation) : Prop :=
  comparison o .ventralMedullaChR2_2015 .eegEmg .remProbability true ∧
  o.initialState = .nrem
-- END CLAIM: NEU-050

end BioLean.Neuroscience
