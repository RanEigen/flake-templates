# Customize C/C++

Edit the default shell in `c-cpp/flake.nix`. It keeps the upstream compiler tools, CMake, GoogleTest, and analysis utilities. No extra numerical or parallel libraries are installed by default.

## Compiler and language standard

The `mkShell.override` block includes a commented Clang stdenv option. Select `pkgs.clangStdenv` there to use Clang. The normal package set follows the Nixpkgs compiler. Set the language standard in CMake for the project, rather than globally in the shell:

```cmake
set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
```

## Build and native dependencies

- `packages` adds tools available in the development environment, including CMake, Ninja, GDB, LLDB, Valgrind, heaptrack, clang-tidy, or cppcheck.
- `buildInputs` adds libraries linked by the project, such as Eigen, OpenBLAS, LAPACK, FFTW, or OpenMPI.
- `nativeBuildInputs` adds build-time programs and CMake discovery helpers, such as code generators and `pkg-config`.

Add only libraries used by the project. CMake can locate installed libraries through `find_package` or `pkg-config` when their Nix package provides the matching metadata.

## Combining languages

For a C++ project with Python analysis, add the selected Python interpreter and desired Python packages to this project's shell. For C++ plus a Shake build driver, add a GHC environment that contains Shake. Keep the C++ compiler, GHC package set, and Python environment aligned with the project's build files. The [Empty template](../empty/CUSTOMIZE.md) shows a multi-language shell pattern.
