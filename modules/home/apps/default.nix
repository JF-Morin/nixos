# Apps that need custom settings or packaging.
{ ... }:

{
    imports = [
        ./zen.nix        # Zen browser settings and theme
        ./herdr-app.nix  # Herdr: desktop app for terminals and coding agents
    ];
}
