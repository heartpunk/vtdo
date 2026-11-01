# Native PBT families and extraction obligations

This is a tentative design map for the evolving PBT suite, not a claim that its present implementation covers every listed case. The intended decomposition is adequate: native semantics, composition, representations and transport, and observer calibration supply the remaining connections to the existing extraction proof. Findings may require new capabilities or representations as well as implementation repairs.

The first qualification target is **x86-64 Linux userspace**. Each assurance tier fixes its admitted ISA features, OS interactions, environments, and observation contract. Choose the next target by the cost of qualifying the whole pipeline. Linux arm64 and x86 kernel space are candidates; macOS is deferred. A kernel target includes extending angr's modeled semantics and its native/observer harnesses. Reusing x86 instruction work does not supply privileged-state, interrupt, or kernel-environment semantics automatically. No current kernel tracing backend is selected here.

## Reviewed snapshots and existing proof

The mapping uses [WRUH PR #64 at `117e6f8b`](https://github.com/heartpunk/wruh/tree/117e6f8b87502673708b47a1b34b15d7422111a9). Its Lean AYXG dependency is `ada7c821a3d7610d9d3cd2d17cd2f1ab48537579`; its Nix/Python AYXG dependency is `324752afe80b05d7fd8854834725cf5ee360f173`. These are evidence pins, not a claim that the two dependency trees coincide. VTDO's starting convergence spine is `8cf1ce103d15d934f04141e9febdbab09ed169c7`; its current [observer sketch](../Convergence/ObserverSketch.lean) adds conditional calibration bridges.

| Existing declaration | What is already established | Concrete connection still needed |
| --- | --- | --- |
| WRUH [`SymexLaws.soundComplete`](https://github.com/heartpunk/wruh/blob/117e6f8b87502673708b47a1b34b15d7422111a9/Wruh/FreshExtraction.lean#L22) | Defines exact labelled successor correspondence for every symbolic input, source, label, and complete target configuration. | An instance for the accepted angr-derived artifact and an independently specified native reference. |
| WRUH [`extract_bisimulation`](https://github.com/heartpunk/wruh/blob/117e6f8b87502673708b47a1b34b15d7422111a9/Wruh/FreshExtraction.lean#L189) | `SymexLaws` implies equality-state labelled bisimulation. | Supply the semantic instance and representation bridge; do not duplicate this proof with driver PBTs. |
| WRUH [`extract_bisimulation_and_outcomes`](https://github.com/heartpunk/wruh/blob/117e6f8b87502673708b47a1b34b15d7422111a9/Wruh/FreshExtraction.lean#L207) | Adds PC, target, fault/recovery trigger, and error-state agreement from `OutcomeLaws`. | Align native events and retained outcome labels, and establish `OutcomeLaws.referenceAgrees`. |
| WRUH [`FreshTransform.transform_denotes_iff`](https://github.com/heartpunk/wruh/blob/117e6f8b87502673708b47a1b34b15d7422111a9/Wruh/FreshTransform.lean#L123) | Under `Fresh`, the Lean transformation preserves the supplied observation's complete local relation; metadata is preserved too. | Faithfulness of the supplied observation and its transport from the real worker. |
| AYXG [`QFAbvStep.compose_denotes_iff`](https://github.com/heartpunk/ayxg/blob/ada7c821a3d7610d9d3cd2d17cd2f1ab48537579/Ayxg/QfAbv/Step.lean#L55) | Arbitrary summary composition denotes relational sequential composition, including an already-composed prefix. | Correspondence of the Python operations actually used to these Lean operations. |
| AYXG [`symbolicStep_denotes_iff`](https://github.com/heartpunk/ayxg/blob/ada7c821a3d7610d9d3cd2d17cd2f1ab48537579/Ayxg/LTS/QfAbv/SymbolicStep.lean#L60) and WRUH [`AyxgSymex.laws`](https://github.com/heartpunk/wruh/blob/117e6f8b87502673708b47a1b34b15d7422111a9/Wruh/AyxgSymex.lean#L18) | Lift a symbolic transition system through a supplied symbolic input, with the exact denotation law. | Connect that transition system to native semantics; the theorem by itself is not an angr/native instance. |

## Case and acceptance contract

A semantic case fixes the platform tier, code and relevant mapping history, concrete initial machine/environment state, and replay choices. Trace cases additionally specify the execution cap, counting convention, and collector configuration. State and outcome observations include the distinctions needed by the selected extraction claim. OS effects enter where userspace execution interacts with the admitted environment; a userspace tier does not claim to extract the kernel itself.

For a successfully returned extraction, the claim is exact agreement with the independently fixed native transition relation on that scope. A detected extractor crash or explicit refusal can reject the extraction. An accepted artifact that silently omits an admitted transition violates the claim. A failed capture is unavailable evidence; a native fault is an observable outcome when admitted. Availability and fair retries belong to learning progress.

The scope must appear in the semantic statement, not only in a generator. `SymexLaws` quantifies over all environments of its context. Instantiating it for a restricted tier therefore requires a reference/state construction or a scoped theorem that enforces that restriction. For execution claims, make the domain closed under the admitted steps or name the boundary at which the claim stops.

## Executable families

Each row is a family of finite, replayable cases. Its universal closure ranges over its specified domain. Existing narrow generators are starting points for that domain, not its definition.

| ID | Intended executable predicate and case domain | Proof connection | Existing anchor and next extension |
| --- | --- | --- | --- |
| N1 — native instruction | Uninstrumented native pre/post state and local control outcome agree with the accepted one-instruction semantics, across admitted encodings, operand values, architectural state, memory, and environment context. Check all enabled represented alternatives for that concrete case as well as the witnessed native alternative. | S02: canonical native successor correspondence; native control/outcome interpretation. | WRUH's independent-input [`native_differential.py:32`](https://github.com/heartpunk/wruh/blob/117e6f8b87502673708b47a1b34b15d7422111a9/extractor/native_differential.py#L32) supplies an existing native/model pattern. Extend from its three bounded function fixtures and return/memory observations to instruction cases and the required state/control observations. |
| N2 — native pair | For two instructions and the same initial case, native execution equals sequential evaluation of their summaries and evaluation of the composed summary. Include carried flags, aliasing, partial writes, guards, faults, and control transfers admitted by the tier. | S02/S03: native semantic interaction and implementation of the composition law. | WRUH [`revizor_composition_properties.compare`](https://github.com/heartpunk/wruh/blob/117e6f8b87502673708b47a1b34b15d7422111a9/extractor/revizor_composition_properties.py#L140) already compares native/composed observations and identity wrappers. Add the focused instruction-pair lane and complete chosen observations. |
| N3 — native paths | Size-biased programs with bounded executions: compare each native transition and the corresponding composed prefix, including outcomes and stopping reason. Cases include initial state and replay/environment choices. | S02/S03: semantic adequacy through actual histories; checks implementation boundaries traversed by the path. | WRUH [`revizor_differential.compare`](https://github.com/heartpunk/wruh/blob/117e6f8b87502673708b47a1b34b15d7422111a9/extractor/revizor_differential.py#L62) currently compares terminal `rax` and a memory region. Extend with the agreed value-bearing DynamoRIO transition/prefix observations. |
| C1 — composition and evaluation | On terms and valuations used by the extraction, Python evaluation/substitution/composition agrees with Lean, and composed evaluation agrees with sequential evaluation. Include prefix summaries as operands. | Implements AYXG's proved algebra at the Python boundary; avoids reproving that algebra empirically. | AYXG [`differential_transition.check`](https://github.com/heartpunk/ayxg/blob/324752afe80b05d7fd8854834725cf5ee360f173/tests/differential_transition.py#L196) already has this law-shaped comparison against the Lean bridge. Broaden its term, memory, and prefix domains to WRUH's accepted artifacts. |
| C2 — composed artifacts | When a Python composed-path artifact is part of the product claim, its paths, guards, updates, targets, and call/return routing agree with the local transition system and admitted native paths. | Correspondence for that additional artifact, beyond the Lean extraction theorem. | WRUH [`fresh_composition._apply`](https://github.com/heartpunk/wruh/blob/117e6f8b87502673708b47a1b34b15d7422111a9/extractor/fresh_composition.py#L59) and [`compose_fresh_paths`](https://github.com/heartpunk/wruh/blob/117e6f8b87502673708b47a1b34b15d7422111a9/extractor/fresh_composition.py#L92), exercised by the composition campaign. N2/N3 supply native cases; C1 supplies algebra correspondence. |
| R1 — representation and transport | Loading, state initialization, expression conversion, serialization, decoding, and replay preserve the intended code, state, term denotation, and labels. Malformed or unsupported representations reject explicitly. | S01/S04: native/AYXG state correspondence and the artifact actually checked/returned. | AYXG expression/codec/binding differential families and WRUH's typed worker/driver are starting points. Add boundary cases where the representation cannot yet express required native behavior. Round trips should connect to denotation, not only byte stability. |
| O1 — observer noninterference | For the same replayable case, independently witnessed native execution and instrumented execution have the same required behavior. | `ObserverSketch.Noninterfering`; S04 and the calibrated A04 bridge. | Uninstrumented fixtures and native prefix/checkpoint witnesses calibrate bounded DynamoRIO runs. Extend across admitted code/mapping history, OS effects, exceptional control, and observer resource interactions. |
| O2 — capture fidelity | A successfully returned record describes the instrumented execution completely at the chosen granularity, with correct state, ordering, outcome, and cap boundary. Exercise omission, reconstruction, buffering, decoding, and rejection paths. | `CaptureFaithful`, `BoundedCaptureLaws`; S01/S04. | The value-bearing collector and its native fixtures are candidate assets. DynamoRIO state-comparison and trace-invariant checks can add scoped checks. Their concrete contract still needs to match this observer. |

N1 and N2 provide independent semantic anchors; N3 exercises the accumulated histories used by the real workflow. O1/O2 test the observer used in N3. The program distribution should heavily favor tiny cases while reaching the chosen execution cap. Static program size, executed instruction count, and prior history are separate dimensions; a short capture window can still depend on mapping or cache history. No numerical cap or next-platform order is fixed by this map.

Independent native case generation complements solver-guided cases. The current WRUH composition campaign chooses inputs from its own composed guards through [`solve_samples`](https://github.com/heartpunk/wruh/blob/117e6f8b87502673708b47a1b34b15d7422111a9/extractor/revizor_partitions.py#L16). That lane is useful for exercising represented paths; the independent lane also ranges over native cases omitted by those guards.

For memory, the required equality can be tested through address-indexed observations whose universal closure is extensional equality, together with the unchanged-memory contract. Each projected check must refer to the same successor/valuation so that register, memory, and control correlations survive. This is an intended extension of AYXG's current small-array bridge, not a reason to change the decomposition.

## Proposed bridges to the theorem

The following names are planning IDs, not declarations already implemented in Lean.

1. **B01 — native representation.** Relate native states/events to `Env Γ` and independently interpreted labels, with an observation-adequacy law for the tier. Include the admitted OS/environment behavior and the actual interpretation of any used floating-point terms. This supplies the target of S01 and keeps the native reference independent of angr's output.
2. **B02 — canonical semantic adequacy.** Universal N1/N3 semantic predicates, under B01 and calibrated observation, characterize equality of canonical labelled successor relations. Path cases range over the admitted starts and choices; transition comparisons expose both omitted and spurious alternatives. N2 adds focused interaction cases. The required native and model alternatives are compared with complete correlated observations, even when executable queries use projections.
3. **B03 — canonical-to-symbolic lift.** Define a symbolic-input adapter by composing each canonical successor with the input summary. AYXG's `compose_denotes_iff`/`symbolicStep_denotes_iff` lifts B02 to `SymexLaws` for that adapter. This uses the existing proof for arbitrary input summaries; it does not require angr to execute arbitrary symbolic prefixes. Relate the adapter's identity-input extraction to the actual returned artifact by denotation and labels.
4. **B04 — actual artifact and outcomes.** Establish R1 across the worker/typed expressions/Lean driver/output codec, and connect the canonical family to [`AngrDriver.freshSuccessors`](https://github.com/heartpunk/wruh/blob/117e6f8b87502673708b47a1b34b15d7422111a9/Wruh/AngrDriver.lean#L100). Reuse `FreshTransform.transform_denotes_iff` for the Lean transformation. Native label/control interpretation supplies `OutcomeLaws`, after which `extract_bisimulation_and_outcomes` supplies S03. C1/C2 additionally connect Python composed artifacts when claimed.
5. **B05 — faithful executable comparison.** R1, O1, O2, and `ObservationAdequacy` instantiate `scoped_comparison_characterizes`; successful captures use `accepted_check_iff`. This connects the operational predicates to the fixed semantic goal, supplying the appropriate scoped A04 contract or its eventual replacement.

The semantic characterization sought is:

```text
fixed admitted domain + adequate representation + calibrated observation/transport
    ⇒ ((every semantic case predicate succeeds)
        ↔ (the accepted extraction has the required native semantics)).

canonical native correspondence
    → proved symbolic-input lift → SymexLaws
    → existing extraction bisimulation (+ OutcomeLaws for interpreted outcomes).
```

This is an iff for the semantic core under the named contracts. The full ecology also establishes those contracts and contains redundant diagnostics. Testing an unrestricted algebra beyond the terms the product uses can deliberately be stronger than the native extraction claim; it need not become an unnecessary premise of that claim. Likewise, observer calibration is a useful decomposed sufficient bridge, not an assertion that every internal observer property is logically necessary for final extraction correctness.

For replayable deterministic cases, native execution supplies the selected transition/path. For admitted nondeterminism, case coverage and the representation must expose the relevant choices, or the predicate must compare the selected relational semantics. Universal single-path checking then ranges over those choices rather than equating unrelated schedules. This is part of the case definition, not a demand to enumerate an infinite successor set inside one test.

## Connecting an improving observer to convergence

The learning object includes the extractor, composer, loader/codec, collector, and harness. The native target for an assurance tier stays fixed while those implementations improve. Expanding to a new tier adds an explicit domain/claim.

The present A04 requires faithful comparison from the beginning. `eventually_comparison_faithful` already supplies a per-case faithful suffix when capture fidelity and noninterference eventually hold permanently. Integrating it into T01 requires progress assumptions that also work on a suffix.

For example, a faulty observer could report a false pass at revision 0, then become faithful at revision 10 while the extractor remains wrong. Current A02 only forces discovery if the case has **never** appeared correct; current A03 similarly looks back through the whole history. That early false pass disables those premises. Merely replacing A04 with eventual faithfulness would therefore leave a hole.

The next convergence variant should allow discovery and repair after any restart time: a persistent error after revision 10 can be rediscovered and repaired, irrespective of the old pass. On the almost-sure event where the observer has stabilized, choose its faithful suffix; suffix discovery and repair produce a true correction, and true monotonic retention preserves it. The process need not know that stabilization time. Per-case almost-sure calibration is enough to pursue the existing casewise/countable/finite branches, with their original quantifier distinctions.

Capture rejection remains separate from semantic failure or success. Progress must obtain usable observations, or another faithful route to discovering the error. This is where collector availability joins fair discovery, rather than being smuggled into extraction soundness.

## Next VTDO steps

1. Formalize the suffix-compatible discovery/repair variant and prove the analogue of T01 using eventual per-case faithful comparison. Reuse the existing T02/T02F/T03 consequences once the T01 conclusion is available.
2. Instantiate one x86-64 Linux userspace `Case` and observation contract, starting with the native instruction/pair lane. Make the native reference, admissibility, rejection, and state/label representation explicit; use the resulting types to expose missing features.
3. Connect that case to the canonical native relation and B03/B04, then reuse WRUH's extraction theorem. Add C1/C2 instances where Python evaluation or composed artifacts cross the proof boundary.
4. Add the bounded DynamoRIO path/observer cases under the same contract. Record seeds/replays, revisions, domain extensions, and counterexamples against the IDs above so repairs can improve the whole ecology.

These are integration targets. This mapping changes no upstream implementation and introduces no new assumed proof instance.
