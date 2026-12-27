"""Supply the Mathlib cache delta for SubGaussian at IFRL's Mathlib revision."""

def _inputs(ctx):
    ctx.download(
        "https://raw.githubusercontent.com/google-deepmind/formal-papers/a3e4347d2b7bb56d2ce731b661b1faa28e080304/PaperLib/Probability/Concentration/Hoeffding.lean",
        output = "PaperLib/Probability/Concentration/Hoeffding.lean",
        sha256 = "0c6aa006c76175f0286585c6d90fcb0d418c440c7867b080481e9f5a166beb86",
    )

    # Match the archive format used by IFRL's lean_repositories extension.
    archives = []
    downloads = []
    for row in ctx.read(ctx.attr.pins).splitlines():
        name, sha = row.split(" ")
        path = ctx.path("archives/" + name)
        archives.append(str(path))
        downloads.append(ctx.download("https://cache.mathlib.org/mathlib4-master/f/" + name, path, sha256 = sha, block = False))
    for download in downloads:
        download.wait()
    ctx.file("archives.json", json.encode(archives))
    leantar = ctx.which("lean").dirname.get_child("leantar")
    result = ctx.execute(["/bin/sh", "-c", 'exec "$1" --jobs 2 -x -j - < archives.json', "unpack", leantar], timeout = 300)
    if result.return_code:
        fail(result.stderr)
    ctx.delete("archives")
    ctx.delete("archives.json")
    ctx.symlink(".lake/build/lib/lean/Mathlib", "Mathlib")
    ctx.symlink(".lake/packages/batteries/.lake/build/lib/lean/Batteries", "Batteries")
    ctx.file("BUILD.bazel", """\
load("@vtdo//:defs.bzl", "cached_modules")
package(default_visibility = ["//visibility:public"])
exports_files(["PaperLib/Probability/Concentration/Hoeffding.lean"])
cached_modules(glob(["Mathlib/**/*.olean", "Batteries/**/*.olean"], allow_empty = False))
""")
    modules = ctx.execute(["find", "-L", "Mathlib", "Batteries", "-name", "*.olean"])
    if modules.return_code:
        fail(modules.stderr)
    names = sorted([s[:-6].replace("/", ".") for s in modules.stdout.splitlines()])
    if len(names) != len(archives):
        fail("Incomplete Mathlib module extraction")
    ctx.file("imports.bzl", "IMPORTS = " + repr(["@vtdo_mathlib//:" + name for name in names]))

mathlib_inputs = repository_rule(implementation = _inputs, attrs = {"pins": attr.label(mandatory = True)})
