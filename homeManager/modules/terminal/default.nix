# Terminal setup.
{ ... } :

{
    imports = [
        ./zsh.nix         # Shell
        ./eza.nix         # Modern `ls`
        ./starship.nix    # Prompt theme
        ./ghostty.nix     # Terminal app
    ];
}
