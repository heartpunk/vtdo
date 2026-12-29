# VTDO

The convergence development is in [Convergence/Spine.lean](Convergence/Spine.lean)
and [Convergence/ObserverSketch.lean](Convergence/ObserverSketch.lean). The
[native PBT obligation map](notes/native-pbt-obligation-map.md) describes the
observer calibration and adequacy obligations.

## Experimental AYXG compatibility sketch

[VTDO.lean](VTDO.lean) is a tentative sketch for comparing implementations
through shared symbolic views. It does not replace the convergence development.
The sketch compares actual captures of the current pipeline on admitted cases.
A usable, calibrated comparison characterizes the independent semantic goal
under observation adequacy. Rejection yields no verdict. The conditional
suffix theorem in the spine returns T01 under true retention, suffix discovery
and repair, and eventual positive soundness. The original exact A04 and T01
remain available separately. See the obligation map for the countermodel and
the alternative sufficient conditions for soundness.
Coverage is checked on concrete entries before projection; a Lean negative
control rejects a hidden stalled entry. The C.ADD example is still a toy model.
The optional Hoeffding lemma estimates the mass of a fixed open region, given
agreement outside that region and the stated coverage assumptions. It is not
T04's test of fresh faithful observations of a frozen candidate.

## Building the sketch and preparing the editor

Use the Lean 4.36 UFDA research workspace. The UFDA root module must declare
`bazel_dep(name = "vtdo", version = "0.1.0")` and
`local_path_override(module_name = "vtdo", path = "../vtdo")` alongside its
existing IFRL, AYXG and FSOA dependencies. From the workspace root, use the
same worker image as the checked-out IFRL build.

```sh
(
  set -eu
  cd ufda
  image=$(sed -n 's/.*container-image=\([^ ]*\).*/\1/p' ../ifrl/ci/bazel-lean.sh)
  test -n "$image"
  ../.vscode/nix-tools/bazel --bazelrc=../ifrl/bazel/buildbuddy.bazelrc \
    --bazelrc="$HOME/.config/bazel/fleet-buildbuddy.bazelrc" \
    build --config=buildbuddy --remote_default_exec_properties=container-image="$image" \
    --strategy=RunfilesTree=local --strategy=LeanModule=remote,local \
    --lockfile_mode=off --remote_download_outputs=all @vtdo//:VTDO
)
```

The editor uses the resulting local imports through the workspace's
`lake setup-file` dispatcher. Repeat the build after dependency changes and
restart the Lean file worker. Editing the sketch requires no remote lookup.

Bazel fetches PaperLib's Hoeffding source at
`a3e4347d2b7bb56d2ce731b661b1faa28e080304` and checks its SHA-256.
The supplemental archive list in `mathlib-cache.sha256` covers the
`Mathlib.Probability.Moments.SubGaussian` cache closure at Mathlib
`fc4f59e577feb1a4956671bc04ac18aaaf8cd842` after subtracting the archives in
IFRL's `bazel/lean/lean-cache.sha256`. Refresh both lists together when
changing Mathlib. Each line records the archive filename and its SHA-256.
