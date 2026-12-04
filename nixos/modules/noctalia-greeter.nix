# Login screen: Noctalia Greeter, matching the Noctalia desktop theme.
{ pkgs, inputs, sysConfig, ... }:

let
  # First user of this computer; their theme is copied to the login screen.
  primaryUser = (builtins.head sysConfig.users).username;
in
{
  services.displayManager.noctalia-greeter = {
    enable  = true;
    # The greeter program, from the noctalia-greeter flake input.
    package = inputs.noctalia-greeter.packages.${pkgs.stdenv.hostPlatform.system}.default;

    settings = {
      # Mouse cursor on the login screen.
      cursor = {
        path = pkgs.adwaita-icon-theme;
        theme = "Adwaita";
        size  = 24;
      };
      # Keyboard layout for typing the password.
      keyboard.layout = "us";
    };

    # Users allowed to copy their wallpaper/colours to the login screen
    # without a password (`noctalia msg greeter-sync`, see noctalia.nix).
    passwordless-sync-users = [ primaryUser ];
  };
}
