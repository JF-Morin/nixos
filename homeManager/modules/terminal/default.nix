# Terminal setup.
{ ... } :

{
    imports = [
        ./zsh.nix         # Shell
        ./eza.nix         # Modern `ls`
        ./oh-my-posh.nix  # Prompt theme
        ./ghostty.nix     # Terminal app
    ];
}
