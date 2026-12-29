"""Expose supplemental cache partitions to IFRL's ordinary Lean import closure."""

load("@ifrl//bazel/lean:defs.bzl", "LeanModuleInfo")

def _cached(ctx):
    files = ctx.files.parts
    return [
        DefaultInfo(files = depset(files)),
        LeanModuleInfo(name = ctx.label.name, olean = files[0], server = files[1], ir_sig = files[3], ir = files[4]),
    ]

_cached_module = rule(implementation = _cached, attrs = {"parts": attr.label_list(allow_files = True)})

def cached_modules(oleans):
    for path in oleans:
        stem = path[:-6]
        _cached_module(
            name = stem.replace("/", "."),
            parts = [stem + ext for ext in [".olean", ".olean.server", ".olean.private", ".ir.sig", ".ir"]],
        )
