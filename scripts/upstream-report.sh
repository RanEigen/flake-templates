#!/usr/bin/env bash
set -euo pipefail
base=$1
head=$2
printf '# Upstream Sync Report\n\n'
mapfile -t added < <(git diff --diff-filter=A --name-only "$base" "$head" -- '*/flake.nix' | cut -d/ -f1 | sort -u)
mapfile -t removed < <(git diff --diff-filter=D --name-only "$base" "$head" -- '*/flake.nix' | cut -d/ -f1 | sort -u)
mapfile -t updated < <(git diff --diff-filter=M --name-only "$base" "$head" -- '*/flake.nix' | cut -d/ -f1 | sort -u)
printf '## Template changes\n\n'
if ((${#added[@]})); then
  printf 'Added: %s\n' "${added[*]}"
else
  echo 'Added: none'
fi
if ((${#updated[@]})); then
  printf 'Updated: %s\n' "${updated[*]}"
else
  echo 'Updated: none'
fi
if ((${#removed[@]})); then
  printf 'Removed: %s\n' "${removed[*]}"
else
  echo 'Removed: none'
fi
printf '\n## Nix changes\n\n'
git diff --unified=0 "$base" "$head" -- '*/flake.nix' | sed -n -E '/^[+-][^+-]/p' | head -80 || true
printf '\n## Personal customizations\n\n- Registry Nixpkgs input, Fenix follows, and single-file layout: require local checks\n- Package and language versions: inherited from upstream\n\n## Required before manual merge\n\n- [ ] Formatting, initialization, independent locks, and local checks pass\n- [ ] Changed environments build and their run/test/editor entry points work\n- [ ] No unresolved errors or warnings; validation evidence is recorded\n- [ ] Maintainer explicitly approves merging this exact revision\n\nNot ready to merge until all items are completed. No automatic merge is requested.\n'
