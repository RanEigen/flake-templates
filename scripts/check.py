"""Validate the actual template inventory, inputs and generated locks."""
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile

root = Path.cwd()
def run(*args, **kwargs):
    return subprocess.check_output(args, text=True, **kwargs).strip()

def check(condition, message):
    if not condition:
        raise SystemExit(message)

pins = json.loads(Path("flake.lock").read_text())["nodes"]
check(set(pins) == {"root", "fenix", "nixpkgs", "rust-analyzer-src"}, "unexpected root inputs")
check(pins["fenix"]["inputs"]["nixpkgs"] == ["nixpkgs"], "root follows")
for key in ("nixpkgs", "fenix", "rust-analyzer-src"):
    pin = pins[key]["locked"]
    check(pin["type"] == "github" and pin["rev"] and pin["narHash"], key)

aliases = {"default": "empty", "c": "c-cpp", "cpp": "c-cpp"}
templates = json.loads(run("nix", "eval", "--no-update-lock-file", "--json", ".#templates",
                           "--apply", "builtins.mapAttrs (_: t: baseNameOf t.path)"))
dirs = {p.parent.name: p.parent.name for p in root.glob("*/flake.nix")}
check(templates == dirs | aliases, "template registration mismatch")
tools = {
    "c-cpp": "CXXFLAGS -std=c++23 clang-tools cmake gtest cppcheck gdb vcpkg-tool",
    "haskell": "ghc cabal-install haskell-language-server haskellPackages.shake",
    "rust": "stable clippy rustfmt cargo rustc rust-src rust-analyzer RUST_SRC_PATH openssl pkg-config cargo-watch cargo-edit cargo-deny",
    "go": "go gotools golangci-lint",
    "python": "venvShellHook .venv pip venvVersionWarn",
    "typst": "typst typstyle tinymist",
    "latex": "full texliveFull texlab tectonic",
    "nix": "nixd nixfmt statix cachix lorri niv vulnix dhall-nix",
    "shell": "shellcheck shfmt",
}
for name in ["", *dirs]:
    path = root / name / "flake.nix"
    src = path.read_text()
    check(not re.search(r"flakehub|/(home|Users|nix/store)/|127\.0\.0\.1:5496|localhost:5496", src, re.I), path)
    inputs = json.loads(run("nix-instantiate", "--eval", "--strict", "--json", "-E",
                            f"(import ./{name or '.'}/flake.nix).inputs"))
    expected = {"nixpkgs": {"url": "nixpkgs"}}
    if name in ("", "rust"):
        url = "github:nix-community/fenix" + ("/" + pins["fenix"]["locked"]["rev"] if name else "")
        expected["fenix"] = {"url": url, "inputs": {"nixpkgs": {"follows": "nixpkgs"}}}
    check(inputs == expected, path)
    code = re.sub(r"#.*", "", src)
    for tool in tools.get(name, "").split():
        check(re.search(r"(?<![\w-])" + re.escape(tool) + r"(?![\w-])", code), f"{name}: missing {tool}")
    if name == "go":
        check("go_1_" not in code and "goVersion" not in code, "fixed Go")
check(tools.keys() <= dirs.keys(), "missing core template")

dvt = run("nix", "build", "--no-update-lock-file", "--no-link", "--print-out-paths", ".#dvt") + "/bin/dvt"
for name, directory in templates.items():
    print("init", name, flush=True)
    with tempfile.TemporaryDirectory() as tmp:
        project = Path(tmp)
        run(dvt, name, cwd=tmp, env=dict(os.environ, DVT_INPUTS_FROM=str(root)))
        for file in (root / directory).rglob("*"):
            if file.is_file():
                check(file.read_bytes() == (project / file.relative_to(root / directory)).read_bytes(), file)
        run("nix-instantiate", "--parse", str(project / "flake.nix"))
        lock = json.loads((project / "flake.lock").read_text())["nodes"]
        check(set(lock) == (set(pins) if directory == "rust" else {"root", "nixpkgs"}), name)
        for key in lock.keys() - {"root"}:
            check(lock[key]["locked"] == pins[key]["locked"], key)
        if directory == "rust":
            check(lock["fenix"]["inputs"]["nixpkgs"] == ["nixpkgs"], name)
