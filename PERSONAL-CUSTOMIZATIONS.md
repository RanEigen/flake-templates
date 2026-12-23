# Personal customizations

This list is intentionally narrow. Upstream toolchain versions and supported
systems are not frozen. Template structure follows upstream except for the
single-file boundary below.

| Customization | Scope | Automated check |
| --- | --- | --- |
| Use the Nix Flake Registry input `nixpkgs` in the root and registered templates | Input declarations only | `scripts/check.py` inspects every flake input and generated lock |
| Share the root Nixpkgs input with Fenix | Root and Rust input graph | `scripts/check.py` checks `follows` and lock graph |
| Copy only one file from each template | Each template directory contains only `flake.nix` | `scripts/check.py` checks source directories and initialized projects |
| Centralize customization guidance without copying it into projects | Root `CUSTOMIZE.md`, with a section for every template | `scripts/check.py` checks coverage and content |
| Provide selected editor and analysis tools without freezing compiler versions | Main language `flake.nix` package lists | Template shell evaluation; IDE behavior still requires runtime testing |
| Keep these customization notes and this inventory | Documentation | `scripts/check.py` checks the inventory and referenced guides |
| Maintain a standalone Fortran template as a personal extension | `fortran/flake.nix`, registration in the root `templates`, and README entry | `scripts/check.py` checks registration, documentation, and initialization |

Upstream language versions are not frozen. Selected development tools are added
directly to template shells; no auxiliary project files are generated.
Fortran is a separate personal extension with a small compiler and numerical
library environment. Changes to upstream packages, compilers, interpreters,
CI, Flake APIs, and template contents are accepted unless they break one of
the checks above.

Manual review is required when the root Flake changes its dynamic template input
loading model. The automated checks verify input declarations and lock wiring,
but cannot prove every future Flake structure remains semantically equivalent.
