# Home-manager modules (imported by users/<name>/home.nix).
{ ... }:

{
    imports = [
        ./host.nix  # my.monitors, my.nvidia: set per computer in hosts/<name>/home.nix
        ./dev       # Programming tools, git, editors
        ./terminal  # Shell, prompt, terminal app
        ./desktop   # Umbriel, Hyprland and the Noctalia desktop shell
        ./apps      # Apps with custom settings (Zen browser, Herdr)
    ];
}
