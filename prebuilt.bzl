"""Expose prebuilt Lean artifacts for this local research component."""

def _prepared_lean(ctx):
    value = ctx.getenv("VTDO_ARTIFACT_ROOTS")
    if not value:
        fail("Set VTDO_ARTIFACT_ROOTS to the ordered, prebuilt remote Lean artifact roots.")
    roots = value.split(":")
    for i, root in enumerate(roots):
        if not root.startswith("/") or not ctx.path(root).exists:
            fail("Missing absolute VTDO Lean artifact root: " + root)
        ctx.symlink(root, "lib/" + ("0000" + str(i))[-4:])
    ctx.file("roots.txt", "\n".join(["lib/" + ("0000" + str(i))[-4:] for i in range(len(roots))]) + "\n")
    ctx.file("BUILD.bazel", """\
package(default_visibility = ["//visibility:public"])
exports_files(["roots.txt"])
filegroup(
    name = "artifacts",
    srcs = glob(["lib/**/*.olean", "lib/**/*.olean.*", "lib/**/*.ir", "lib/**/*.ir.sig"], allow_empty = False),
)
""")

prepared_lean = repository_rule(
    implementation = _prepared_lean,
    environ = ["VTDO_ARTIFACT_ROOTS"],
    local = True,
)
