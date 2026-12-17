# Customize Jupyter

The shell currently uses `python313`, `ipykernel`, Poetry, and `venvShellHook` with `.venv`. Keep the kernel and packages on the same Python interpreter. Add NumPy, SciPy, Pandas, or Matplotlib from `python313Packages` when the notebook needs them. Poetry and pip/venv are alternative project dependency workflows. Avoid nesting another virtual environment inside `.venv`.
