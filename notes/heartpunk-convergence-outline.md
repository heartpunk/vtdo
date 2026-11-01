# Heartpunk semantic extraction convergence outline

## Argument at a glance

1. **Objects:** [D01](#d01-semantic-cases) cases/domain/observer; [D02](#d02-correctness) correctness relation; [D03](#d03-the-cumulative-process) accepted-model process; [D04](#d04-executable-obligations) faithful executable checks.
2. **Assume:** [A01](#a01-monotonic-retention) retain correctness; [A02](#a02-fair-discovery) fairly discover errors; [A03](#a03-eventual-repair) eventually repair them; [A04](#a04-faithful-comparison) compare faithfully.
3. **Therefore:** [T01](#t01-every-individual-case-stabilizes-correctly) each case stabilizes correctly almost surely.
   - **Countable ceiling:** [T02](#t02-simultaneous-almost-sure-pointwise-convergence) almost-sure pointwise convergence.
   - **Finite ceiling:** [T02F](#t02f-almost-sure-finite-time-convergence-on-finite-domains) almost-sure finite-time exactness; exhaustive checking certifies it.
   - **Distributional consequence:** [T03](#t03-distributional-error-converges-to-zero) strong risk consistency: fixed-distribution error → 0 almost surely.
4. **Finite-testing floor:** [T04](#t04-frozen-model-validation) frozen candidate + fresh iid samples → PAC-style bound; [T05](#t05-repeated-validation-and-conjunctive-assurance) budget repeated validation and compose conjunct bounds.
5. **Extraction obligations:** [S01](#s01-observation-and-representation-adequacy) representations/observations; [S02](#s02-local-semantic-correspondence) local transitions/templates; [S03](#s03-composition) local → whole-execution correspondence; [S04](#s04-harness-fidelity-and-reproducibility) Lean/Hegel/Python checking, shrinking, replay.
6. **[Evidence/SDLC](#6-make-every-claim-an-actionable-record):** claim IDs + assumptions + proved/tested/assumed/open status + pinned evidence → OSLC/PROV graph.
7. **[Work](#7-implementation-task-list):** formalize claims; establish process assumptions; integrate harness; enumerate finite domains; isolate repair candidates; gate acceptance; review; retain evidence. Reuse for kernel bridges/client workloads.

**Executable Lean core:** [A01–A04 → T01 → T02/T02F → T03](#lean-argument-spine). The code is included directly from `Convergence/Spine.lean`; the detailed excerpts below are the same source, not copied snippets.

(lean-argument-spine)=
## Lean argument spine

This is a conditional theorem: A01–A04 imply T01; a countable enumeration adds T02; finite enumeration gives the separate T02F branch; and T02 plus continuity from above gives T03.

```{literalinclude} ../Convergence/Spine.lean
:language: lean
:filename: Convergence/Spine.lean
:start-after: -- BEGIN ARGUMENT SPINE
:end-before: -- END ARGUMENT SPINE
```

The finite-domain branch from T01 is:

```{literalinclude} ../Convergence/Spine.lean
:language: lean
:filename: Convergence/Spine.lean
:start-after: -- BEGIN T02F
:end-before: -- END T02F
```

This file typechecks against explicit probability-one and measure-continuity interfaces. Those interfaces have no concrete probability-measure instance here. T04/T05 and S01–S04 are named open targets, not claimed proofs.

**Per obligation:** choose its domain and ceiling; prove composition. Finite local semantics need not mean finite histories. Conditions are part of the claim.

**Purpose:** turn the architecture into named claims, conditional theorems, and a task list that can become Lean declarations, executable properties, and evidence records.

**Central claim:** the assurance ceiling is determined **per obligation**. For finite semantic domains, fair discovery, eventual repair, and monotonic retention give almost-sure finite-time convergence to exact correctness; complete faithful checking supplies a proof by exhaustion. For countably infinite domains, the corresponding result is almost-sure pointwise convergence. Under a fixed distribution, disagreement tends to zero. These claims fit into one conditional proof architecture without declaring every sampling domain finite.

This is an outline to formalize, not a claim that the implementation or the learning-process obligations are already proved. The conditions constitute the theorem's meaning: target behavior, observations, admissible cases, and the correction process are explicit parts of the statement.

## Floor and ceiling

- **Finite-testing floor:** fresh samples give a PAC-style error bound for a frozen candidate under a specified distribution.
- **Exact finite-domain ceiling:** all cases of an exhaustible obligation become correct after an almost-surely finite number of correction steps. Complete, faithful checking proves that obligation exactly.
- **Countable-domain ceiling:** every case eventually becomes permanently correct almost surely, without necessarily sharing a finite stabilization time.
- **Distributional goal:** strong risk consistency, where established, means almost-sure convergence of risk to the target optimum.
- **Whole executions:** where a composition theorem lifts exact local correspondence to the desired execution relation, arbitrarily long traces need not be enumerated individually.

Probability describes the random discovery and repair process. It does not weaken an exact semantic result into an approximate one. The process theorem and an exhaustive correctness certificate are distinct routes to justified claims about the resulting model.

## 1 Define the objects once

(d01-semantic-cases)=
### D01 Semantic cases

Choose `X` separately for each obligation and fix its context, admissibility predicate, and observer.

Lean detail: [D01–D04 declarations](#lean-d01-d04).

- **Finite and exhaustible:** bounded value semantics or a fixed finite one-step state/input relation. Include absence of spurious transitions when required. Complete enumeration can support proof by exhaustion.
- **Countably infinite:** unbounded finite encodings, traces, or histories. These support T01–T03 under the named assumptions, but not T02F solely by countability.
- **Distributional or other domains:** state the sampling measure and the actual property. Apply finite validation or a separately established convergence theorem with its appropriate domain assumptions.

Concurrency, PRNGs, and clocks can have finite local transition models while their history, scheduling, or statistical properties are different obligations. Exhausting local values does not automatically settle those properties. A composition theorem may establish the required execution claim without enumerating all histories; the obligation's domain and observer decide what must be proved.

(d02-correctness)=
### D02 Correctness

Let `M` be the type of candidate implementations or extracted models, and let

`Correct : M → X → Prop`

express agreement with the target semantics for that case and observer. This may be relational rather than equality of internal representations. For nondeterminism, specify whether the obligation is trace inclusion, equality of possible observations, or another relation.

Write `C(m) = {x | Correct m x}` and `E(m) = X \ C(m)`.

Lean detail: [D01–D04 declarations](#lean-d01-d04).

(d03-the-cumulative-process)=
### D03 The cumulative process

On a probability space of runs `ω`, let `mₙ(ω)` be the accepted model after step `n`. A step may discover a failure, try a repair, retain the current model, or accept a candidate. Discovery, repair attempts, and acceptance can all be adaptive.

All events and random quantities used below must be measurable. A run includes the human and agent workflow, its scheduling, and recorded evidence; it is not merely a single program's execution.

Lean detail: [D01–D04 declarations](#lean-d01-d04).

(d04-executable-obligations)=
### D04 Executable obligations

For each executable obligation, define a checker and its intended proposition:

```text
check     : Model → Case → Result Bool HarnessError
correct   : Model → Case → Prop
check_ok  : successful check = true ↔ correct
```

This pseudo-signature describes the intended checker contract; the adjacent Lean source defines the executable checker interface. Harness errors are distinct from semantic counterexamples. Where the full relation is not decidable, expose the executable sub-obligation and its adequacy relation instead of pretending to decide the whole relation.

(lean-d01-d04)=
#### Lean declarations D01–D04

```{literalinclude} ../Convergence/Spine.lean
:language: lean
:filename: Convergence/Spine.lean
:start-after: -- BEGIN D01-D04
:end-before: -- END D01-D04
```

## 2 State the learning assumptions precisely

(a01-monotonic-retention)=
### A01 Monotonic retention

Almost surely, for every step:

`C(mₙ) ⊆ C(mₙ₊₁)`.

Once a case is correct, accepted changes keep it correct. This is the assumed monotonicity of semantic improvement, not merely improvement in an aggregate score. Proof preservation, regression retention, and acceptance rules are candidate mechanisms for establishing it; passing a finite regression corpus alone does not establish the universal inclusion.

Lean detail: [A01–A04 declarations](#lean-a01-a04).

(a02-fair-discovery)=
### A02 Fair discovery

For every fixed case `x`, a run cannot leave `x` incorrect forever without eventually discovering its failure, except on a probability-zero event.

One sufficient construction reserves a fixed positive fraction `α` of trials for independent draws from a fixed full-support distribution `q` on `X`. Then an as-yet uncorrected `x` has conditional discovery chance at least `α q(x) > 0` per exploration opportunity, assuming faithful execution and checking.

This states what “sampleable and fairly sampled” means operationally. A good random-number source supports a sampler; its scheduling and distribution establish fairness. Nonzero probabilities that shrink too quickly are not by themselves the fairness condition.

Lean detail: [A01–A04 declarations](#lean-a01-a04).

(a03-eventual-repair)=
### A03 Eventual repair

For each discovered, still-incorrect case, an accepted correction occurs after finitely many further steps almost surely. A case corrected incidentally by another repair already satisfies this obligation.

Together, A01 and A03 give the intended progressive meaning of **monotonic model improvement**: failures eventually disappear and stay gone. A03 names the progress component explicitly rather than hiding it inside “monotonic.” It can be justified conditionally by repair expressivity, fair scheduling of pending failures, and a repair-success argument.

Lean detail: [A01–A04 declarations](#lean-a01-a04).

(a04-faithful-comparison)=
### A04 Faithful comparison

Discovery and correction refer to the same `Correct` relation. The observation bridge, checker, and evidence interpretation faithfully implement the chosen obligations. Changes to the target or observer define a new theorem instance with explicit transport obligations.

(lean-a01-a04)=
#### Lean assumptions A01–A04

```{literalinclude} ../Convergence/Spine.lean
:language: lean
:filename: Convergence/Spine.lean
:start-after: -- BEGIN A01-A04
:end-before: -- END A01-A04
```

## 3 Prove the convergence claims

(t01-every-individual-case-stabilizes-correctly)=
### T01 Every individual case stabilizes correctly

**Assumptions:** A01–A04.

**Claim:** for each `x ∈ X`, with probability one there exists a finite `Nₓ` such that every `n ≥ Nₓ` satisfies `Correct mₙ x`.

**Proof sketch:** if `x` is already correct, retention suffices. Otherwise, either another repair corrects it or fair discovery exposes it. Eventual repair corrects the exposed case. Retention makes that correction permanent. Each assumed failure event has probability zero.

**Lean target:** `case_eventually_always_correct`.

(lean-t01)=
#### Lean declaration and proof T01

```{literalinclude} ../Convergence/Spine.lean
:language: lean
:filename: Convergence/Spine.lean
:start-after: -- BEGIN T01
:end-before: -- END T01
```

(t02-simultaneous-almost-sure-pointwise-convergence)=
### T02 Simultaneous almost sure pointwise convergence

**Assumptions:** T01 and countability of `X`.

**Claim:** with probability one, *every* case eventually becomes permanently correct:

`Pr[∀ x, ∃ Nₓ, ∀ n ≥ Nₓ, Correct mₙ x] = 1`.

**Proof sketch:** each case has a probability-one stabilization event. A countable intersection of those events still has probability one.

**Lean target:** `all_cases_eventually_always_correct`.

```{literalinclude} ../Convergence/Spine.lean
:language: lean
:filename: Convergence/Spine.lean
:start-after: -- BEGIN T02
:end-before: -- END T02
```

For a countably infinite domain, each case has its own finite stabilization time; T02 alone does not assert a shared finite time. A finite obligation domain strengthens this immediately.

(t02f-almost-sure-finite-time-convergence-on-finite-domains)=
### T02F Almost sure finite time convergence on finite domains

**Assumptions:** T01 and finiteness of `X`.

**Claim:** with probability one, there is a finite step after which the chosen obligation holds exactly over its entire domain:

`Pr[∃ N, ∀ n ≥ N, ∀ x ∈ X, Correct mₙ x] = 1`.

**Proof sketch:** on the probability-one event where every case stabilizes, take `N = max {Nₓ | x ∈ X}`. This maximum is finite because `X` is finite. For empty `X`, take `N = 0`. Every case is correct at every later step. For a complete semantic obligation, this is exact extensional stabilization; different representations of the same correct semantics may still be accepted.

**Lean target:** `finite_domain_eventually_exact`.

Lean detail: [T02F proof](#lean-argument-spine).

**Proof by exhaustion:** enumerate all of `X`, verify enumeration completeness, and use the faithful checker to establish `∀ x ∈ X, Correct m x` for a frozen model. Together with S03, this yields exact correspondence for the selected execution semantics. The process theorem establishes eventual exactness; a complete check or certificate establishes a recognizable stopping condition for a particular model.

(t03-distributional-error-converges-to-zero)=
### T03 Distributional error converges to zero

Fix any probability distribution `μ` on `X`, and define

`errμ(m) = μ(E(m))`.

**Claim:** on the probability-one event from T02, `errμ(mₙ) → 0`.

**Proof sketch:** A01 makes the error sets decrease. T02 makes their intersection empty. Continuity of a finite measure from above therefore gives `μ(E(mₙ)) → μ(∅) = 0`. Equivalently, bounded convergence applies to the error indicators.

**Lean target:** `disagreement_mass_tends_to_zero`.

```{literalinclude} ../Convergence/Spine.lean
:language: lean
:filename: Convergence/Spine.lean
:start-after: -- BEGIN T03
:end-before: -- END T03
```

**Formal terminology:** this is **strong risk consistency** for disagreement loss with target risk zero. “Strong” means almost-sure risk convergence; it does not mean eventual syntactic freezing of a hypothesis. See [Poggio, Voinea, and Rosasco, section 1.3](https://arxiv.org/pdf/1105.4701) for the distinction between weak and strong consistency. Here the named assumptions establish the zero-risk target; other distributional obligations require their own target and argument.

T03 is the distributional consequence of the process theorem. For a finite obligation domain, T02F is stronger: error becomes exactly zero after a finite stabilization time, almost surely. In the countably infinite generalization, T03 gives convergence of error to zero without a finite exactness conclusion.

## 4 Keep finite validation as a separate theorem

(t04-frozen-model-validation)=
### T04 Frozen model validation

Freeze a candidate `m`. Draw `n` fresh independent cases from a specified `μ`, independent of the information used to choose `m`, and accept only if all faithful checks pass.

For any candidate with `errμ(m) > ε`, the probability of acceptance is at most

`(1 − ε)ⁿ`.

Thus choose

`n ≥ ceil(log(δ) / log(1 − ε))`

for `0 < ε, δ < 1`. The simpler sufficient bound is `n ≥ log(1/δ)/ε`.

**Claim:** this procedure accepts a candidate whose error exceeds `ε` with probability at most `δ`. This is a PAC-style validation guarantee, not a posterior probability assigned to the candidate after observing a pass.

**Lean target:** `zero_failure_validation_bound`.

Lean targets: [T04–T05](#lean-t04-t05).

(t05-repeated-validation-and-conjunctive-assurance)=
### T05 Repeated validation and conjunctive assurance

For adaptively selected candidate `k`, use fresh validation samples and a conditional failure budget `δₖ`. If `Σ δₖ ≤ δ`, a union bound limits the probability of any erroneous acceptance in the sequence by `δ`.

For correctness conjuncts, establish how their failures cover end-to-end failure. If an end-to-end failure entails at least one conjunct failure, and each conjunct's error mass is at most `εᵢ` under the appropriate induced distribution, then total error is at most `Σ εᵢ`. Record the distribution mapping rather than combining unrelated percentages.

**Lean targets:** `campaign_confidence_budget`, `conjunctive_error_bound`.

(lean-t04-t05)=
#### Lean target statements T04–T05

```{literalinclude} ../Convergence/Spine.lean
:language: lean
:filename: Convergence/Spine.lean
:start-after: -- BEGIN T04-T05
:end-before: -- END T04-T05
```

## 5 Connect the theorem to semantic extraction

The [tentative native PBT obligation map](native-pbt-obligation-map.md) connects the intended test families to WRUH's existing bisimulation proof, AYXG's composition laws, and the observer sketch. It records x86-64 Linux userspace as the first qualification target and identifies the suffix-progress theorem needed when the observer improves during learning.

(s01-observation-and-representation-adequacy)=
### S01 Observation and representation adequacy

Define how concrete machine states, Python values, Lean values, and extracted STS configurations correspond. State the observable behavior being preserved, including abnormal outcomes. Prove codec and representation lemmas where possible; test the remaining executable obligations against concrete execution.

(s02-local-semantic-correspondence)=
### S02 Local semantic correspondence

Name obligations for loading, decoding, instruction-template extraction, operand instantiation, and transition execution. A case includes the relevant context and admissibility conditions. Cached instruction forms are instantiated at binary offsets indexed by the instruction pointer; independently missing forms can be processed in parallel. CFG reconstruction is not a prerequisite imposed by this architecture.

(s03-composition)=
### S03 Composition

State a theorem connecting local correspondence to the selected whole-execution relation. If granularity or representation changes, name the simulation or bisimulation relation and any matching-step convention explicitly. The composition theorem determines which local obligations must be discharged.

(s04-harness-fidelity-and-reproducibility)=
### S04 Harness fidelity and reproducibility

Lean owns generators, executable predicates, and checking. Hegel invokes Python through lean.py, then validates and decodes the observations. Each generated case contains the state and nondeterministic choices needed for deterministic replay; shrink attempts reconstruct that state. Pin implementation revisions, native dependencies, and checker versions.

[Hegel's runner](https://github.com/ghuntley/hegel-lean/blob/main/Hegel/Runner.lean) exposes an IO-valued callback; [lean.py](https://github.com/BasisResearch/lean.py) supplies Lean/Python calls and conversions. Their APIs support this design; a combined build and replay test remain integration tasks.

Lean targets: [S01–S04](#lean-s01-s04).

#### Bounded observer calibration

[ObserverSketch.lean](../Convergence/ObserverSketch.lean) separates preservation of native execution from faithful capture of instrumented execution. `CappedCase` records the instruction cap and whether attempted or retired instructions consume it; `WithinCap` checks the numeric boundary. The concrete ISA instance must connect that counter to its architectural events, including repeated instructions. Cap exhaustion, native outcomes (including admitted faults), and collector rejection are distinct. A cap bounds the execution window; finiteness of the complete case domain still requires a separate enumeration.

`CaptureResult` and `compareCapture` preserve rejection as an error rather than a semantic mismatch. `BoundedCaptureLaws` specifies window validity and capture fidelity for successfully returned observations, without requiring that every attempt succeed. `accepted_check_iff` connects a successful Boolean comparison to the calibrated semantic claim. Sound rejection alone does not establish learning progress: the discovery process must still obtain usable observations or otherwise expose persistent failures.

`ObserverScope` fixes admitted platform/environment cases and the observation projection. `ObservationAdequacy` separately requires that projected equality characterize an independently supplied semantic relation; choosing a weak projection cannot silently weaken the extraction goal. `scoped_comparison_characterizes` derives the intended comparison iff that relation, conditional on adequacy and calibration. The concrete instances of these laws remain open.

```{literalinclude} ../Convergence/ObserverSketch.lean
:language: lean
:filename: Convergence/ObserverSketch.lean
:start-at: structure ObservationAdequacy
:end-before: /-- Once a capture returns
```

The evolving process includes the collector and its harness. The sketch derives eventual per-case faithful comparison from eventual permanent noninterference and capture fidelity. Connecting that result to T01 requires discovery and repair after arbitrary restart times or on a faithful suffix: an early false pass must not permanently retire an incorrect case. This is an integration target; the current A04 and convergence theorem remain unchanged. The sketch and spine typecheck with Lean 4.34.0; this verifies the conditional declarations, not the native or collector instances.

Bruening, Zhao, and Amarasinghe's [*Transparent Dynamic Instrumentation* (VEE 2012)](https://www.burningcutlery.com/derek/docs/transparency-VEE12.pdf), available in Zotero as `TLZJ223H`, motivates this scope explicitly: application context reconstruction, shared library/resource state, and scheduling effects can affect transparency even in short executions. The deterministic sketch places replay choices in the case; correspondence of unpaired nondeterministic executions requires an explicit relation rather than matching incidental schedules. These are dimensions for the agreed bounded observer PBTs; the paper is not a proof of today's collector.

The testing design retains uninstrumented single-instruction cases, native pairs against sequential/composed summaries, and size-biased bounded programs with transition/prefix comparisons. Observer PBTs calibrate their capture machinery; semantic-adequacy findings can require new representations, capabilities, or finer predicates. Existing DynamoRIO [state comparison](https://dynamorio.org/page_drstatecmp.html) and [trace invariant checks](https://dynamorio.org/sec_drcachesim_tools.html) can contribute scoped executable checks.

The breadth-first review of the newly added DynamoRIO papers suggests the following case dimensions. They refine the same observer contracts and can have short witnesses; platform assurance choices determine when each enters the admitted domain.

| Case dimension | Concrete observer obligation | Literature motivation |
| --- | --- | --- |
| OS boundary effects | Observe or correctly model kernel-caused memory changes and syscall outcomes; user-space instruction events alone need not contain them. | [Dr. Memory, §III](https://doi.org/10.1109/CGO.2011.5764689). |
| Exceptional control transfer | Reconstruct application state and continuation at faults, callbacks, and admitted interrupts. | *Comprehensive Kernel Instrumentation via Dynamic Binary Translation* (Zotero `IJSLBD9I`); [Windows dynamic-optimization framework](https://www.burningcutlery.com/derek/docs/win32-FDDO.pdf). |
| Code and mapping lifecycle | Preserve code identity through admitted replacement, unloading, remapping, address reuse, and warm-cache histories. | [Code-cache consistency](https://doi.org/10.1109/CGO.2005.19); [JIT translation](https://doi.org/10.1109/CGO.2015.7054188). |
| Capture and reconstruction lifecycle | Match the selected complete-window contract through buffering, decoding, return/fault/cap boundaries, and any reconstruction. Sampled modes require their own explicitly narrower contract. | [DEP](https://doi.org/10.1145/1152154.1152180), PiPA (Zotero `H8MG2HFU`), [Instant Profiling](https://doi.org/10.1109/CGO.2013.6494982). |
| Address-space layout | Preserve observations across relevant mapping boundaries and conflicts with observer-owned memory. | [Umbra](https://doi.org/10.1145/1772954.1772960); *Efficient Memory Shadowing for 64-bit Architectures* (Zotero `2NFIRWQG`). |

*Helium*, §5 (Zotero `QCBV5R8L`), illustrates semantic-adequacy limits caused by branch-coverage, computation-shape, and affine-index assumptions. Such findings can require richer representations or new PBT families. Historical papers motivate these obligations; they do not establish defects in the current collector or discharge its contracts.

(lean-s01-s04)=
#### Lean open-obligation record S01–S04

```{literalinclude} ../Convergence/Spine.lean
:language: lean
:filename: Convergence/Spine.lean
:start-after: -- BEGIN S01-S04
:end-before: -- END S01-S04
```

(6-make-every-claim-an-actionable-record)=
## 6 Make every claim an actionable record

Give each claim a stable ID and record:

- Its statement, domain class (finite/exhaustible, countable, or other), observer, and assumptions.
- Dependencies and the theorem or executable checker that represents it.
- Evidence status: **proved**, **tested**, **assumed**, or **open**.
- Tested revisions, distribution, seeds or replay payloads, and failure corpus.
- The next action and what would count as discharging the obligation.

A passing non-exhaustive PBT campaign adds finite evidence; it does not relabel a universal obligation as proved. A Lean theorem discharges exactly its statement relative to its assumptions. This permits progressive replacement of assumptions and empirical support without changing the architecture's meaning.

Use [OSLC Automation](https://archive.open-services.net/wiki/automation/OSLC-Automation-Primer/index.html) for plans, requests, and results, and [PROV-O](https://www.w3.org/TR/prov-o/) for derivation and attribution. Add explicit vocabulary for claims, counterexamples, candidate populations, and acceptance decisions. The Turtle graph describes the workflow; adapters implement it for the chosen forge and CI system.

(7-implementation-task-list)=
## 7 Implementation task list

- [ ] Define `Case`, `Correct`, admissibility, and the observation relation.
- [ ] Separate semantic obligations S01–S04 and prove their composition implication.
- [x] Encode A01–A04 as named process assumptions, including the progress component.
- [x] Prove T01, T02, T02F, and T03 conditionally, independently of any specific repair algorithm.
- [ ] For each finite obligation, define its complete enumeration and completeness proof.
- [ ] Specify the exhaustive checker or certificate that establishes exactness for a frozen model; connect it to S03.
- [ ] Formalize T04 and the optional repeated-validation/conjunct budgets in T05.
- [ ] Build one Lean/Hegel/Python integration test covering failure, shrinking, and replay.
- [ ] Implement and audit the fair exploration component and pending-repair scheduling.
- [ ] Define isolated, pinned candidate workspaces and evidence-return interfaces.
- [ ] Connect counterexample discovery, cheap parallel repair, candidate recombination, and patch minimization to acceptance gates.
- [ ] Add style and performance objectives after the semantic gates; retain human review and any chosen stronger-model review.
- [ ] Store claims, tests, proofs, candidates, and decisions in the OSLC/PROV graph.
- [ ] Instantiate the same obligations for kernel snapshot bridges and client workload traces when those projects are taken up.

The result is a conditional proof architecture with an obligation-specific ceiling: exact finite-domain convergence and proof by exhaustion, countable-domain pointwise convergence, and distributional assurance where established. The named obligations form the task list for assembling an exact conditional argument for the overall system.
