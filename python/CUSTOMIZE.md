# Customize Python

The template follows upstream Python package choices. It does not set a personal Python version.

- Select a Python interpreter through the corresponding `pkgs.pythonXY` attribute if a project needs a specific version.
- Add Python libraries through that interpreter's `python.pkgs` set or use `python.withPackages`. Keep application dependencies in the project's own dependency file when that is its chosen workflow.
- The shell uses `venvShellHook` and `.venv`. Recreate the environment after changing the interpreter version. The existing hook warns about a version mismatch.
- NumPy, SciPy, SymPy, and Matplotlib can be added from the selected interpreter's package set when available.
- Add tools such as uv or Ruff to the shell's `packages`. Decide whether each tool is managed by Nix or the project's Python environment and avoid maintaining two competing versions.
