"""Check VTDO with the workspace compiler and export its editor setup."""

load("@ifrl_lean_tools//:tools.bzl", "LEAN")

def _vtdo_module(ctx):
    roots = {}
    for file in ctx.files.artifacts:
        prefix, relative = file.path.split("/lib/", 1)
        roots[prefix + "/lib/" + relative.split("/", 1)[0]] = True
    convergence = ctx.files.convergence
    for file in convergence:
        roots[file.path.split("/Convergence/", 1)[0]] = True
    lean_path = ":".join(sorted(roots.keys()))

    setup = ctx.actions.declare_file(ctx.label.name + ".setup.json")
    path_file = ctx.actions.declare_file(ctx.label.name + ".lean-path")
    olean = ctx.actions.declare_file(ctx.label.name + ".olean")
    ctx.actions.write(setup, json.encode({
        "name": ctx.label.name,
        "isModule": False,
        "options": {},
        "plugins": [],
        "dynlibs": [],
        "importArts": {},
    }))
    ctx.actions.write(path_file, lean_path + "\n")
    ctx.actions.run(
        executable = LEAN,
        arguments = ["--setup", setup.path, "-DwarningAsError=true", "-o", olean.path, ctx.file.src.path],
        inputs = depset([ctx.file.src, setup] + ctx.files.artifacts + convergence),
        outputs = [olean],
        env = {"LEAN_PATH": lean_path},
        mnemonic = "VtdoLean",
        # Prepared paths include existing Linux cache symlinks under /tmp.
        execution_requirements = {"no-remote": "1", "no-sandbox": "1"},
    )
    return [DefaultInfo(files = depset([olean, setup, path_file]))]

vtdo_module = rule(
    implementation = _vtdo_module,
    attrs = {
        "src": attr.label(allow_single_file = [".lean"], mandatory = True),
        "artifacts": attr.label(default = Label("@vtdo_prebuilt//:artifacts")),
        "convergence": attr.label_list(),
    },
)
