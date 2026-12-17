"""Check only the explicitly listed personal customizations."""
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile

ROOT = Path.cwd()
CUSTOM_TEMPLATES = ("c-cpp", "haskell", "rust", "python", "go", "typst", "latex", "nix", "shell")

def run(*args, cwd=None, env=None):
    return subprocess.check_output(args, cwd=cwd, env=env, text=True).strip()

def require(ok, message):
    if not ok:
        raise SystemExit(message)

# Ensure newly added or removed upstream templates are accepted automatically.
registered = json.loads(run(
    "nix", "eval", "--no-update-lock-file", "--json", ".#templates",
    "--apply", "builtins.mapAttrs (_: t: baseNameOf t.path)"
))
actual = {p.parent.name: p.parent.name for p in ROOT.glob("*/flake.nix")}
require(registered == actual | {"default": "empty", "c": "c-cpp", "cpp": "c-cpp"},
        "template registration does not match directories")

manifest = Path("PERSONAL-CUSTOMIZATIONS.md").read_text()
require("There are no personal package or language-version defaults." in manifest,
        "personal defaults were added without approval")
for name in CUSTOM_TEMPLATES:
    guide = ROOT / name / "CUSTOMIZE.md"
    require(guide.is_file() and guide.stat().st_size > 100, f"missing customization guide: {guide}")
require("PERSONAL-CUSTOMIZATIONS.md" in Path("MAINTENANCE.md").read_text(),
        "maintenance guide must link the customization inventory")

# Inputs are protected narrowly. Template package selections and versions are intentionally free.
root_inputs = json.loads(run("nix-instantiate", "--eval", "--strict", "--json", "-E",
                             "(import ./flake.nix).inputs"))
require(root_inputs["nixpkgs"] == {"url": "nixpkgs"}, "root Nixpkgs Registry input changed")
require(root_inputs["fenix"]["inputs"]["nixpkgs"] == {"follows": "nixpkgs"},
        "root Fenix must share Nixpkgs")
for path in [Path("flake.nix"), *ROOT.glob("*/flake.nix")]:
    source = path.read_text()
    require(not re.search(r'https?://flakehub\.com/f/[^\s\"]*nixpkgs', source, re.I),
            f"independent FlakeHub Nixpkgs input: {path}")
    require(not re.search(r"/home/|/Users/|/nix/store/|127\.0\.0\.1:5496", source),
            f"machine-specific path or cache URL: {path}")
    inputs = json.loads(run("nix-instantiate", "--eval", "--strict", "--json", "-E",
                            f"(import ./{path.resolve().relative_to(ROOT.resolve()).as_posix()}).inputs"))
    require(inputs.get("nixpkgs", {}).get("url") == "nixpkgs", f"Nixpkgs input changed: {path}")
    if path.parent.name == "rust":
        require(inputs["fenix"]["inputs"]["nixpkgs"] == {"follows": "nixpkgs"},
                "Rust Fenix must follow Nixpkgs")

# Confirm a portable, independently locked project can be generated for every registered template.
root_lock = json.loads(Path("flake.lock").read_text())["nodes"]
for template, directory in registered.items():
    print(f"initializing {template}", flush=True)
    with tempfile.TemporaryDirectory() as tmp:
        env = dict(os.environ, XDG_CACHE_HOME="/tmp/nix-cache-personal", DVT_INPUTS_FROM=str(ROOT))
        run("nix", "flake", "init", "--template", f"path:{ROOT}#{template}", cwd=tmp, env=env)
        run("nix", "flake", "lock", "--inputs-from", str(ROOT), f"path:{tmp}", cwd=tmp, env=env)
        generated = Path(tmp, "flake.nix")
        require(generated.is_file(), f"template did not create flake.nix: {template}")
        run("nix-instantiate", "--parse", str(generated))
        lock_path = Path(tmp, "flake.lock")
        lock = json.loads(lock_path.read_text())["nodes"]
        require("root" in lock and "nixpkgs" in lock, f"missing independent lock: {template}")
        for node in lock.values():
            locked = node.get("locked", {})
            require(locked.get("type") != "path" and not str(locked.get("url", "")).startswith(("file:", "git+file:")),
                    f"non-portable lock for {template}")
        expected_nixpkgs = root_lock[root_lock["root"]["inputs"]["nixpkgs"]]["locked"]
        actual_nixpkgs = lock[lock["root"]["inputs"]["nixpkgs"]]["locked"]
        require(actual_nixpkgs.get("narHash") == expected_nixpkgs.get("narHash"),
                f"generated Nixpkgs lock did not use configured Registry input: {template}")
        require(len(lock) >= 2, f"empty dependency lock: {template}")

print("personal customization checks passed")
