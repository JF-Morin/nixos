# Login screen: Noctalia Greeter, matching the Noctalia desktop theme.
# Uses the module that ships with nixpkgs (services.displayManager.noctalia-greeter).
{ pkgs, sysConfig, ... }:

let
  # First user of this computer; their theme is copied to the login screen.
  primaryUser = (builtins.head sysConfig.users).username;
in
{
  services.displayManager.noctalia-greeter = {
    enable  = true;

    # Mouse cursor on the login screen.
    cursorTheme = {
      package = pkgs.adwaita-icon-theme;
      name    = "Adwaita";
    };

    settings = {
      cursor.size = 24;
      # Keyboard layout for typing the password.
      keyboard.layout = "us";
      # Session selected at startup (Hyprland can still be picked from the list).
      session.default = "Umbriel";
    };

    # Users allowed to copy their wallpaper/colours to the login screen
    # without a password (`noctalia msg greeter-sync`, see noctalia.nix).
    passwordlessSyncUsers = [ primaryUser ];
  };
}
