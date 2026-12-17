# Maintainer notes

## Personal customization boundary

The repository follows upstream changes to templates, package choices, language versions, supported systems, Flake structure, and CI. The only protected choices are listed in [PERSONAL-CUSTOMIZATIONS.md](PERSONAL-CUSTOMIZATIONS.md): Registry-based Nixpkgs inputs, shared Fenix Nixpkgs, and concise guides for the main templates. There are no personal language or package defaults.

`nixpkgs.url = "nixpkgs"` is resolved through the local Flake Registry when a project is locked. Each generated project owns its `flake.lock`. For this machine, create a template and use the locked NixOS inputs before the first development shell:

```bash
nix flake init --template github:RanEigen/flake-templates#rust
nix flake lock --inputs-from "$HOME/nixos-config"
nix develop
```

Replace `rust` with the desired template. `nix flake init` copies files; it does not lock the new project's dependencies. Do not copy the system lock file into a project. The NixOS configuration currently uses a channel tarball, its Registry entry points at the local locked Nixpkgs, and selector4nix serves binary caches separately. No cache proxy address or machine path belongs in template flakes.

## Validation

`.github/workflows/template-tests.yml` runs without write credentials. It checks Nix formatting, root flake checks, evaluates all template shells on Linux and additional supported systems, and runs `scripts/check.py`. That script initializes every registered template with the native `nix flake init` command in a temporary directory, creates a portable project lock using the repository's fixed test input, and checks only the declared customizations. It deliberately does not assert upstream package names or language versions.

## Daily upstream sync

`.github/workflows/upstream-sync.yml` runs daily at 03:17 UTC and supports manual dispatch from `main`. `scripts/merge.sh` starts from the existing synchronization branch when present, includes current personal `main`, then performs a three-way `--no-ff` merge of upstream `main`. It does not reset or force push. Existing manual commits on the sync branch are retained. No changes means no PR update. A conflict stops the run and reports the unmerged paths.

The sync job creates or updates the `bot/sync-upstream` PR. Template CI validates it. Only the successful required `template-ci` check allows the job to request GitHub Auto-merge with a merge commit. Reports include added, updated, and removed template directories plus changed Nix lines. Upstream changes to CI and scripts are allowed through the same PR tests.

## GitHub setup

The `main` branch requires a PR and the `template-ci` check, follows the latest base, disallows force pushes and deletion, and uses merge commits. Auto-merge is enabled. The `upstream-sync` environment should permit deployment from `main` only.

Configure either a GitHub App or a fine-grained PAT as environment credentials. A GitHub App uses variable `SYNC_CLIENT_ID` and secret `SYNC_PRIVATE_KEY`. The alternative is secret `UPSTREAM_SYNC_TOKEN`. Grant repository-scoped Contents and Pull requests read/write, plus Actions read. Grant Issues write only if issue reporting is enabled. Checks read is not needed: the workflow conclusion is checked for the exact PR commit, and GitHub Auto-merge enforces the required `template-ci` branch-protection rule. Keep credentials in the protected sync environment. `template-tests.yml` has read-only permissions and receives no sync token.

If sync stops, inspect the Actions log and the reported paths. Resolve the conflict on `bot/sync-upstream` with a normal merge commit, retain both personal and upstream intent, rerun the checks, and dispatch the sync workflow again. Never resolve by choosing an entire upstream or personal file when only a region conflicts.
