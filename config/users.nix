# User accounts. A computer only gets the users listed in its `users`
# (config/systems.nix). In home-manager modules each record is available as `user`.

{
    jf = {
        username = "jf";             # Login name, also the home folder (/home/jf)
        description = "JF";          # Full name shown on the login screen
        isNormalUser = true;         # A real person (not a system service account)
        isAdmin = true;              # Adds the "wheel" (sudo) and "docker" groups
        email = "jfmorincamo@gmail.com"; # Used for git commits
        theme = "";                  # Not used yet
        wm = "hyprland";             # Not used yet (Hyprland is always enabled)
        defaultShell = "zsh";        # Login shell
        term = "ghostty";            # Not used yet (set in hyprland.nix)
        editor = "neovim";           # Not used yet (set in neovim.nix)
    };
}
