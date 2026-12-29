#!/usr/bin/env bash
set -euo pipefail

# These standalone modules import only Std and have no Lake target.
lean -DwarningAsError=true Convergence/Spine.lean
lean -DwarningAsError=true Convergence/ObserverSketch.lean
