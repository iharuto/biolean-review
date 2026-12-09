import Std

set_option autoImplicit false

/-!
Discrete sequence and inheritance models. Results concern these explicit models;
they are not proofs that every organism obeys the models. Empirical claims below
are predicates on observations, without proofs or supplied observations.
-/
namespace BioLean.Genetics

inductive DNA where
  | A | C | G | T
  deriving DecidableEq, BEq, Repr

inductive RNA where
  | A | C | G | U
  deriving DecidableEq, BEq, Repr

open DNA

def complementBase : DNA → DNA
  | A => T | T => A | C => G | G => C

def complement (s : List DNA) : List DNA := s.map complementBase
def reverseComplement (s : List DNA) : List DNA := (complement s).reverse

-- CLAIM: GEN-001
theorem complementBase_involution (b : DNA) :
    complementBase (complementBase b) = b := by cases b <;> rfl
-- END CLAIM: GEN-001

-- CLAIM: GEN-002
theorem no_self_complementary_base (b : DNA) : complementBase b ≠ b := by
  cases b <;> decide
-- END CLAIM: GEN-002

-- CLAIM: GEN-003
theorem complement_length (s : List DNA) : (complement s).length = s.length := by
  simp [complement]
-- END CLAIM: GEN-003

-- CLAIM: GEN-004
theorem complement_involution (s : List DNA) : complement (complement s) = s := by
  induction s with
  | nil => rfl
  | cons b s ih => simp [complement] at *; exact ⟨complementBase_involution b, ih⟩
-- END CLAIM: GEN-004

-- CLAIM: GEN-005
theorem reverseComplement_involution (s : List DNA) :
    reverseComplement (reverseComplement s) = s := by
  simp [reverseComplement, complement, List.map_reverse, List.map_map, Function.comp_def,
    complementBase_involution]
-- END CLAIM: GEN-005

-- CLAIM: GEN-006
theorem reverseComplement_append (s t : List DNA) :
    reverseComplement (s ++ t) = reverseComplement t ++ reverseComplement s := by
  simp [reverseComplement, complement]
-- END CLAIM: GEN-006

def gcBase : DNA → Nat
  | G | C => 1 | _ => 0
def gcCount : List DNA → Nat
  | [] => 0 | b :: s => gcBase b + gcCount s

-- CLAIM: GEN-007
theorem complement_preserves_gc (s : List DNA) : gcCount (complement s) = gcCount s := by
  induction s with
  | nil => rfl
  | cons b s ih => cases b <;> simp [complement, gcCount, gcBase, complementBase] at * <;> omega
-- END CLAIM: GEN-007

def purineBase : DNA → Nat
  | A | G => 1 | _ => 0
def purineCount : List DNA → Nat
  | [] => 0 | b :: s => purineBase b + purineCount s

-- CLAIM: GEN-008
theorem duplex_purines (s : List DNA) :
    purineCount s + purineCount (complement s) = s.length := by
  induction s with
  | nil => rfl
  | cons b s ih =>
    cases b <;> simp [complement, purineCount, purineBase, complementBase] at * <;> omega
-- END CLAIM: GEN-008

def substitute : List DNA → Nat → DNA → List DNA
  | [], _, _ => []
  | _ :: s, 0, b => b :: s
  | a :: s, n + 1, b => a :: substitute s n b

-- CLAIM: GEN-009
theorem substitution_preserves_length (s : List DNA) (n : Nat) (b : DNA) :
    (substitute s n b).length = s.length := by
  induction s generalizing n with
  | nil => rfl
  | cons a s ih => cases n <;> simp [substitute, ih]
-- END CLAIM: GEN-009

def mismatch (a b : DNA) : Nat := if a = b then 0 else 1
def hamming : List DNA → List DNA → Nat
  | [], t => t.length
  | s, [] => s.length
  | a :: s, b :: t => mismatch a b + hamming s t

-- CLAIM: GEN-010
theorem hamming_self (s : List DNA) : hamming s s = 0 := by
  induction s with
  | nil => rfl
  | cons a s ih => simp [hamming, mismatch, ih]
-- END CLAIM: GEN-010

-- CLAIM: GEN-011
theorem hamming_symmetric (s t : List DNA) : hamming s t = hamming t s := by
  induction s generalizing t with
  | nil => cases t <;> rfl
  | cons a s ih => cases t with
    | nil => rfl
    | cons b t => simp [hamming, mismatch, eq_comm, ih]
-- END CLAIM: GEN-011

private theorem mismatch_complement (a b : DNA) :
    mismatch (complementBase a) (complementBase b) = mismatch a b := by
  cases a <;> cases b <;> decide

-- CLAIM: GEN-012
theorem hamming_complement (s t : List DNA) :
    hamming (complement s) (complement t) = hamming s t := by
  induction s generalizing t with
  | nil => cases t <;> simp [complement, hamming]
  | cons a s ih => cases t with
    | nil => simp [complement, hamming]
    | cons b t =>
      change mismatch (complementBase a) (complementBase b) +
        hamming (complement s) (complement t) = mismatch a b + hamming s t
      rw [mismatch_complement, ih]
-- END CLAIM: GEN-012

def codingToRNA : DNA → RNA
  | A => RNA.A | C => RNA.C | G => RNA.G | T => RNA.U
def rnaToCoding : RNA → DNA
  | RNA.A => A | RNA.C => C | RNA.G => G | RNA.U => T
def transcribeCoding (s : List DNA) : List RNA := s.map codingToRNA

-- CLAIM: GEN-013
theorem transcription_length (s : List DNA) :
    (transcribeCoding s).length = s.length := by simp [transcribeCoding]
-- END CLAIM: GEN-013

-- CLAIM: GEN-014
theorem transcription_roundtrip (s : List DNA) :
    (transcribeCoding s).map rnaToCoding = s := by
  induction s with
  | nil => rfl
  | cons b s ih => cases b <;> simp [transcribeCoding, codingToRNA, rnaToCoding] at * <;> exact ih
-- END CLAIM: GEN-014

-- CLAIM: GEN-015
theorem hamming_zero_iff (s t : List DNA) : hamming s t = 0 ↔ s = t := by
  induction s generalizing t with
  | nil => cases t <;> simp [hamming]
  | cons a s ih =>
    cases t with
    | nil => simp [hamming]
    | cons b t =>
      by_cases h : a = b
      · subst b; simp [hamming, mismatch, ih]
      · simp [hamming, mismatch, h]
-- END CLAIM: GEN-015

abbrev Codon := DNA × DNA × DNA
def bases : List DNA := [T, C, A, G]
def allCodons : List Codon :=
  bases.flatMap fun a => bases.flatMap fun b => bases.map fun c => (a, b, c)
def baseIndex : DNA → Nat
  | T => 0 | C => 1 | A => 2 | G => 3
def codonIndex (c : Codon) : Nat :=
  16 * baseIndex c.1 + 4 * baseIndex c.2.1 + baseIndex c.2.2

-- NCBI transl_table=1, internal codon interpretation (not initiation rules).
def standardCode (c : Codon) : Char :=
  "FFLLSSSSYY**CC*WLLLLPPPPHHQQRRRRIIIMTTTTNNKKSSRRVVVVAAAADDEEGGGG".toList.getD
    (codonIndex c) '?'
-- NCBI transl_table=2. This is a table-level comparison, not a universal
-- mechanistic account of vertebrate mitochondrial translation termination.
def mitochondrialCode (c : Codon) : Char :=
  "FFLLSSSSYY**CCWWLLLLPPPPHHQQRRRRIIMMTTTTNNKKSS**VVVVAAAADDEEGGGG".toList.getD
    (codonIndex c) '?'
def codonsFor (aa : Char) : List Codon := allCodons.filter fun c => standardCode c == aa
def aminoAcids : List Char := "ACDEFGHIKLMNPQRSTVWY".toList

-- CLAIM: GEN-016
theorem codon_count : allCodons.length = 64 := by decide
-- END CLAIM: GEN-016

-- CLAIM: GEN-017
theorem standard_stops : codonsFor '*' = [(T,A,A), (T,A,G), (T,G,A)] := by decide
-- END CLAIM: GEN-017

-- CLAIM: GEN-018
theorem standard_sense_count :
    (allCodons.filter fun c => standardCode c != '*').length = 61 := by decide
-- END CLAIM: GEN-018

-- CLAIM: GEN-019
theorem every_standard_amino_acid_encoded :
    aminoAcids.length = 20 ∧ (aminoAcids.all fun a => !(codonsFor a).isEmpty) = true := by decide
-- END CLAIM: GEN-019

-- CLAIM: GEN-020
theorem code_is_degenerate :
    (T,T,T) ≠ (T,T,C) ∧ standardCode (T,T,T) = standardCode (T,T,C) := by decide
-- END CLAIM: GEN-020

-- CLAIM: GEN-021
theorem internal_methionine_unique : codonsFor 'M' = [(A,T,G)] := by decide
-- END CLAIM: GEN-021

-- CLAIM: GEN-022
theorem internal_tryptophan_unique : codonsFor 'W' = [(T,G,G)] := by decide
-- END CLAIM: GEN-022

-- CLAIM: GEN-023
theorem leucine_six_codons : (codonsFor 'L').length = 6 := by decide
-- END CLAIM: GEN-023

-- CLAIM: GEN-024
theorem maximal_standard_degeneracy :
    (aminoAcids.all fun a => (codonsFor a).length ≤ 6) = true ∧
    (codonsFor 'R').length = 6 ∧ (codonsFor 'S').length = 6 := by decide
-- END CLAIM: GEN-024

def fourfoldFamilies : List (DNA × DNA) :=
  (bases.flatMap fun a => bases.map fun b => (a,b)).filter fun p =>
    bases.all fun c => standardCode (p.1,p.2,c) == standardCode (p.1,p.2,T)

-- CLAIM: GEN-025
theorem fourfold_family_count : fourfoldFamilies.length = 8 := by decide
-- END CLAIM: GEN-025

-- CLAIM: GEN-026
theorem vertebrate_mitochondrial_reassignments :
    (allCodons.filter fun c => standardCode c != mitochondrialCode c) =
      [(T,G,A), (A,T,A), (A,G,A), (A,G,G)] := by decide
-- END CLAIM: GEN-026

-- CLAIM: GEN-027
theorem mitochondrial_table_stops :
    (allCodons.filter fun c => mitochondrialCode c == '*').length = 4 := by decide
-- END CLAIM: GEN-027

-- CLAIM: GEN-028
theorem triplet_insertion_preserves_frame (offset triplets : Nat) :
    (offset + 3 * triplets) % 3 = offset % 3 := by
  simp [Nat.add_mod, Nat.mul_mod]
-- END CLAIM: GEN-028

-- A is the completely dominant allele. Each list entry is an equally weighted
-- gamete outcome; repeats encode equal-probability chromosome choices.
abbrev Genotype := Bool × Bool
def gametes (g : Genotype) : List Bool := [g.1, g.2]
def cross (a b : Genotype) : List Genotype :=
  (gametes a).flatMap fun x => (gametes b).map fun y => (x,y)
def dosage (g : Genotype) : Nat := (if g.1 then 1 else 0) + (if g.2 then 1 else 0)
def dominant (g : Genotype) : Bool := g.1 || g.2
def heterozygote : Genotype := (true,false)
def recessive : Genotype := (false,false)
def homoDominant : Genotype := (true,true)

-- CLAIM: GEN-029
theorem cross_has_four_gamete_pairs (a b : Genotype) : (cross a b).length = 4 := by
  rcases a with ⟨a₁,a₂⟩; rcases b with ⟨b₁,b₂⟩
  rfl
-- END CLAIM: GEN-029

-- CLAIM: GEN-030
theorem monohybrid_genotype_ratio :
    ([0,1,2].map fun n => ((cross heterozygote heterozygote).filter fun g => dosage g == n).length)
      = [1,2,1] := by decide
-- END CLAIM: GEN-030

-- CLAIM: GEN-031
theorem monohybrid_dominant_ratio :
    ((cross heterozygote heterozygote).filter dominant).length = 3 ∧
    ((cross heterozygote heterozygote).filter fun g => !dominant g).length = 1 := by decide
-- END CLAIM: GEN-031

-- CLAIM: GEN-032
theorem testcross_equal_phenotypes :
    ((cross heterozygote recessive).filter dominant).length = 2 ∧
    ((cross heterozygote recessive).filter fun g => !dominant g).length = 2 := by decide
-- END CLAIM: GEN-032

-- CLAIM: GEN-033
theorem opposite_homozygotes_all_heterozygous :
    ((cross homoDominant recessive).all fun g => dosage g == 1) = true := by decide
-- END CLAIM: GEN-033

def dihybridOutcomes : List (Bool × Bool) :=
  (cross heterozygote heterozygote).flatMap fun g₁ =>
    (cross heterozygote heterozygote).map fun g₂ => (dominant g₁, dominant g₂)

-- CLAIM: GEN-034
theorem independent_dihybrid_ratio :
    ([(true,true),(true,false),(false,true),(false,false)].map fun p =>
      (dihybridOutcomes.filter fun q => q == p).length) = [9,3,3,1] := by decide
-- END CLAIM: GEN-034

-- CLAIM: GEN-035
theorem allele_dosage_parent_symmetric (maternal paternal : Bool) :
    dosage (maternal,paternal) = dosage (paternal,maternal) := by
  cases maternal <;> cases paternal <;> decide
-- END CLAIM: GEN-035

/- Empirical observation predicates.
Integers are normalized assay signals in a declared common unit. No values are
provided. Detection and matching fields are requirements to inspect in the paper.
These definitions are neither proofs of experiments nor statistical models.
-/
structure DensityObservation where
  ecoli : Bool
  shiftedHeavyToLight : Bool
  elapsedGenerationTenths : Nat
  heavyDetected : Bool
  hybridDetected : Bool
  lightDetected : Bool

-- CLAIM: GEN-036
def first_generation_hybrid (o : DensityObservation) : Prop :=
  o.ecoli = true ∧ o.shiftedHeavyToLight = true ∧ o.elapsedGenerationTenths = 10 ∧
  o.hybridDetected = true ∧ o.heavyDetected = false ∧ o.lightDetected = false
-- END CLAIM: GEN-036

-- CLAIM: GEN-037
def second_generation_two_bands (o : DensityObservation) : Prop :=
  o.ecoli = true ∧ o.shiftedHeavyToLight = true ∧ o.elapsedGenerationTenths = 19 ∧
  o.hybridDetected = true ∧ o.lightDetected = true ∧ o.heavyDetected = false
-- END CLAIM: GEN-037

structure PhageLabelObservation where
  phageT2 : Bool
  blenderTreatment : Bool
  phosphorusReleasedPercent : Nat
  sulfurReleasedPercent : Nat

-- CLAIM: GEN-038
def phage_labels_differential_release (o : PhageLabelObservation) : Prop :=
  o.phageT2 = true ∧ o.blenderTreatment = true ∧
  o.phosphorusReleasedPercent ≤ 100 ∧ o.sulfurReleasedPercent ≤ 100 ∧
  o.phosphorusReleasedPercent < o.sulfurReleasedPercent
-- END CLAIM: GEN-038

structure TransformationObservation where
  pneumococcusTypeIIIExtract : Bool
  competentRecipient : Bool
  untreatedTransforms : Bool
  dnaseTreatedTransforms : Bool
  rnaseTreatedTransforms : Bool

-- CLAIM: GEN-039
def dnase_inactivates_transforming_fraction (o : TransformationObservation) : Prop :=
  o.pneumococcusTypeIIIExtract = true ∧ o.competentRecipient = true ∧
  o.untreatedTransforms = true ∧ o.dnaseTreatedTransforms = false
-- END CLAIM: GEN-039

-- CLAIM: GEN-040
def rnase_preserves_transforming_fraction (o : TransformationObservation) : Prop :=
  o.pneumococcusTypeIIIExtract = true ∧ o.competentRecipient = true ∧
  o.untreatedTransforms = true ∧ o.rnaseTreatedTransforms = true
-- END CLAIM: GEN-040

structure CellFreeObservation where
  ecoliExtract : Bool
  polyUAdded : Bool
  matchedAssays : Bool
  pheWithoutTemplate : Int
  pheWithPolyU : Int
  pheWithPolyUAndRnase : Int

-- CLAIM: GEN-041
def polyU_stimulates_phenylalanine (o : CellFreeObservation) : Prop :=
  o.ecoliExtract = true ∧ o.polyUAdded = true ∧ o.matchedAssays = true ∧
  o.pheWithPolyU > o.pheWithoutTemplate
-- END CLAIM: GEN-041

-- CLAIM: GEN-042
def rnase_inhibits_polyU_incorporation (o : CellFreeObservation) : Prop :=
  o.ecoliExtract = true ∧ o.polyUAdded = true ∧ o.matchedAssays = true ∧
  o.pheWithPolyUAndRnase < o.pheWithPolyU
-- END CLAIM: GEN-042

structure RNAiObservation where
  celegansInjection : Bool
  injectedTarget : String
  reporterStrainPD4251 : Bool
  matchedTargetAndDose : Bool
  dsRNAInterferenceScore : Int
  senseRNAInterferenceScore : Int
  antisenseRNAInterferenceScore : Int
  homologousTargetReduced : Bool
  unrelatedTargetReduced : Bool

-- CLAIM: GEN-043
def dsRNA_stronger_than_single_strands (o : RNAiObservation) : Prop :=
  o.celegansInjection = true ∧ o.injectedTarget = "unc-22" ∧
  o.matchedTargetAndDose = true ∧
  o.dsRNAInterferenceScore > o.senseRNAInterferenceScore ∧
  o.dsRNAInterferenceScore > o.antisenseRNAInterferenceScore
-- END CLAIM: GEN-043

-- CLAIM: GEN-044
def rnai_sequence_specificity (o : RNAiObservation) : Prop :=
  o.celegansInjection = true ∧ o.reporterStrainPD4251 = true ∧
  o.injectedTarget = "lacZ" ∧ o.homologousTargetReduced = true ∧
  o.unrelatedTargetReduced = false
-- END CLAIM: GEN-044

inductive ChimericGuideDesign where
  | jinek2012Long
  | jinek2012Short
  | other
  deriving DecidableEq, BEq, Repr

structure Cas9Observation where
  purifiedSpCas9 : Bool
  complementaryTargetWithPAM : Bool
  matchedAssays : Bool
  chimericGuideDesign : ChimericGuideDesign
  dualRNAcleavage : Int
  crRNAaloneCleavage : Int
  chimericGuideCleavage : Int
  noGuideCleavage : Int

-- CLAIM: GEN-045
def dualRNA_supports_cas9_cleavage (o : Cas9Observation) : Prop :=
  o.purifiedSpCas9 = true ∧ o.complementaryTargetWithPAM = true ∧
  o.matchedAssays = true ∧ o.dualRNAcleavage > o.crRNAaloneCleavage
-- END CLAIM: GEN-045

-- CLAIM: GEN-046
def chimeric_guide_supports_cleavage (o : Cas9Observation) : Prop :=
  o.purifiedSpCas9 = true ∧ o.complementaryTargetWithPAM = true ∧
  o.matchedAssays = true ∧ o.chimericGuideDesign = ChimericGuideDesign.jinek2012Long ∧
  o.chimericGuideCleavage > o.noGuideCleavage
-- END CLAIM: GEN-046

inductive EditingMethod where
  | cas9 | cytosineEditor | adenineEditor | primeEditor
  deriving DecidableEq, BEq, Repr
structure EditingObservation where
  method : EditingMethod
  humanCulturedCells : Bool
  targetedLocus : String
  guideSpecified : Bool
  matchedControl : Bool
  editedFractionPerMillion : Nat
  controlFractionPerMillion : Nat
  sourceBase : DNA
  productBase : DNA
  insertionObserved : Bool
  deletionObserved : Bool

def editingDetected (o : EditingObservation) : Prop :=
  o.humanCulturedCells = true ∧ o.targetedLocus ≠ "" ∧ o.guideSpecified = true ∧
  o.matchedControl = true ∧ o.editedFractionPerMillion ≤ 1000000 ∧
  o.controlFractionPerMillion ≤ 1000000 ∧
  o.editedFractionPerMillion > o.controlFractionPerMillion

-- CLAIM: GEN-047
def cas9_human_target_editing (o : EditingObservation) : Prop :=
  o.method = EditingMethod.cas9 ∧ o.targetedLocus = "EMX1" ∧ editingDetected o
-- END CLAIM: GEN-047

-- CLAIM: GEN-048
def cytosine_base_conversion (o : EditingObservation) : Prop :=
  o.method = EditingMethod.cytosineEditor ∧ editingDetected o ∧
  o.sourceBase = C ∧ o.productBase = T
-- END CLAIM: GEN-048

-- CLAIM: GEN-049
def adenine_base_conversion (o : EditingObservation) : Prop :=
  o.method = EditingMethod.adenineEditor ∧ editingDetected o ∧
  o.sourceBase = A ∧ o.productBase = G
-- END CLAIM: GEN-049

-- CLAIM: GEN-050
def prime_editing_indels (insertion deletion : EditingObservation) : Prop :=
  insertion.method = EditingMethod.primeEditor ∧ deletion.method = EditingMethod.primeEditor ∧
  editingDetected insertion ∧ editingDetected deletion ∧
  insertion.insertionObserved = true ∧ deletion.deletionObserved = true
-- END CLAIM: GEN-050

end BioLean.Genetics
