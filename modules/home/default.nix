# Home-manager modules (imported by users/<name>/home.nix).
{ ... }:

{
    imports = [
        ./dev       # Programming tools, git, editors
        ./terminal  # Shell, prompt, terminal app
        ./desktop   # Umbriel, Hyprland and the Noctalia desktop shell
        ./apps      # Apps with custom settings (Zen browser, Herdr)
    ];
}
