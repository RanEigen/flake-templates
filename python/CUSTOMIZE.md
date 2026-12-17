# Customize Python

`python/flake.nix` keeps the upstream interpreter version variable, `.venv`, `venvShellHook`, and mismatch warning. Change the existing `version` value for a project-specific interpreter and recreate `.venv` afterward.

## Python packages and tools

- `python.pkgs` refers to packages built for that exact Python interpreter. Use it for Python libraries such as NumPy, SciPy, SymPy, Pandas, Matplotlib, or Jupyter when the package exists there.
- `pkgs` refers to Nixpkgs system packages and command-line tools. Ruff, uv, and basedpyright can be added there when available, or through the matching Python package set when appropriate.
- `python.withPackages (p: [ p.numpy p.pandas ])` creates a Python environment containing selected libraries. Use this approach when the shell needs a single Nix-managed interpreter environment.

`venvShellHook` creates or activates the project's `.venv`. It is useful when project dependencies are managed with pip or uv. Keep those dependencies in the project's requirements or pyproject file. Avoid creating another virtual environment inside the existing `.venv`, and avoid installing the same library from Nix and pip unless the project deliberately needs that split.
