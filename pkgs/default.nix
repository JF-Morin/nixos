# Packages made in this repo, added to nixpkgs as an overlay (see lib/mkHost.nix).
# Available everywhere as pkgs.<name>, and buildable alone: nix build .#herdr-app
final: prev: {
    herdr-app    = final.callPackage ./herdr/app.nix { };     # Herdr desktop app
    herdr-core   = final.callPackage ./herdr/core.nix { };    # Herdr background engine (`hc`)
    herdr-notify = final.callPackage ./herdr-notify { };      # Herdr → Noctalia notifications (Rust)
}
