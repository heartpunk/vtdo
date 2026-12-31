#!/usr/bin/env bash
set -euo pipefail

root=${IFRL_CI_ROOT:-${IFRL_SRC:?run inside nix develop .#ci}}
exec bash "$root/ci/bazel.sh" test --lockfile_mode=error --override_module="ifrl=$root" \
  //:all
