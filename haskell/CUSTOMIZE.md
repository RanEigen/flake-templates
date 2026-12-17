# Customize Haskell

The Haskell packages belong to a compiler-specific package set. Choose the GHC and libraries together in `haskell/flake.nix`.

## Full Haskell development

For a shell that provides GHC with selected libraries, use `pkgs.haskellPackages.ghcWithPackages`:

```nix
ghcEnv = pkgs.haskellPackages.ghcWithPackages (haskell:
  [ haskell.shake haskell.aeson haskell.vector haskell.text ]
);
```

Add `ghcEnv`, `cabal-install`, and a compatible HLS to `packages`. Do not also add the standalone `ghc` package when `ghcEnv` already supplies it. GHC and libraries must come from the same compatible Haskell package set. HLS releases support particular GHC versions, so check compatibility when changing the compiler.

## Shake-only build shell

For a project that only runs a Shake build file, use a smaller shell and leave HLS out:

```nix
shakeGhc = pkgs.haskellPackages.ghcWithPackages (haskell: [ haskell.shake ]);
packages = [ shakeGhc ];
```

Then run `runghc Shakefile.hs`. Add project libraries such as Aeson, Vector, or Text only when the Shake program imports them. For full editor and Cabal development, use the normal Haskell shell instead.
