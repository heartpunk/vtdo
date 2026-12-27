# VTDO

The convergence development is in [Convergence/Spine.lean](Convergence/Spine.lean)
and [Convergence/ObserverSketch.lean](Convergence/ObserverSketch.lean). The
[native PBT obligation map](notes/native-pbt-obligation-map.md) describes the
observer calibration and adequacy obligations.

## Experimental AYXG compatibility sketch

[VTDO.lean](VTDO.lean) is a tentative sketch for comparing implementations
through shared symbolic views. It does not replace the convergence development.
The connection to make next is to instantiate its comparison through
ObservationAdequacy and the existing A04 bridge. Agreement after projection is
not by itself proof that every admitted native entry has a classified exit.
The C.ADD example checks a toy model, not an actual Sail backend.

The optional Hoeffding lemma estimates the mass of a fixed open region, given
agreement outside that region and the stated coverage assumptions. It is not
T04's test of fresh faithful observations of a frozen candidate.

This sketch uses the existing UFDA research workspace on Abraxas. The original
Lean 4.34.0 pin is unchanged; the sketch's target uses IFRL's Lean 4.36 compiler.
The target uses prepared workspace dependencies, not a clean-machine build.

Build just VTDO from the research workspace:

```sh
export VTDO_ARTIFACT_ROOTS="$(cat .checks/vtdo-artifact-roots)"
(
  cd ufda
  ../.vscode/nix-tools/bazel build --lockfile_mode=off --jobs=1 \
    --repo_env=VTDO_ARTIFACT_ROOTS @vtdo//:VTDO
)
```

The ordered roots are local, already-built Lean artifacts, not source checkouts.
The checked configuration uses Lean 4.36.0, PaperLib revision
`a3e4347d2b7bb56d2ce731b661b1faa28e080304`, and Mathlib revision
`fc4f59e577feb1a4956671bc04ac18aaaf8cd842`, alongside the research workspace's
prepared AYXG and FSOA imports. The target is intentionally local-only; it
doesn't build or fetch the dependency stack on a clean machine.

The target emits the checked module, standard Bazel Lean setup metadata, and
the artifact search path for the VTDO file worker. Open `vtdo/VTDO.lean` in
the normal Abraxas VS Code window; restart Lean if it is still using an old
server. The file-worker selection doesn't change other files' import paths.
