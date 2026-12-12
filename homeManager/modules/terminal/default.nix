# Terminal setup.
{ ... } :

{
    imports = [
        ./zsh.nix         # Shell
        ./eza.nix         # Modern `ls`
        ./oh-my-posh.nix  # Prompt theme
        ./starship.nix    # Prompt theme (alternative, to compare)
        ./ghostty.nix     # Terminal app
    ];
}
