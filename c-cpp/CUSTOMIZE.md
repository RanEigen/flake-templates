# Customize C/C++

The template follows upstream package choices and sets no compiler or language-standard default.

- Switch GCC or Clang by changing the shell's `stdenv` override. The existing commented `clangStdenv` example shows the location.
- Add command-line tools to `packages`. Put libraries needed while building in `buildInputs`, and build tools such as code generators in `nativeBuildInputs`.
- Add Eigen, BLAS, or LAPACK from `pkgs` to the inputs needed by your project. Connect them in CMake with `find_package` or `pkg-config` as appropriate.
- The existing shell includes CMake, Clang tools, cppcheck, GDB on non-Darwin systems, and vcpkg tools. Add Ninja beside CMake if your project uses it.
- Set C++ standard flags in your project build configuration, such as `CMAKE_CXX_STANDARD`, so editor, CI, and production builds agree.
