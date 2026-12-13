# Builds herdr-notify (a small Rust program in ./src) with Nix.
{ lib, rustPlatform }:

rustPlatform.buildRustPackage {
  pname = "herdr-notify";
  version = "0.1.0";

  # Only these files are used, so editing default.nix doesn't trigger a rebuild.
  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [ ./Cargo.toml ./Cargo.lock ./src ];
  };

  # Exact versions of its Rust dependencies.
  cargoLock.lockFile = ./Cargo.lock;

  meta.mainProgram = "herdr-notify";
}
