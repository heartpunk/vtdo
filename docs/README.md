# MyST Markdown

The project builds the existing convergence outline with the MyST Markdown CLI (`mystmd`). The default Nix development shell includes Lean, MyST, and Node, pinned through the repository's locked Nix inputs.

```sh
nix develop
myst build --html
myst start
```

`myst build --html` writes static HTML under `_build/html/`. The first site build fetches the `book-theme` template and its web libraries into `_build/templates/`; those template assets update independently of the Nix flake lock. `myst clean` clears MyST's generated build files and cached templates.

## Pre-rendered notes

See [rendered/README.md](rendered/README.md) for a PDF and a downloadable HTML bundle; neither requires MyST.
