# MyST Markdown

The project builds the existing convergence outline with the MyST Markdown CLI (`mystmd`). The Nix flake pins the CLI and Node runtime through the repository's locked Nixpkgs revision.

```sh
nix develop .#docs
myst build --html
myst start
```

`myst build --html` writes static HTML under `_build/html/`. The first site build fetches the `book-theme` template and its web libraries into `_build/templates/`; those template assets update independently of the Nix flake lock. `myst clean` clears MyST's generated build files and cached templates.
