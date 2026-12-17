set -euo pipefail
if [[ $# != 1 || -e flake.nix || -e flake.lock || -L flake.lock || -L flake.nix ]]; then
  echo "Usage: dvt TEMPLATE in a new project without flake.nix or flake.lock" >&2
  exit 1
fi
sourceFlake=${DVT_INPUTS_FROM:-"$HOME/nixos-config"}
if [[ ! -f "$sourceFlake/flake.lock" ]]; then
  [[ -z ${DVT_INPUTS_FROM:-} ]] || exit 1
  sourceFlake=$DVT_ROOT
fi
export NIX_CONFIG="${NIX_CONFIG:-}
extra-experimental-features = nix-command flakes"
nix flake init -t "path:$DVT_ROOT#$1"
tmp=$(mktemp -d)
trap 'rm -f "$tmp/lock"; rmdir "$tmp"' EXIT
nix flake lock --inputs-from "$sourceFlake" --output-lock-file "$tmp/lock" "path:$PWD"
jq -e --slurpfile source "$sourceFlake/flake.lock" '
  def pin: .nodes[.nodes[.root].inputs.nixpkgs].locked;
  (pin.narHash != null and pin == ($source[0]|pin)) and
  all(.nodes[].locked | select(. != null);
      (.type != "path" and ((.url // "") | test("^file:|^git\\+file:|^/") | not)))
' "$tmp/lock" >/dev/null || { echo "Unexpected or local input. Lock rejected." >&2; exit 1; }
(set -C; cat "$tmp/lock" >flake.lock)
