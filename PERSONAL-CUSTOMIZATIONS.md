# Personal customizations

This list is intentionally narrow. Upstream package choices, toolchain versions,
template structure, and supported systems are not protected and should be
accepted when upstream changes them.

| Customization | Scope | Automated check |
| --- | --- | --- |
| Use the Nix Flake Registry input `nixpkgs` in the root and registered templates | Input declarations only | `scripts/check.py` inspects every flake input and generated lock |
| Share the root Nixpkgs input with Fenix | Root and Rust input graph | `scripts/check.py` checks `follows` and lock graph |
| Keep concise customization guides alongside every template, with detailed guides for the main languages | `CUSTOMIZE.md` files in template directories | `scripts/check.py` checks coverage and content |
| Keep these customization notes and this inventory | Documentation | `scripts/check.py` checks the inventory and referenced guides |
| Maintain a standalone Fortran template as a personal extension | `fortran/flake.nix`, registration in the root `templates`, and README entry | `scripts/check.py` checks registration, documentation, and initialization |

Upstream templates have no personal package or language-version defaults.
Fortran is a separate personal extension with a small compiler and numerical
library environment. Changes to upstream packages, compilers, interpreters,
CI, Flake APIs, and template contents are accepted unless they break one of
the checks above.

Manual review is required when the root Flake changes its dynamic template input
loading model. The automated checks verify input declarations and lock wiring,
but cannot prove every future Flake structure remains semantically equivalent.
