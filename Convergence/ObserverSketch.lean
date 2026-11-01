import Std

/-!
Type sketch for the bounded native-trace checker ecology.
This decomposes S01/S04 and the premise needed for A04 in Spine.lean.
It supplies no concrete native semantics, collector, or calibration proofs.
Cases include platform, initial state, environment choices, code/mapping and
cache history, collector configuration, and replay context. These dimensions
can matter inside a short capture window; they do not require raising its cap.
-/
namespace Heartpunk.Convergence.ObserverSketch

/-- Fix the supported platform/environment cases and the observations whose
preservation is claimed. Projection may normalize representations, but must
retain every behavior needed by the downstream extraction contract. -/
structure ObserverScope (Case Raw Obs : Type) where
  admitted : Case → Prop
  project : Raw → Obs

/-- Which architectural instruction events consume the window budget.
The concrete ISA instance must also specify repeated-instruction boundaries. -/
inductive InstructionCounting where
  | attempted
  | retired

structure CappedCase (Data : Type) where
  data : Data
  instructionCap : Nat
  counting : InstructionCounting

/-- Reaching the chosen cap is distinct from a program outcome. -/
inductive StopReason (Outcome : Type) where
  | outcome : Outcome → StopReason Outcome
  | capped : StopReason Outcome

structure Observation (State Event Outcome : Type) where
  events : List Event
  finalState : State
  stop : StopReason Outcome
  countedInstructions : Nat

/-- Numeric window discipline. Relating the counter to architectural events
under `counting` is a separate concrete-instance obligation. -/
def WithinCap {Data State Event Outcome : Type} (x : CappedCase Data)
    (observation : Observation State Event Outcome) : Prop :=
  observation.countedInstructions ≤ x.instructionCap ∧
    match observation.stop with
    | .capped => observation.countedInstructions = x.instructionCap
    | .outcome _ => True

/-- These are failures to obtain an observation. A native program fault is
instead represented in `StopReason.outcome`, when admitted by the scope. -/
inductive CaptureFailure where
  | unsupportedObservation
  | collectorFailure
  | incompleteRecord
  | decodingFailure
  deriving DecidableEq

abbrev CaptureResult (Obs : Type) := Except CaptureFailure Obs

/-- A rejected capture stays distinct from a semantic mismatch. -/
def compareCapture {Obs : Type} [DecidableEq Obs] (predicted : Obs)
    (capture : CaptureResult Obs) : Except CaptureFailure Bool :=
  match capture with
  | .error reason => .error reason
  | .ok recorded => .ok (decide (predicted = recorded))

/-- Conditional acceptance contract: every returned capture satisfies the
window contract and matches the instrumented execution. It promises no
successful capture; availability belongs to discovery/progress obligations. -/
structure BoundedCaptureLaws {Data State Event Outcome : Type}
    (admitted : CappedCase Data → Prop)
    (instrumented : CappedCase Data → Observation State Event Outcome)
    (capture : CappedCase Data → CaptureResult (Observation State Event Outcome)) : Prop where
  accepted : ∀ x observation, admitted x → capture x = .ok observation →
    WithinCap x observation ∧ observation = instrumented x

/-- Semantic functions, not a claim that the native specification is an
executable oracle. The observation type fixes the contract being compared.
One model version contains the entire evolving extraction/observer pipeline.
`recorded` describes the observation selected by a successful capture; actual
attempts and their rejection behavior are represented by `CaptureResult`. -/
structure Pipeline (Case Obs : Type) where
  instrumentedSpec : Case → Obs
  recorded : Case → Obs
  predicted : Case → Obs

/-- Compare through the same explicit observation map at every boundary. -/
def Pipeline.project {Case Raw Obs : Type} (m : Pipeline Case Raw)
    (view : Raw → Obs) : Pipeline Case Obs where
  instrumentedSpec := fun x => view (m.instrumentedSpec x)
  recorded := fun x => view (m.recorded x)
  predicted := fun x => view (m.predicted x)

variable {Case Obs : Type}

/-- The native target is fixed across revisions of the learning pipeline. -/
def Noninterfering (nativeSpec : Case → Obs) (m : Pipeline Case Obs) (x : Case) : Prop :=
  m.instrumentedSpec x = nativeSpec x

def CaptureFaithful (m : Pipeline Case Obs) (x : Case) : Prop :=
  m.recorded x = m.instrumentedSpec x

def ObservedCorrect (m : Pipeline Case Obs) (x : Case) : Prop :=
  m.predicted x = m.recorded x

def Correct (nativeSpec : Case → Obs) (m : Pipeline Case Obs) (x : Case) : Prop :=
  m.predicted x = nativeSpec x

/-- The observer obligations provide a sufficient, decomposed A04 bridge.
They are not claimed necessary: independent errors could compensate. -/
theorem comparison_faithful (nativeSpec : Case → Obs) (m : Pipeline Case Obs) (x : Case)
    (hCapture : CaptureFaithful m x) (hNative : Noninterfering nativeSpec m x) :
    ObservedCorrect m x ↔ Correct nativeSpec m x := by
  change m.recorded x = m.instrumentedSpec x at hCapture
  change m.instrumentedSpec x = nativeSpec x at hNative
  change (m.predicted x = m.recorded x) ↔ (m.predicted x = nativeSpec x)
  rw [hCapture, hNative]

/-- Calibration is scoped to admitted cases and the chosen observation map. -/
theorem scoped_comparison_faithful {Raw : Type}
    (scope : ObserverScope Case Raw Obs) (native : Case → Raw)
    (m : Pipeline Case Raw)
    (calibration : ∀ x, scope.admitted x →
      CaptureFaithful (m.project scope.project) x ∧
      Noninterfering (fun y => scope.project (native y)) (m.project scope.project) x)
    (x : Case) (hx : scope.admitted x) :
    ObservedCorrect (m.project scope.project) x ↔
      Correct (fun y => scope.project (native y)) (m.project scope.project) x :=
  comparison_faithful _ _ x (calibration x hx).1 (calibration x hx).2

/-- Supply the required semantic relation independently of the checker.
This law says exactly which distinctions the observation projection retains;
an overly weak projection cannot establish a stronger extraction claim. -/
structure ObservationAdequacy {Raw : Type} (scope : ObserverScope Case Raw Obs)
    (required : Case → Raw → Raw → Prop) : Prop where
  characterizes : ∀ x, scope.admitted x → ∀ predicted native,
    scope.project predicted = scope.project native ↔ required x predicted native

/-- The intended iff: calibration plus an adequate observation contract
connects the executable comparison's meaning to the independently fixed goal. -/
theorem scoped_comparison_characterizes {Raw : Type}
    (scope : ObserverScope Case Raw Obs) (native : Case → Raw)
    (m : Pipeline Case Raw) (required : Case → Raw → Raw → Prop)
    (adequacy : ObservationAdequacy scope required)
    (calibration : ∀ x, scope.admitted x →
      CaptureFaithful (m.project scope.project) x ∧
      Noninterfering (fun y => scope.project (native y)) (m.project scope.project) x)
    (x : Case) (hx : scope.admitted x) :
    ObservedCorrect (m.project scope.project) x ↔ required x (m.predicted x) (native x) :=
  (scoped_comparison_faithful scope native m calibration x hx).trans
    (adequacy.characterizes x hx (m.predicted x) (native x))

/-- Once a capture returns, the actual Boolean comparison has the calibrated
semantic meaning. A collector crash or rejected record cannot satisfy the
successful-capture premise. -/
theorem accepted_check_iff [DecidableEq Obs]
    (nativeSpec : Case → Obs) (m : Pipeline Case Obs)
    (capture : Case → CaptureResult Obs) (x : Case)
    (hAccepted : capture x = .ok (m.recorded x))
    (hCapture : CaptureFaithful m x) (hNative : Noninterfering nativeSpec m x) :
    compareCapture (m.predicted x) (capture x) = .ok true ↔ Correct nativeSpec m x := by
  rw [hAccepted]
  simpa [compareCapture, ObservedCorrect] using
    (comparison_faithful nativeSpec m x hCapture hNative)

/-- Calibration may itself improve: perfection at time zero is unnecessary
for this eventual comparison bridge. Each case may have its own tail. -/
theorem eventually_comparison_faithful (nativeSpec : Case → Obs)
    (models : Nat → Pipeline Case Obs)
    (x : Case)
    (hCapture : ∃ N, ∀ n, N ≤ n → CaptureFaithful (models n) x)
    (hNative : ∃ N, ∀ n, N ≤ n → Noninterfering nativeSpec (models n) x) :
    ∃ N, ∀ n, N ≤ n → (ObservedCorrect (models n) x ↔ Correct nativeSpec (models n) x) := by
  obtain ⟨Nc, hc⟩ := hCapture
  obtain ⟨Nn, hn⟩ := hNative
  refine ⟨max Nc Nn, ?_⟩
  intro n h
  exact comparison_faithful nativeSpec (models n) x
    (hc n (Nat.le_trans (Nat.le_max_left Nc Nn) h))
    (hn n (Nat.le_trans (Nat.le_max_right Nc Nn) h))

/- Integration target: Spine.A04 currently requires faithfulness at every
model/case. Using this eventual bridge requires discovery/repair assumptions
that apply after arbitrary restart times (or a faithful suffix). Early false
passes must not permanently discharge a later incorrect case. Calibrating the
observer also needs independent evidence; its own output cannot certify it.
Sound rejection alone does not ensure progress: discovery must still obtain
usable observations or otherwise expose persistent failures. A paper's sampled
profile or endpoint-only memory dump is not silently a complete step trace.

Publication guidance: Bruening, Zhao, Amarasinghe, "Transparent Dynamic
Instrumentation" (VEE 2012), Zotero TLZJ223H. Context reconstruction, shared
resources, and timing/scheduling motivate explicit scope and projection. This
deterministic sketch puts replay choices in Case; unpaired nondeterministic
runs need a relational correspondence, not equality of accidental schedules.
-/

end Heartpunk.Convergence.ObserverSketch
