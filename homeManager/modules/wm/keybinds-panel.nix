# Keybinds panel: a Noctalia plugin (jf/keybinds) that shows the keyboard shortcuts of
# the desktop and your apps, one tab per app, with a search box (Super+Shift+/).
#
# Where each tab comes from:
#   Desktop  umbriel.nix (keybindSections): the same list that sets Umbriel's keybinds
#   Neovim   read from Neovim itself (shortcuts that have a description)  ┐ each time the
#   Ghostty  `ghostty +list-keybinds` (built-in and yours)                 ├ panel opens,
#   Herdr    ~/.config/herdr-app/keys.json                                ┘ by keybinds-collect
#   Yazi     Yazi's built-in keymap, read from its source code at build time
#   Zen      written by hand below (Zen only stores the shortcuts you changed)
#
# Files: noctalia-plugins/keybinds/ (panel.luau = the panel, keybinds.py = the readers).
# The plugin is turned on in noctalia.nix (plugins.toml).
{ config, pkgs, lib, ... }:

let
    dir = ".local/share/noctalia/plugins/keybinds";
    src = ./noctalia-plugins/keybinds;

    # Runs keybinds.py with the same programs you have (nvim, ghostty), since the
    # Noctalia service may start it with a shorter PATH than your terminal.
    collect = pkgs.writeShellScript "keybinds-collect" ''
        export PATH="$HOME/.nix-profile/bin:/etc/profiles/per-user/$USER/bin:/run/current-system/sw/bin:$PATH"
        exec ${pkgs.python3}/bin/python3 ${src}/keybinds.py "$@"
    '';

    # Yazi's default keymap → yazi.json, using the source of the Yazi you have installed.
    yaziKeymap = "${pkgs.yazi-unwrapped.srcs.code_src}/yazi-config/preset/keymap-default.toml";
    yaziJson = pkgs.runCommand "keybinds-yazi.json" { } ''
        ${pkgs.python3}/bin/python3 ${src}/keybinds.py yazi ${yaziKeymap} $out
    '';

    # Zen: the standard Firefox shortcuts (Zen is built on Firefox), Linux versions.
    # (k [ "Ctrl+T" ] "New tab") = one row; "Ctrl++" is Ctrl and the + key.
    keycaps = combo: if lib.hasSuffix "++" combo
        then lib.splitString "+" (lib.removeSuffix "++" combo) ++ [ "+" ]
        else lib.splitString "+" combo;
    k = keys: desc: { inherit desc; keys = map keycaps keys; };
    zen = {
        name = "Zen";
        icon = "world";
        sections = [
            { title = "Tabs"; icon = "app-window"; binds = [
                (k [ "Ctrl+T" ] "New tab")
                (k [ "Ctrl+W" ] "Close tab")
                (k [ "Ctrl+Shift+T" ] "Reopen closed tab")
                (k [ "Ctrl+Tab" "Ctrl+PgDn" ] "Next tab")
                (k [ "Ctrl+Shift+Tab" "Ctrl+PgUp" ] "Previous tab")
                (k [ "Ctrl+1 … 8" ] "Go to tab N")
                (k [ "Ctrl+9" ] "Last tab")
            ]; }
            { title = "Page"; icon = "file"; binds = [
                (k [ "Ctrl+L" ] "Address bar")
                (k [ "Ctrl+F" ] "Find in page")
                (k [ "Ctrl+R" "F5" ] "Reload")
                (k [ "Ctrl+Shift+R" ] "Reload without cache")
                (k [ "Alt+←" ] "Back")
                (k [ "Alt+→" ] "Forward")
                (k [ "Ctrl++" "Ctrl+-" ] "Zoom in / out")
                (k [ "Ctrl+0" ] "Reset zoom")
                (k [ "F11" ] "Full screen")
            ]; }
            { title = "Windows & tools"; icon = "tools"; binds = [
                (k [ "Ctrl+N" ] "New window")
                (k [ "Ctrl+Shift+P" ] "New private window")
                (k [ "Ctrl+D" ] "Bookmark this page")
                (k [ "Ctrl+Shift+O" ] "All bookmarks")
                (k [ "Ctrl+H" ] "History")
                (k [ "Ctrl+Shift+Y" ] "Downloads")
                (k [ "Ctrl+Shift+A" ] "Add-ons")
                (k [ "Ctrl+Shift+I" ] "Developer tools")
                (k [ "Ctrl+U" ] "Page source")
            ]; }
        ];
    };
in
{
    home.file = {
        "${dir}/plugin.toml".source = "${src}/plugin.toml";
        "${dir}/panel.luau".source = "${src}/panel.luau";
        "${dir}/keybinds-collect".source = collect;
        "${dir}/data/yazi.json".source = yaziJson;
        "${dir}/data/zen.json".text = builtins.toJSON zen;
        # data/desktop.json is written by umbriel.nix.
    };
}
