"""Validate the explicitly protected input, documentation, and template behavior."""
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

ROOT = Path.cwd()

def run(*args, cwd=None, env=None, check=True):
    result = subprocess.run(args, cwd=cwd, env=env, text=True,
                            stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    if not check:
        return (result.stdout + result.stderr).strip()
    if result.stderr:
        print(result.stderr, file=sys.stderr, end="")
    if result.returncode:
        print(result.stdout, file=sys.stderr, end="")
        result.check_returncode()
    return result.stdout.strip()

def require(ok, message):
    if not ok:
        raise SystemExit(message)

# Dynamic directory registration should follow upstream additions and removals.
registered = json.loads(run(
    "nix", "eval", "--no-update-lock-file", "--json", ".#templates",
    "--apply", "builtins.mapAttrs (_: t: baseNameOf t.path)"
))
directories = {p.parent.name: p.parent.name for p in ROOT.glob("*/flake.nix")}
require(registered == directories | {"default": "empty", "c": "c-cpp", "cpp": "c-cpp"},
        "registered templates differ from template directories")

manifest = Path("PERSONAL-CUSTOMIZATIONS.md").read_text()
require("Upstream language versions are not frozen." in manifest,
         "customization policy must leave upstream language versions unprotected")
require("Fortran is a separate personal extension" in manifest,
        "personal Fortran extension must be declared")
guide_text = (ROOT / "CUSTOMIZE.md").read_text()
parts = re.split(r"^## ([a-z0-9-]+)\s*$", guide_text, flags=re.M)
guides = dict(zip(parts[1::2], parts[2::2]))
require(set(guides) == set(directories), "root guide must cover exactly the registered template directories")
for name in directories:
    require({p.name for p in (ROOT / name).iterdir()} == {"flake.nix"},
            f"{name} must contain only flake.nix")
    require(len(guides[name].strip()) > 80, f"missing centralized guidance: {name}")
required_guidance = {
    "c-cpp": ["Clang", "CMAKE_CXX_STANDARD 23", "nativeBuildInputs", "OpenMPI", "Shake", "Python"],
    "haskell": ["ghcWithPackages", "haskell.shake", "haskell.aeson", "HLS", "runghc Shakefile.hs"],
    "python": ["python.pkgs", "withPackages", "venvShellHook", "NumPy", "uv", "basedpyright"],
    "rust": ["Fenix", "rust-src", "RUST_SRC_PATH", "cargo-nextest", "Cargo.toml", "follows"],
    "go": ["goVersion", "gopls", "golangci-lint", "Go Modules"],
    "java": ["javaVersion", "JAVA_TOOL_OPTIONS", "JUnit", "Checkstyle"],
    "node": ["Yarn", "npm", "pnpm", "lock file"],
    "jupyter": ["python313", "ipykernel", "Poetry", "venvShellHook"],
    "latex": ["texlive.combine", "ctex", "XeLaTeX", "LuaLaTeX", "pdfLaTeX", "Tectonic", "TexLab"],
    "typst": ["Tinymist", "Typstyle", "typstPackages", "Typst Universe"],
    "r": ["rWrapper.override", "ggplot2", "dplyr", "system tools"],
    "ocaml": ["ocamlPackages", "Dune", "odoc", "ocamlformat"],
    "elixir": ["Erlang/OTP", "Beam package set", "mix.lock"],
    "clojure": ["JDK", "Boot", "Leiningen"],
    "gleam": ["Erlang", "Gleam libraries"],
    "empty": ["Flake inputs", "Toolchain", "Native dependencies", "Shell hooks", "C++", "Shake", "Python"],
}
for name, terms in required_guidance.items():
    guide = guides[name]
    for term in terms:
        require(term.lower() in guide.lower(), f"CUSTOMIZE.md#{name} lost declared guidance: {term}")
readme = Path("README.md").read_text()
for name in directories:
    require(re.search(rf"\[`{re.escape(name)}`\]\(\./{re.escape(name)}/?\)", readme),
            f"README template table is missing {name}")

# Assert only the declared input policy. Do not freeze upstream package/tool choices.
root_inputs = json.loads(run("nix-instantiate", "--eval", "--strict", "--json", "-E",
                             "(import ./flake.nix).inputs"))
require(root_inputs["nixpkgs"] == {"url": "nixpkgs"}, "root Registry input changed")
require(root_inputs["templates-nixpkgs"]["url"] == "github:NixOS/nixpkgs/nixos-unstable",
        "root CI input must be an explicit GitHub Nixpkgs source")
require(root_inputs["templates-fenix"]["inputs"]["nixpkgs"] == {"follows": "templates-nixpkgs"},
        "CI Fenix must follow the fixed CI Nixpkgs")
lock = json.loads(Path("flake.lock").read_text())["nodes"]
ci_pin = lock["templates-nixpkgs"]["locked"]
require(ci_pin.get("type") == "github" and ci_pin.get("owner") == "NixOS"
        and ci_pin.get("repo") == "nixpkgs" and ci_pin.get("rev") and ci_pin.get("narHash"),
        "CI Nixpkgs must be fixed in flake.lock")
require(lock["templates-fenix"]["inputs"]["nixpkgs"] == ["templates-nixpkgs"],
        "locked CI Fenix input does not follow CI Nixpkgs")
for path in [Path("flake.nix"), *ROOT.glob("*/flake.nix")]:
    source = path.read_text()
    require(not re.search(r'https?://flakehub\.com/f/[^\s"]*nixpkgs', source, re.I),
            f"independent FlakeHub Nixpkgs input in {path}")
    require(not re.search(r"/home/|/Users/|/nix/store/|127\.0\.0\.1:5496", source),
            f"machine path or local cache URL in {path}")
    relative = path.resolve().relative_to(ROOT.resolve()).as_posix()
    inputs = json.loads(run("nix-instantiate", "--eval", "--strict", "--json", "-E",
                            f"(import ./{relative}).inputs"))
    require(inputs.get("nixpkgs", {}).get("url") == "nixpkgs", f"Nixpkgs Registry input changed in {path}")
    if path.parent.name == "rust":
        require(inputs["fenix"]["inputs"]["nixpkgs"] == {"follows": "nixpkgs"},
                "Rust Fenix must follow project Nixpkgs")

# The new personal extension is intentionally scoped to Fortran's declared tools.
fortran = directories["fortran"]
for package in ("gfortran", "cmake", "ninja", "pkg-config", "openblas", "lapack"):
    require(re.search(rf"\b{package}\b", (ROOT / fortran / "flake.nix").read_text()),
            f"Fortran template is missing {package}")
require("OpenMPI only when" in (ROOT / fortran / "flake.nix").read_text(),
        "OpenMPI should remain optional")

# Initialize every template, parse the generated flake, and verify a portable independent lock.
root_lock = json.loads(Path("flake.lock").read_text())["nodes"]
expected_nixpkgs = root_lock[root_lock["root"]["inputs"]["nixpkgs"]]["locked"]
for template, directory in registered.items():
    print(f"initializing {template}", flush=True)
    with tempfile.TemporaryDirectory() as tmp:
        env = dict(os.environ, XDG_CACHE_HOME="/tmp/nix-cache-template-tests")
        run("nix", "flake", "init", "--template", f"path:{ROOT}#{template}", cwd=tmp, env=env)
        generated = Path(tmp, "flake.nix")
        require(generated.is_file(), f"{template} did not create flake.nix")
        require({p.name for p in Path(tmp).iterdir()} == {"flake.nix"},
                f"{template} copied files other than flake.nix")
        run("nix-instantiate", "--parse", str(generated))
        for source in (ROOT / directory).rglob("*"):
            if source.is_file():
                target = Path(tmp, source.relative_to(ROOT / directory))
                require(target.is_file() and target.read_bytes() == source.read_bytes(),
                        f"template initialization omitted or changed {source.relative_to(ROOT / directory)}")
        run("nix", "flake", "lock", "--inputs-from", str(ROOT), f"path:{tmp}", cwd=tmp, env=env)
        require({p.name for p in Path(tmp).iterdir()} == {"flake.nix", "flake.lock"},
                f"{template} locking created unexpected project files")
        nodes = json.loads(Path(tmp, "flake.lock").read_text())["nodes"]
        require("root" in nodes and "nixpkgs" in nodes, f"{template} has no independent Nixpkgs lock")
        for node in nodes.values():
            locked = node.get("locked", {})
            require(locked.get("type") != "path" and not str(locked.get("url", "")).startswith(("file:", "git+file:")),
                    f"{template} lock contains a local path")
        actual = nodes[nodes["root"]["inputs"]["nixpkgs"]]["locked"]
        require(actual.get("narHash") == expected_nixpkgs.get("narHash"),
                f"{template} did not use the fixed CI lock input")

# Exercise dvt from this working tree, including a clear invalid-name error.
dvt_store = run("nix", "build", "--quiet", "--no-update-lock-file", "--no-link", "--print-out-paths", ".#dvt")
dvt = f"{dvt_store}/bin/dvt"
with tempfile.TemporaryDirectory() as tmp:
    invalid = run(dvt, "not-a-template", cwd=tmp, check=False)
    require("Unknown template" in invalid and "Available templates" in invalid,
            "dvt should report an invalid template and valid choices")
    require(not Path(tmp, "flake.nix").exists(), "invalid dvt invocation created a project")
with tempfile.TemporaryDirectory() as tmp:
    run(dvt, "fortran", cwd=tmp)
    require(Path(tmp, "flake.nix").is_file(), "dvt did not initialize a valid template")
    require({p.name for p in Path(tmp).iterdir()} == {"flake.nix"},
            "dvt copied files other than flake.nix")
    original = Path(tmp, "flake.nix").read_bytes()
    refusal = run(dvt, "fortran", cwd=tmp, check=False)
    require("Refusing to overwrite" in refusal, "dvt should refuse an existing project")
    require(Path(tmp, "flake.nix").read_bytes() == original, "dvt changed an existing project")

print("declared customization and template checks passed")
