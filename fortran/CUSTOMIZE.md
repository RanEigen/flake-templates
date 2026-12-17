# Customize Fortran

This personal template is separate from the upstream C/C++ template. Its shell provides GFortran, CMake, Ninja, pkg-config, OpenBLAS, and LAPACK on x86_64 Linux.

- Change the compiler package in `packages` if the project uses another Fortran compiler.
- Add CMake helpers and code generators to `nativeBuildInputs`. Keep libraries linked by the program in `buildInputs` or `packages` as appropriate.
- OpenBLAS and LAPACK are included for common numerical projects. Remove them in a project copy when unused. Add OpenMPI only when the project needs MPI.
- Add Python in a combined project's shell when scripts or analysis need it. Manage Python project dependencies through the chosen Python workflow.
- Check compiler, BLAS/LAPACK ABI, MPI implementation, and target platform compatibility before combining native libraries.
