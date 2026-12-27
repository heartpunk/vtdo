import Convergence.Spine
import Convergence.ObserverSketch
import Mathlib.MeasureTheory.OuterMeasure.BorelCantelli
import PaperLib.Probability.Concentration.Hoeffding
import Ayxg.Compatibility
import Fsoa.SymbolicRelation
import Fsoa.Mapping

namespace VTDO
open Ayxg.QfAbv Compatibility

set_option linter.concreteInstances false in
/-- Evaluate the existing typed view; the observed relation is AYXG's. -/
def symbolicStage [FPInterpretation] {H G : Ctx}
    (step : Rel (Env H)) (view : Fsoa.SymbolicView H G) :
    StageView (Env H) (Env G) :=
  StageView.ofReading step (fun h g => Subst.eval view h = g)

open Heartpunk.Convergence
open Heartpunk.Convergence.ObserverSketch

set_option linter.concreteInstances false in
/-- The two implementations can have distinct host contexts. Both are read into
the same observation vocabulary using the existing symbolic substitutions. -/
def symbolicObserverScope [FPInterpretation] {Case : Type} {L R Obs : Ctx}
    (admitted : Case → Prop) (left : Fsoa.SymbolicView L Obs)
    (right : Fsoa.SymbolicView R Obs) :
    ObserverScope Case (Env L ⊕ Env R) (Env Obs) :=
  ⟨admitted, Sum.elim (Subst.eval left) (Subst.eval right)⟩

/-- Instantiate the existing VTDO process rather than define a second learning
process. A model version is the existing native/capture/prediction pipeline.
The semantic requirement is independent of the observation and calibration. -/
def compatibilityProcess {Run Case Raw Obs : Type}
    (scope : ObserverScope Case Raw Obs)
    (native : Case → Raw) (required : Case → Raw → Raw → Prop)
    (laws : ProbabilityOneLaws.{0, 0} Run)
    (modelAt : Run → Nat → Pipeline Case Raw)
    (discovered : Run → Nat → {x // scope.admitted x} → Prop) : Process where
  Run := Run
  Model := Pipeline Case Raw
  Case := {x // scope.admitted x}
  probability := laws
  correct := fun m x => required x.val (m.predicted x.val) (native x.val)
  observedCorrect := fun m x => ObservedCorrect (m.project scope.project) x.val
  modelAt := modelAt
  discovered := discovered

section Attempts

variable {Run Case Raw Obs : Type} [DecidableEq Obs]
    (scope : ObserverScope Case Raw Obs)
    (native : Case → Raw) (required : Case → Raw → Raw → Prop)
    (laws : ProbabilityOneLaws.{0, 0} Run)
    (modelAt : Run → Nat → Pipeline Case Raw)
    (discovered : Run → Nat → {x // scope.admitted x} → Prop)
    (attempt : Run → Nat → {x // scope.admitted x} → Option (CaptureResult Obs))

local notation "P₀" => compatibilityProcess scope native required laws modelAt discovered

/-- Compare the current prediction against the actual returned observation.
An unattempted case and a rejected capture both give no verdict. -/
def compatibilityVerdict : VerdictAt P₀ :=
  fun ω n x => (attempt ω n x).bind fun result =>
    (compareCapture (scope.project ((modelAt ω n).predicted x.val)) result).toOption

local notation "V₀" => compatibilityVerdict scope native required laws modelAt discovered attempt

theorem compatibilityVerdict_unattempted (ω : Run) (n : Nat) (x : (P₀).Case)
    (h : attempt ω n x = none) : V₀ ω n x = none := by
  simp [compatibilityVerdict, h]

theorem compatibilityVerdict_rejected (ω : Run) (n : Nat) (x : (P₀).Case)
    (reason : CaptureFailure) (h : attempt ω n x = some (.error reason)) :
    V₀ ω n x = none := by
  simp [compatibilityVerdict, h, compareCapture, Except.toOption]

/-- Pointwise comparison for an admitted, usable, calibrated observation.
Fidelity relates the actual record directly to the projected instrumented
execution. No assumption about a hypothetical pipeline's recorded field. -/
theorem compatibilityVerdict_accepted_iff
    (adequacy : ObservationAdequacy scope required)
    (ω : Run) (n : Nat) (x : (P₀).Case) (record : Obs)
    (accepted : attempt ω n x = some (.ok record))
    (faithful : record = scope.project ((modelAt ω n).instrumentedSpec x.val))
    (quiet : Noninterfering (fun y => scope.project (native y))
      ((modelAt ω n).project scope.project) x.val) :
    (V₀ ω n x = some true ↔ (P₀).correct (modelAt ω n) x) ∧
    (V₀ ω n x = some false ↔ ¬ (P₀).correct (modelAt ω n) x) := by
  have calibrated : record = scope.project (native x.val) := faithful.trans quiet
  have goal := adequacy.characterizes x.val x.property ((modelAt ω n).predicted x.val) (native x.val)
  simp [compatibilityVerdict, accepted, compareCapture, Except.toOption, calibrated,
    compatibilityProcess, goal]

/-- Sufficient calibration only on successful attempts, after a casewise
cutoff. This supplies no availability, discovery, repair or retention. -/
theorem compatibility_eventual_positive_soundness
    (adequacy : ObservationAdequacy scope required)
    (calibration : ∀ x, laws.AlmostSure (fun ω =>
      ∃ s, ∀ n, s ≤ n → ∀ record, attempt ω n x = some (.ok record) →
        record = scope.project ((modelAt ω n).instrumentedSpec x.val) ∧
        Noninterfering (fun y => scope.project (native y))
          ((modelAt ω n).project scope.project) x.val)) :
    EventualPositiveSoundness P₀ V₀ := by
  intro x
  refine laws.monotone ?_ (calibration x)
  rintro ω ⟨s, hs⟩
  refine ⟨s, ?_⟩
  intro n hn pass
  cases h : attempt ω n x with
  | none => simp [compatibilityVerdict, h] at pass
  | some result =>
    cases result with
    | error reason => simp [compatibilityVerdict, h, compareCapture, Except.toOption] at pass
    | ok record =>
      obtain ⟨hf, hq⟩ := hs n hn record h
      exact (compatibilityVerdict_accepted_iff scope native required laws modelAt discovered
        attempt adequacy ω n x record h hf hq).1.mp pass

end Attempts

-- Request includes the agreed pre-state, instruction, and environment.
-- Outcome includes guest-visible first exit, not just successful retirement.
abbrev Behavior (Request Outcome : Type) := Request → Set Outcome

set_option linter.concreteInstances false in
/-- Use AYXG predicates to restrict typed requests before comparing backends.
    The schema can include instruction and environment slots. -/
abbrev Admitted [FPInterpretation] (Γ : Ctx) (guard : Fsoa.Constraints Γ) :=
  {env : Env Γ // guard.Holds env}

structure Boundary (Request Outcome : Type) where
  State : Type
  entry : Request → State → Prop
  firstExit : State → Outcome → Prop

def Boundary.behavior (b : Boundary R O) : Behavior R O :=
  fun r => {o | ∃ s, b.entry r s ∧ b.firstExit s o}

structure Boundary.Covered (b : Boundary R O) : Prop where
  nonemptyScope : Nonempty R
  enters : ∀ r, ∃ s, b.entry r s
  exits : ∀ r s, b.entry r s → ∃ o, b.firstExit s o

/-- Read the endpoints to classify an exit, but keep the concrete entry as
the state for coverage. A successful exit from a different entry with the
same observation cannot satisfy this entry's coverage obligation. -/
def ofStage {S A R O : Type} (v : StageView S A)
    (read : S → A) (entry : R → S → Prop) (classify : A → A → Option O) :
    Boundary R O :=
  ⟨S, entry, fun s o => ∃ t, v.rel s t ∧ classify (read s) (read t) = some o⟩

/-- Negative control: true and false project to the same observation, but
only true can exit. The false entry still blocks coverage. -/
theorem rejects_hidden_stall :
    ¬ (ofStage
      (StageView.ofReading (fun s _ : Bool => s = true) (fun (_ : Bool) (_ : Unit) => True))
      (fun _ : Bool => ()) (fun (_ : Unit) (_ : Bool) => True)
      (fun _ _ : Unit => some ())).Covered := by
  intro h
  obtain ⟨_, _, hstep, _⟩ := h.exits () false trivial
  cases hstep

def bad (left right : Boundary R O) : Set R :=
  {r | left.behavior r ≠ right.behavior r ∨
    ¬ (∃ s, left.entry r s) ∨ ¬ (∃ s, right.entry r s) ∨
    (∃ s, left.entry r s ∧ ¬ ∃ o, left.firstExit s o) ∨
    (∃ s, right.entry r s ∧ ¬ ∃ o, right.firstExit s o)}

structure StrictRange (impl : Boundary R O) (old tighter : Behavior R O) : Prop where
  covered : impl.Covered
  sound : ∀ r, impl.behavior r ⊆ tighter r
  noWidening : ∀ r, tighter r ⊆ old r
  strict : ∃ r o, o ∈ old r ∧ o ∉ tighter r

structure DefinedSemantics (impl : Boundary R O) (rule : Behavior R O) : Prop where
  covered : impl.Covered
  exactRule : ∀ r, impl.behavior r = rule r

/-- One ledger row, keyed externally by a frozen claim ID. These are proof
    slots, not counters; an extra proof cannot add another point. -/
structure RowEvidence (impl : Boundary R O) (old tighter rule : Behavior R O) where
  range : Option (PLift (StrictRange impl old tighter))
  semantics : Option (PLift (DefinedSemantics impl rule))

theorem bad_subset_open (left right : Boundary R O)
    (hl : left.Covered) (hr : right.Covered) (openPart : Set R)
    (agree : ∀ r, r ∉ openPart → left.behavior r = right.behavior r) :
    bad left right ⊆ openPart := by
  intro r h
  by_contra outside
  rcases h with h | h | h | ⟨s, hs, h⟩ | ⟨s, hs, h⟩
  · exact h (agree r outside)
  · exact h (hl.enters r)
  · exact h (hr.enters r)
  · exact h (hl.exits r s hs)
  · exact h (hr.exits r s hs)

/-- Only the needed interface here. Instantiate with Measure on measurable
    requests; using a separate law on sample batches is intentional. -/
structure Mass (A P : Type) [LE P] where
  prob : Set A → P
  mono : ∀ {s t}, s ⊆ t → prob s ≤ prob t

theorem mass_bad_le_open [Preorder P] (law : Mass R P) (l r : Boundary R O)
    (hl : l.Covered) (hr : r.Covered) (openPart : Set R)
    (agree : ∀ q, q ∉ openPart → l.behavior q = r.behavior q) :
    law.prob (bad l r) ≤ law.prob openPart :=
  law.mono (bad_subset_open l r hl hr openPart agree)

/-- Confidence binds the whole experiment (including its acceptance rule).
    No right to conclude a theorem just by populating observed sample rows. -/
structure PAC [Preorder P] (requests : Mass R P) (samples : Mass W P)
    (l r : Boundary R O) (ε δ : P) (accepts : W → Prop) : Prop where
  falseAccept : samples.prob {w | accepts w ∧ ε < requests.prob (bad l r)} ≤ δ

theorem pac_of_open [Preorder P] (requests : Mass R P) (samples : Mass W P)
    (l r : Boundary R O) (hl : l.Covered) (hr : r.Covered) (openPart : Set R)
    (agree : ∀ q, q ∉ openPart → l.behavior q = r.behavior q)
    (ε δ : P) (accepts : W → Prop)
    (bound : samples.prob {w | accepts w ∧ ε < requests.prob openPart} ≤ δ) :
    PAC requests samples l r ε δ accepts := by
  refine ⟨le_trans (samples.mono ?_) bound⟩
  intro w hw
  exact ⟨hw.1, lt_of_lt_of_le hw.2 (mass_bad_le_open requests l r hl hr openPart agree)⟩

section AliasedCAdd
abbrev Word := BitVec 64
-- Toy admitted slice: ordinary C.ADD with rd = rs2 ≠ x0, no traps/interrupts.
-- Each request carries the one old word and the old PC.
abbrev Request := Word × Word
inductive Outcome where
  | retired (rd pc : Word)
  | trap

def caddRule (q : Request) : Set Outcome :=
  {o | o = .retired (q.1 + q.1) (q.2 + 2)}

def toyCAdd : Boundary Request Outcome :=
  ⟨Request, fun q s => s = q, fun s o => o ∈ caddRule s⟩

theorem toyCAdd_covered : toyCAdd.Covered :=
  ⟨⟨(0, 0)⟩, fun q => ⟨q, rfl⟩, fun _ s _ => ⟨.retired (s.1 + s.1) (s.2 + 2), rfl⟩⟩

theorem toyCAdd_defined : DefinedSemantics toyCAdd caddRule := by
  refine ⟨toyCAdd_covered, ?_⟩
  intro q
  ext o
  constructor
  · rintro ⟨s, hs, ho⟩
    change s = q at hs
    subst s
    exact ho
  · intro ho
    exact ⟨q, rfl, ho⟩

theorem toyCAdd_tightens : StrictRange toyCAdd (fun _ => Set.univ) caddRule := by
  refine ⟨toyCAdd_covered, ?_, fun _ _ _ => trivial, ?_⟩
  · intro q
    rw [toyCAdd_defined.exactRule q]
  · exact ⟨(0, 0), .trap, trivial, fun h => Outcome.noConfusion h⟩

#print axioms toyCAdd_tightens
#print axioms mass_bad_le_open
#print axioms pac_of_open
end AliasedCAdd
end VTDO

-- PaperLib bridge (Lean 4.36.0; PaperLib a3e4347d2b7bb56d2ce731b661b1faa28e080304).

open MeasureTheory ProbabilityTheory
open scoped BigOperators

namespace VTDO

open Heartpunk.Convergence

/-- First Borel–Cantelli for the actual false passes. The measure must
support the process's probability-one claims. No independence is needed. -/
theorem eventual_positive_soundness_of_finite_false_pass_sum
    (P : Process) (v : VerdictAt P) [MeasurableSpace P.Run]
    (μ : Measure P.Run) [IsProbabilityMeasure μ]
    (transfer : ∀ p : P.Run → Prop, (∀ᵐ ω ∂μ, p ω) → P.probability.AlmostSure p)
    (finiteSum : ∀ x, (∑' n, μ {ω | v ω n x = some true ∧
      ¬ P.correct (P.modelAt ω n) x}) ≠ ⊤) :
    EventualPositiveSoundness P v := by
  intro x
  apply transfer
  refine (MeasureTheory.ae_eventually_notMem
    (s := fun n => {ω | v ω n x = some true ∧ ¬ P.correct (P.modelAt ω n) x})
    (μ := μ) (finiteSum x)).mono ?_
  intro ω h
  obtain ⟨s, hs⟩ := Filter.eventually_atTop.1 h
  exact ⟨s, fun n hn pass => Classical.byContradiction fun wrong =>
    hs n hn ⟨pass, wrong⟩⟩

#print axioms eventual_positive_soundness_of_finite_false_pass_sum

def measureMass [MeasurableSpace A] (μ : Measure A) [IsProbabilityMeasure μ] :
    Mass A ℝ := ⟨μ.real, fun h => measureReal_mono h⟩

/-- Loss is not a free random variable: it is the indicator on the frozen
    open region, evaluated on each draw. -/
noncomputable def openLoss (openPart : Set R) (draw : Fin n → W → R) (i : Fin n) (w : W) :
    ℝ := by
  classical
  exact if draw i w ∈ openPart then 1 else 0

noncomputable def upper (openPart : Set R) (draw : Fin n → W → R) (t : ℝ) (w : W) :
    ℝ := (n : ℝ)⁻¹ * ∑ i : Fin n, openLoss openPart draw i w + t

/-- One-sided bound on the rate of accepting a false compatibility claim.
    The draw interface exposes the common expectation as a proof obligation;
    an i.i.d. sampler with marginals μ can discharge it. -/
theorem pac_from_hoeffding
    {R O W : Type} [MeasurableSpace R] [MeasurableSpace W]
    (μ : Measure R) (P : Measure W) [IsProbabilityMeasure μ] [IsProbabilityMeasure P]
    (l r : Boundary R O) (hl : l.Covered) (hr : r.Covered)
    (openPart : Set R) (agree : ∀ q, q ∉ openPart → l.behavior q = r.behavior q)
    {n : ℕ} (draw : Fin n → W → R) (ε : ℝ) {t : ℝ} (ht : 0 ≤ t)
    (indep : iIndepFun (openLoss openPart draw) P)
    (hMeas : ∀ i, AEMeasurable (openLoss openPart draw i) P)
    (expect : ∀ i, ∫ w, openLoss openPart draw i w ∂P = μ.real openPart)
    (eventMeas : NullMeasurableSet {w | μ.real openPart ≤ upper openPart draw t w} P) :
    PAC (measureMass μ) (measureMass P) l r ε
      (Real.exp (-2 * (n : ℝ) * t ^ 2)) (fun w => upper openPart draw t w ≤ ε) := by
  have bounded : ∀ i, ∀ᵐ w ∂P, openLoss openPart draw i w ∈ Set.Icc (0 : ℝ) 1 := by
    intro i
    exact Filter.Eventually.of_forall fun w => by
      classical
      unfold openLoss
      split <;> simp
  have good : 1 - Real.exp (-2 * (n : ℝ) * t ^ 2) ≤
      P.real {w | μ.real openPart ≤ upper openPart draw t w} := by
    simpa [upper] using hoeffding_mean_le_empiricalMean_add indep hMeas bounded
      (by norm_num : (0 : ℝ) ≤ 1) expect ht
  refine pac_of_open (measureMass μ) (measureMass P) l r hl hr openPart agree ε _ _ ?_
  change P.real {w | upper openPart draw t w ≤ ε ∧ ε < μ.real openPart} ≤ _
  have sub : {w | upper openPart draw t w ≤ ε ∧ ε < μ.real openPart} ⊆
      {w | μ.real openPart ≤ upper openPart draw t w}ᶜ := by
    intro w hw
    exact fun hn => (not_le_of_gt (lt_of_le_of_lt hw.1 hw.2)) hn
  calc
    _ ≤ P.real ({w | μ.real openPart ≤ upper openPart draw t w}ᶜ) :=
      measureReal_mono sub
    _ ≤ _ := by
      rw [probReal_compl_eq_one_sub₀ eventMeas]
      linarith

#print axioms pac_from_hoeffding
#print axioms compatibilityVerdict_unattempted
#print axioms compatibilityVerdict_rejected
#print axioms compatibilityVerdict_accepted_iff
#print axioms compatibility_eventual_positive_soundness
#print axioms rejects_hidden_stall
end VTDO
