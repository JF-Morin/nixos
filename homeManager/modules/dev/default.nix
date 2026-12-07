# Programming tools.
{ config ,pkgs, ... }:

{
    imports = [
        ./gh.nix          # GitHub command line (gh)
        ./git.nix         # Git settings and shortcuts
        ./dev-tools.nix   # Compilers and language runtimes
        ./lsp.nix         # Language servers (code completion and errors in the editor)
        ./formatters.nix  # Code formatters
        ./neovim.nix      # Neovim editor
    ];
}
