import Std

/-!
Heartpunk convergence argument spine.

The probability interfaces below are explicit parameters, not global axioms or a
concrete measure implementation. T01, T02, T02F, and T03 are proved relative
to those interfaces and A01-A04. T04/T05 and S01-S04 remain named open targets.
-/

namespace Heartpunk.Convergence

universe u v w

/-! ## D01-D04: cases, correctness, process, and executable checking -/

-- BEGIN D01-D04
/-- D01-D03: probability-one events and the closure laws used by the spine.

An instance should be supplied by the chosen probability development. -/
structure ProbabilityOneLaws (Run : Type u) where
  AlmostSure : (Run → Prop) → Prop
  monotone :
    ∀ {p q : Run → Prop},
      (∀ ω, p ω → q ω) → AlmostSure p → AlmostSure q
  and_events :
    ∀ {p q : Run → Prop},
      AlmostSure p → AlmostSure q →
      AlmostSure (fun ω => p ω ∧ q ω)
  countable_intersection :
    ∀ (events : Nat → Run → Prop),
      (∀ n, AlmostSure (events n)) →
      AlmostSure (fun ω => ∀ n, events n ω)
  finite_list_intersection :
    ∀ {Index : Type v} (indices : List Index)
      (event : Index → Run → Prop),
      (∀ x, x ∈ indices → AlmostSure (event x)) →
      AlmostSure (fun ω => ∀ x, x ∈ indices → event x ω)

/-- D01-D03: one process, with target correctness kept separate from the
operational observation used by discovery and repair. -/
structure Process where
  Run : Type u
  Model : Type v
  Case : Type w
  probability : ProbabilityOneLaws.{u, w} Run
  correct : Model → Case → Prop
  observedCorrect : Model → Case → Prop
  modelAt : Run → Nat → Model
  discovered : Run → Nat → Case → Prop

/-- A case is permanently correct from some point onward (tail-index form). -/
def EventuallyCorrect {P : Process} (ω : P.Run) (x : P.Case) : Prop :=
  ∃ N, ∀ k, P.correct (P.modelAt ω (N + k)) x

/-- D04: the executable checker agrees with the operational observation. -/
structure ExecutableChecker (P : Process) where
  check : P.Model → P.Case → Bool
  check_ok : ∀ model x, check model x = true ↔ P.observedCorrect model x
-- END D01-D04

/-! ## A01-A04: process assumptions -/

-- BEGIN A01-A04
/-- A01: correctness is retained by each accepted transition, almost surely. -/
def A01MonotonicRetention (P : Process) : Prop :=
  P.probability.AlmostSure (fun ω =>
    ∀ n x,
      P.correct (P.modelAt ω n) x →
      P.correct (P.modelAt ω (n + 1)) x)

/-- A02: an incorrect case cannot remain undiscovered forever, almost surely. -/
def A02FairDiscovery (P : Process) : Prop :=
  ∀ x, P.probability.AlmostSure (fun ω =>
    (∀ n, ¬ P.observedCorrect (P.modelAt ω n) x) →
    ∃ n, P.discovered ω n x)

/-- A03: each discovered case that remains incorrect is repaired later, almost surely. -/
def A03EventualRepair (P : Process) : Prop :=
  ∀ x, P.probability.AlmostSure (fun ω =>
    ∀ discoveredAt,
      P.discovered ω discoveredAt x →
      (∀ n, n ≤ discoveredAt →
        ¬ P.observedCorrect (P.modelAt ω n) x) →
      ∃ n, discoveredAt < n ∧
        P.observedCorrect (P.modelAt ω n) x)

/-- A04: the process's observation is faithful to target correctness. -/
def A04FaithfulComparison (P : Process) : Prop :=
  ∀ model x, P.observedCorrect model x ↔ P.correct model x
-- END A01-A04

/-! ## T01: one case stabilizes -/

-- BEGIN T01
/-- T01: each fixed case is eventually and permanently correct, almost surely. -/
def T01CasewiseStabilization (P : Process) : Prop :=
  ∀ x, P.probability.AlmostSure (fun ω => EventuallyCorrect ω x)

private theorem eventuallyCorrect_of_correct_at
    (P : Process) {ω : P.Run}
    (hRetain : ∀ n y,
      P.correct (P.modelAt ω n) y →
      P.correct (P.modelAt ω (n + 1)) y)
    {x : P.Case} {N : Nat}
    (hCorrect : P.correct (P.modelAt ω N) x) :
    EventuallyCorrect ω x := by
  refine ⟨N, ?_⟩
  intro k
  induction k with
  | zero => exact hCorrect
  | succ k ih => exact hRetain (N + k) x ih

/-- T01 follows from A01-A04. Fairness and repair are applied to the same
observation, then A04 transports repair success to target correctness. -/
theorem case_eventually_always_correct
    (P : Process)
    (hA01 : A01MonotonicRetention P)
    (hA02 : A02FairDiscovery P)
    (hA03 : A03EventualRepair P)
    (hA04 : A04FaithfulComparison P) :
    T01CasewiseStabilization P := by
  intro x
  apply P.probability.monotone
    (p := fun ω =>
      (∀ n y,
        P.correct (P.modelAt ω n) y →
        P.correct (P.modelAt ω (n + 1)) y) ∧
      (((∀ n, ¬ P.observedCorrect (P.modelAt ω n) x) →
        ∃ n, P.discovered ω n x) ∧
       (∀ discoveredAt, P.discovered ω discoveredAt x →
        (∀ n, n ≤ discoveredAt →
          ¬ P.observedCorrect (P.modelAt ω n) x) →
        ∃ n, discoveredAt < n ∧
          P.observedCorrect (P.modelAt ω n) x)))
  · intro ω hAll
    rcases hAll with ⟨hRetain, hDiscoveryAndRepair⟩
    rcases hDiscoveryAndRepair with ⟨hFair, hRepair⟩
    by_cases hObserved : ∃ n, P.observedCorrect (P.modelAt ω n) x
    · obtain ⟨N, hN⟩ := hObserved
      exact eventuallyCorrect_of_correct_at P hRetain ((hA04 _ _).mp hN)
    · have hNever : ∀ n, ¬ P.observedCorrect (P.modelAt ω n) x := by
        intro n hN
        exact hObserved ⟨n, hN⟩
      obtain ⟨discoveredAt, hDiscovered⟩ := hFair hNever
      obtain ⟨N, ⟨_hAfterDiscovery, hN⟩⟩ :=
        hRepair discoveredAt hDiscovered (by
          intro n _hBefore
          exact hNever n)
      exact eventuallyCorrect_of_correct_at P hRetain ((hA04 _ _).mp hN)
  · exact P.probability.and_events hA01
      (P.probability.and_events (hA02 x) (hA03 x))
-- END T01

/-! ## T01 with fallible observations of the current model -/

/-- Outcome for this run, time and case. Only a usable comparison has a Boolean
verdict. An absent or rejected attempt gives none. -/
abbrev VerdictAt (P : Process) := P.Run → Nat → P.Case → Option Bool

/-- Only positive verdicts need eventually be sound. The cutoff is local to
the case and run and need not be available to the process. -/
def EventualPositiveSoundness (P : Process) (v : VerdictAt P) : Prop :=
  ∀ x, P.probability.AlmostSure (fun ω =>
    ∃ s, ∀ n, s ≤ n → v ω n x = some true → P.correct (P.modelAt ω n) x)

/-- Persistent true error without a pass on a suffix requires discovery on
that suffix. A correct case need never be tested again. -/
def SuffixDiscovery (P : Process) (v : VerdictAt P) : Prop :=
  ∀ x, P.probability.AlmostSure (fun ω =>
    ∀ s, (∀ n, s ≤ n → ¬ P.correct (P.modelAt ω n) x ∧ v ω n x ≠ some true) →
      ∃ d, s ≤ d ∧ P.discovered ω d x)

/-- A discovery with uninterrupted error and no pass since s requires a
later positive verdict. This includes an availability obligation. -/
def SuffixRepair (P : Process) (v : VerdictAt P) : Prop :=
  ∀ x, P.probability.AlmostSure (fun ω =>
    ∀ s d, s ≤ d → P.discovered ω d x →
      (∀ n, s ≤ n → n ≤ d → ¬ P.correct (P.modelAt ω n) x ∧ v ω n x ≠ some true) →
      ∃ n, d < n ∧ v ω n x = some true)

/-- Choose the sound suffix inside the common event. If truth never holds
there, discovery and repair give a pass there, contradicting soundness. -/
theorem case_eventually_always_correct_of_suffix
    (P : Process) (v : VerdictAt P)
    (retain : A01MonotonicRetention P)
    (discover : SuffixDiscovery P v) (repair : SuffixRepair P v)
    (sound : EventualPositiveSoundness P v) : T01CasewiseStabilization P := by
  intro x
  refine P.probability.monotone ?_ (P.probability.and_events retain
    (P.probability.and_events (discover x) (P.probability.and_events (repair x) (sound x))))
  rintro ω ⟨hr, hd, hp, s, hs⟩
  by_cases h : ∃ n, s ≤ n ∧ P.correct (P.modelAt ω n) x
  · obtain ⟨n, _, hn⟩ := h
    exact eventuallyCorrect_of_correct_at P hr hn
  · have bad : ∀ n, s ≤ n → ¬ P.correct (P.modelAt ω n) x ∧ v ω n x ≠ some true := by
      intro n hn
      have wrong : ¬ P.correct (P.modelAt ω n) x := fun ht => h ⟨n, hn, ht⟩
      exact ⟨wrong, fun hv => wrong (hs n hn hv)⟩
    obtain ⟨d, hsd, found⟩ := hd s bad
    obtain ⟨n, hdn, pass⟩ := hp s d hsd found (fun i hi _ => bad i hi)
    exact ((bad n (Nat.le_trans hsd (Nat.le_of_lt hdn))).2 pass).elim

namespace EarlyFalsePass

/-- Both versions are wrong. Only the initial version passes. -/
def process : Process where
  Run := Unit
  Model := Bool
  Case := Unit
  probability := {
    AlmostSure := fun p => p ()
    monotone := fun h hp => h () hp
    and_events := fun hp hq => ⟨hp, hq⟩
    countable_intersection := fun _ h => h
    finite_list_intersection := fun _ _ h => h }
  correct := fun _ _ => False
  observedCorrect := fun m _ => m = true
  modelAt := fun _ n => n == 0
  discovered := fun _ _ _ => False

def verdict : VerdictAt process := fun ω n _ => some (process.modelAt ω n)

/-- Whole-history progress is insufficient even with total observations
agreeing with the old observer and exact comparison from step one. -/
theorem regression :
    (∀ ω n x, verdict ω n x = some true ↔ process.observedCorrect (process.modelAt ω n) x) ∧
    (∀ ω n x, 1 ≤ n → (process.observedCorrect (process.modelAt ω n) x ↔
      process.correct (process.modelAt ω n) x)) ∧
    A01MonotonicRetention process ∧ A02FairDiscovery process ∧ A03EventualRepair process ∧
    EventualPositiveSoundness process verdict ∧ ¬ T01CasewiseStabilization process := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro ω n x
    exact Option.some.injEq _ _ |>.to_iff
  · intro ω n x hn
    simp [process, Nat.ne_of_gt hn]
  · exact fun _ _ h => h
  · exact fun _ never => (never 0 rfl).elim
  · exact fun _ _ found => found.elim
  · intro x
    refine ⟨1, ?_⟩
    intro n hn
    simp [verdict, process, Nat.ne_of_gt hn]
  · intro stable
    obtain ⟨_, tail⟩ := stable ()
    exact tail 0

end EarlyFalsePass

#print axioms case_eventually_always_correct_of_suffix
#print axioms EarlyFalsePass.regression

/-! ## T02: countable pointwise convergence -/

/-- A concrete enumeration used to express countability without a library
dependency. -/
-- BEGIN T02
structure CountableCaseEnumeration (Case : Type w) where
  enumerate : Nat → Case
  covers : ∀ x, ∃ n, enumerate n = x

/-- T02: simultaneously for every case, that case is eventually permanently
correct, almost surely. Stabilization times may depend on the case. -/
def T02CountablePointwiseConvergence (P : Process) : Prop :=
  P.probability.AlmostSure (fun ω =>
    ∀ x, EventuallyCorrect ω x)

/-- T02 follows from T01 and a covering countable enumeration. -/
theorem all_cases_eventually_always_correct
    (P : Process) (enumeration : CountableCaseEnumeration P.Case)
    (hT01 : T01CasewiseStabilization P) :
    T02CountablePointwiseConvergence P := by
  have hEnumerated : P.probability.AlmostSure (fun ω =>
      ∀ n, EventuallyCorrect ω (enumeration.enumerate n)) :=
    P.probability.countable_intersection
      (fun n ω => EventuallyCorrect ω (enumeration.enumerate n))
      (fun n => hT01 (enumeration.enumerate n))
  apply P.probability.monotone (p := fun ω =>
    ∀ n, EventuallyCorrect ω (enumeration.enumerate n))
  · intro ω hAll x
    obtain ⟨n, rfl⟩ := enumeration.covers x
    exact hAll n
  · exact hEnumerated
-- END T02

/-! ## T02F: finite-time exactness for finite domains -/

/-- A finite list containing every case in this obligation's domain. -/
-- BEGIN T02F
structure FiniteCaseEnumeration (Case : Type w) where
  cases : List Case
  covers : ∀ x, x ∈ cases

/-- T02F: the whole finite obligation is permanently correct after one
almost-surely finite common step. -/
def T02FFiniteTimeExactness (P : Process) : Prop :=
  P.probability.AlmostSure (fun ω =>
    ∃ N, ∀ k x, P.correct (P.modelAt ω (N + k)) x)

private theorem finite_list_has_common_tail
    (P : Process) (ω : P.Run) (cases : List P.Case)
    (hStable : ∀ x, x ∈ cases → EventuallyCorrect ω x) :
    ∃ N, ∀ k x, x ∈ cases →
      P.correct (P.modelAt ω (N + k)) x := by
  induction cases with
  | nil =>
      exact ⟨0, by simp⟩
  | cons head tail ih =>
      obtain ⟨NHead, hHead⟩ := hStable head (by simp)
      have hTail : ∀ x, x ∈ tail → EventuallyCorrect ω x := by
        intro x hx
        exact hStable x (by simp [hx])
      obtain ⟨NTail, hTailStable⟩ := ih hTail
      refine ⟨NHead + NTail, ?_⟩
      intro k x hx
      simp only [List.mem_cons] at hx
      rcases hx with hxHead | hxTail
      · subst x
        have h := hHead (NTail + k)
        simpa [Nat.add_assoc] using h
      · have h := hTailStable (NHead + k) x hxTail
        simpa [Nat.add_assoc, Nat.add_comm, Nat.add_left_comm] using h

/-- T02F follows from T01 by intersecting finitely many probability-one
events and taking a common tail bound for the finite case list. -/
theorem finite_domain_eventually_exact
    (P : Process) (enumeration : FiniteCaseEnumeration P.Case)
    (hT01 : T01CasewiseStabilization P) :
    T02FFiniteTimeExactness P := by
  have hListed : P.probability.AlmostSure (fun ω =>
      ∀ x, x ∈ enumeration.cases → EventuallyCorrect ω x) :=
    P.probability.finite_list_intersection enumeration.cases
      (fun x ω => EventuallyCorrect ω x)
      (fun x _ => hT01 x)
  apply P.probability.monotone
    (p := fun ω =>
      ∀ x, x ∈ enumeration.cases → EventuallyCorrect ω x)
  · intro ω hAll
    obtain ⟨N, hCommon⟩ := finite_list_has_common_tail
      P ω enumeration.cases (fun x hx => hAll x hx)
    refine ⟨N, ?_⟩
    intro k x
    exact hCommon k x (enumeration.covers x)
  · exact hListed
-- END T02F

/-! ## T03: strong risk consistency -/

/-- An explicit finite-measure continuity interface. An eventual empty error
set at every case, plus decreasing errors, implies its mass tends to zero.

This is an open instantiation point for the selected measure library. -/
-- BEGIN T03
structure DistributionalMeasure (Case : Type w) where
  Mass : Type
  errorMass : (Case → Prop) → Mass
  TendsToZero : (Nat → Mass) → Prop
  continuity_from_above :
    ∀ errors : Nat → Case → Prop,
      (∀ n x, errors (n + 1) x → errors n x) →
      (∀ x, ∃ N, ∀ k, ¬ errors (N + k) x) →
      TendsToZero (fun n => errorMass (errors n))

def ErrorSet (P : Process) (ω : P.Run) (n : Nat) (x : P.Case) : Prop :=
  ¬ P.correct (P.modelAt ω n) x

/-- T03: disagreement mass tends to zero almost surely. -/
def T03StrongRiskConsistency
    (P : Process) (measure : DistributionalMeasure P.Case) : Prop :=
  P.probability.AlmostSure (fun ω =>
    measure.TendsToZero (fun n =>
      measure.errorMass (fun x => ErrorSet P ω n x)))

/-- T03 follows from T02, A01, and continuity from above for the chosen
finite measure. -/
theorem disagreement_mass_tends_to_zero
    (P : Process) (measure : DistributionalMeasure P.Case)
    (hA01 : A01MonotonicRetention P)
    (hT02 : T02CountablePointwiseConvergence P) :
    T03StrongRiskConsistency P measure := by
  have hBoth := P.probability.and_events hA01 hT02
  apply P.probability.monotone
    (p := fun ω =>
      (∀ n x,
        P.correct (P.modelAt ω n) x →
        P.correct (P.modelAt ω (n + 1)) x) ∧
      (∀ x, EventuallyCorrect ω x))
  · intro ω ⟨hRetain, hAll⟩
    apply measure.continuity_from_above (fun n x => ErrorSet P ω n x)
    · intro n x hIncorrectNext hCorrect
      exact hIncorrectNext (hRetain n x hCorrect)
    · intro x
      obtain ⟨N, hStable⟩ := hAll x
      refine ⟨N, ?_⟩
      intro k hIncorrect
      exact hIncorrect (hStable k)
  · exact hBoth
-- END T03

/-! ## T04-T05: finite validation targets, intentionally open -/

-- BEGIN T04-T05
/-- Probability quantities needed to state, but not prove, finite validation
bounds without adding a probability-library dependency. -/
structure ValidationQuantities (Model : Type u) where
  Probability : Type v
  le : Probability → Probability → Prop
  lt : Probability → Probability → Prop
  oneMinus : Probability → Probability
  pow : Probability → Nat → Probability
  errorMass : Model → Probability
  falseAcceptanceProbability : Model → Nat → Probability
  budgetSum : List Probability → Probability
  campaignFalseAcceptanceProbability : List Probability → Probability

/-- T04 open target: frozen bad-candidate acceptance is bounded by
`(1 - ε)^n`. Fresh iid sampling semantics and a proof are still required. -/
def zero_failure_validation_bound
    {Model : Type u} (quantities : ValidationQuantities Model)
    (candidate : Model) (ε : quantities.Probability) : Prop :=
  quantities.lt ε (quantities.errorMass candidate) →
  ∀ n, quantities.le
    (quantities.falseAcceptanceProbability candidate n)
    (quantities.pow (quantities.oneMinus ε) n)

/-- T05 open target: the campaign's false-acceptance probability is bounded
by the sum of its conditional failure budgets. -/
def campaign_confidence_budget
    {Model : Type u} (quantities : ValidationQuantities Model)
    (budgets : List quantities.Probability) : Prop :=
  quantities.le
    (quantities.campaignFalseAcceptanceProbability budgets)
    (quantities.budgetSum budgets)

/-- T05 open target: end-to-end error is bounded by the sum of conjunct error
masses. The distribution transport and union-bound proof remain obligations. -/
def conjunctive_error_bound
    {Model : Type u} (quantities : ValidationQuantities Model)
    (conjunctErrors : List quantities.Probability)
    (wholeError : quantities.Probability) : Prop :=
  quantities.le wholeError (quantities.budgetSum conjunctErrors)
-- END T04-T05

/-! ## S01-S04: semantic extraction targets, intentionally open -/

-- BEGIN S01-S04
/-- Named extraction obligations from the design note. The concrete machine,
Lean, and Python relations are still to be supplied; `compose` states the
intended local-to-whole dependency without claiming it is already proved. -/
structure ExtractionOpenObligations where
  S01_observation_and_representation_adequacy : Prop
  S02_local_semantic_correspondence : Prop
  S03_whole_execution_correspondence : Prop
  S04_harness_fidelity_and_reproducibility : Prop
  compose :
    S01_observation_and_representation_adequacy →
    S02_local_semantic_correspondence →
    S03_whole_execution_correspondence
-- END S01-S04

-- BEGIN ARGUMENT SPINE
/-- Compact conditional proof spine: A01-A04 imply T01; countability gives
T02, finiteness gives T02F, and T02 plus measure continuity gives T03.
T04/T05 and S01-S04 remain separate open targets. -/
theorem convergence_argument_spine
    (P : Process)
    (countable : CountableCaseEnumeration P.Case)
    (hA01 : A01MonotonicRetention P)
    (hA02 : A02FairDiscovery P)
    (hA03 : A03EventualRepair P)
    (hA04 : A04FaithfulComparison P) :
    T01CasewiseStabilization P ∧
    T02CountablePointwiseConvergence P ∧
    (∀ _finiteCases : FiniteCaseEnumeration P.Case,
      T02FFiniteTimeExactness P) ∧
    (∀ measure : DistributionalMeasure P.Case,
      T03StrongRiskConsistency P measure) := by
  have hT01 := case_eventually_always_correct P hA01 hA02 hA03 hA04
  have hT02 := all_cases_eventually_always_correct P countable hT01
  refine ⟨hT01, hT02, ?_, ?_⟩
  · intro finiteCases
    exact finite_domain_eventually_exact P finiteCases hT01
  · intro measure
    exact disagreement_mass_tends_to_zero P measure hA01 hT02
-- END ARGUMENT SPINE

end Heartpunk.Convergence
