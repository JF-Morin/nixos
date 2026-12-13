# Compilers, runtimes and build tools.
{ pkgs, ... }:

{
    home.packages = with pkgs; [
        docker                 # Docker command line (the service is in modules/nixos/services/docker.nix)
        python314              # Python 3.14
        python314Packages.pip  # Python package installer
        rustc                  # Rust compiler
        cargo                  # Rust build tool and package manager
        sqlite                 # Small file-based database
        dotnet-sdk_11          # .NET / C# SDK
        netcoredbg             # .NET debugger (used by Neovim)
        nodejs_26              # JavaScript runtime (and npm)
        gcc                    # C/C++ compiler
        gnumake                # `make` build tool
        openssl                # Encryption library and tools
        typst                  # Document typesetting (a modern LaTeX)
    ];
}
