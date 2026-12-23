# Maintainer notes

## Personal customization boundary

The repository follows upstream language versions, supported systems, Flake APIs,
and CI. Protected choices are listed in
[PERSONAL-CUSTOMIZATIONS.md](PERSONAL-CUSTOMIZATIONS.md): Registry inputs, shared
Fenix Nixpkgs, single-file templates, centralized guidance, and selected editor
tools. Each registered template directory must contain exactly `flake.nix`;
documentation and repository maintenance files stay at the root.

`nixpkgs.url = "nixpkgs"` is resolved through the local Flake Registry when a project is locked. Each generated project owns its `flake.lock`. For this machine, create a template and use the locked NixOS inputs before the first development shell:

```bash
nix flake init --template github:RanEigen/flake-templates#rust
nix flake lock --inputs-from "$HOME/nixos-config"
nix develop
```

Replace `rust` with the desired template. `nix flake init` copies only
`flake.nix`; it does not lock dependencies. Do not copy the system lock file
into a project. The NixOS Registry entry points at its locked Nixpkgs, and binary
caches are configured separately. No cache proxy address or machine path
belongs in template flakes.

Generated projects have no `.envrc`. Launch Zed with
`nix develop --command zeditor .` to inherit the project tools. Do not silently
recreate deleted auxiliary files from a shell hook. Runtime directories created
by language tools remain normal project outputs.

## Validation

`.github/workflows/template-tests.yml` runs without write credentials. It checks
Nix formatting, root flake checks, evaluates template shells on Linux and
additional supported systems, and runs `scripts/check.py`. That script verifies
the single-file source layout, initializes every template with native
`nix flake init`, asserts that only `flake.nix` was copied, and creates a portable
project lock using the repository's fixed test input. It also checks centralized
guidance and declared input customizations without freezing language versions.

For local validation, run these commands sequentially from this repository root:

```bash
python3 scripts/check.py
nix fmt -- --fail-on-change --walk filesystem --tree-root .
nix flake check --all-systems --no-build --no-write-lock-file --option abort-on-warn true --option eval-cache false
```

Filesystem traversal checks the current files, including an uncommitted cleanup,
without Git-walker warnings about deleted index entries. The explicit tree root
keeps traversal inside this checkout. Disabling only the evaluation cache avoids
SQLite contention; it does not disable template checks. `--no-build` validates
outputs without building every compiler or the full TeX environment. The native
initializer tests also reject unexpected files after locking and verify that
`dvt` refuses to overwrite an existing project. Failed subprocess diagnostics
are printed before the checker exits.

## Daily upstream sync

`.github/workflows/upstream-sync.yml` runs daily at 03:17 UTC and supports manual dispatch from `main`. `scripts/merge.sh` starts from the existing synchronization branch when present, includes current personal `main`, then performs a three-way `--no-ff` merge of upstream `main`. It does not reset or force push. Existing manual commits on the sync branch are retained. No changes means no PR update. A conflict stops the run and reports the unmerged paths.

The sync job creates or updates the `bot/sync-upstream` PR. Template CI validates it. Only the successful required `template-ci` check allows the job to request GitHub Auto-merge with a merge commit. Reports include added, updated, and removed template directories plus changed Nix lines. Upstream changes to CI and scripts are allowed through the same PR tests.

If upstream adds or restores auxiliary files inside templates, the layout check
must fail rather than copying those files into new projects. Resolve such changes
explicitly and move useful guidance to the root `CUSTOMIZE.md`.

## GitHub setup

The `main` branch requires a PR and the `template-ci` check, follows the latest base, disallows force pushes and deletion, and uses merge commits. Auto-merge is enabled. The `upstream-sync` environment should permit deployment from `main` only.

Configure either a GitHub App or a fine-grained PAT as environment credentials. A GitHub App uses variable `SYNC_CLIENT_ID` and secret `SYNC_PRIVATE_KEY`. The alternative is secret `UPSTREAM_SYNC_TOKEN`. Grant repository-scoped Contents and Pull requests read/write, plus Actions read. Grant Issues write only if issue reporting is enabled. Checks read is not needed: the workflow conclusion is checked for the exact PR commit, and GitHub Auto-merge enforces the required `template-ci` branch-protection rule. Keep credentials in the protected sync environment. `template-tests.yml` has read-only permissions and receives no sync token.

If sync stops, inspect the Actions log and the reported paths. Resolve the conflict on `bot/sync-upstream` with a normal merge commit, retain both personal and upstream intent, rerun the checks, and dispatch the sync workflow again. Never resolve by choosing an entire upstream or personal file when only a region conflicts.
