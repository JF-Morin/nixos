# Umbriel: the Wayland compositor (window manager) from the Noctalia project.
# Writes ~/.config/umbriel/config.toml from the Nix settings below.
# Reference: https://docs.noctalia.dev/umbriel/
#
# Umbriel reloads the file by itself when it changes (after a rebuild).
# Check it with:  umbriel config validate
# Keybinds are written once below (keybindSections), with a description for each:
# Nix turns them into Umbriel's keybinds and into the "Desktop" tab of the
# Noctalia keybinds panel (Super+Shift+/, see keybinds-panel.nix).
{ config, pkgs, lib, ... }:

let

    tomlFormat = pkgs.formats.toml { };

    ################
    ### KEYBINDS ###
    ################
    # "Mod" = Super. These replace all of Umbriel's default keybinds.
    # Each section is a card in the keybinds panel. Each entry:
    #   keys   = key combos that do the same thing ("Mod+H" or "Mod+Left")
    #   action = the Umbriel action they run
    #   desc   = what the panel shows; icon = optional Tabler icon name
    #   once   = fire once per press (no key repeat while held)
    #   locked = also works on the lock screen (media and brightness keys)
    #   repeat / cooldown_ms = passed to Umbriel as is
    # Entries without `action` are built into Umbriel (mouse, touchpad): they are
    # only shown in the panel, using `show` (the keycaps to draw).
    # `binds` adds raw Umbriel keybinds that one panel row stands for (e.g. 1..0).
    keybindSections = [
        { title = "Launch"; icon = "rocket"; binds = [
            { keys = [ "Mod+Space" ];  action = "spawn noctalia msg panel-toggle launcher";       desc = "Launcher";        icon = "search";      once = true; }
            { keys = [ "Mod+T" ];      action = "spawn ghostty";                                   desc = "Terminal";        icon = "terminal-2";  once = true; }
            { keys = [ "Mod+B" ];      action = "spawn zen";                                       desc = "Browser";         icon = "world";       once = true; }
            { keys = [ "Mod+E" ];      action = "spawn luciole";                                   desc = "File manager";    icon = "folder";      once = true; }
            { keys = [ "Mod+Y" ];      action = "spawn ghostty -e yazi";                           desc = "Yazi (terminal file manager)"; icon = "files"; once = true; }
            { keys = [ "Mod+R" ];      action = "spawn herdr-app";                                 desc = "Herdr";           icon = "chart-bar";   once = true; }
            { keys = [ "Mod+C" ];      action = "spawn noctalia msg panel-toggle control-center"; desc = "Control center";  icon = "settings";    once = true; }
            { keys = [ "Mod+A" ];      action = "spawn switch-audio-sink && noctalia msg panel-toggle jf/audio-switcher:panel";
                                       desc = "Audio output";    icon = "volume";      once = true; }
            { keys = [ "Mod+N" ];      action = "spawn wifi-qr camera";                            desc = "Join Wi-Fi from QR code (camera)";    icon = "qrcode"; once = true; }
            { keys = [ "Mod+Shift+N" ]; action = "spawn wifi-qr clip";                             desc = "Join Wi-Fi from QR code (clipboard)"; icon = "qrcode"; once = true; }
            { keys = [ "Mod+Escape" ]; action = "spawn noctalia msg panel-toggle session";        desc = "Session menu";    icon = "power";       once = true; }
            { keys = [ "Ctrl+Alt+L" ]; action = "spawn noctalia msg session lock";                desc = "Lock screen";     icon = "lock";        once = true; }
            { keys = [ "Mod+Shift+slash" ]; action = "spawn noctalia msg panel-toggle jf/keybinds:panel"; desc = "This keybinds panel"; icon = "keyboard"; once = true; }
        ]; }

        { title = "Navigate"; icon = "arrows-move"; binds = [
            { keys = [ "Mod+H" "Mod+Left" ];  action = "window-focus-left";  desc = "Window on the left"; }
            { keys = [ "Mod+L" "Mod+Right" ]; action = "window-focus-right"; desc = "Window on the right"; }
            { keys = [ "Mod+K" "Mod+Up" ];    action = "workspace-previous"; desc = "Previous workspace"; }
            { keys = [ "Mod+J" "Mod+Down" ];  action = "workspace-next";     desc = "Next workspace"; }
            { show = [ [ "Super" "1 … 0" ] ]; desc = "Go to workspace 1 … 10";
              binds = workspaceBinds "Mod" "workspace-switch"; }
            { keys = [ "Mod+WheelUp" "Mod+WheelDown" ]; desc = "Previous / next workspace";
              binds = {
                  "Mod+WheelUp"   = { action = "workspace-previous"; cooldown_ms = 150; };
                  "Mod+WheelDown" = { action = "workspace-next";     cooldown_ms = 150; };
              }; }
            { keys = [ "Mod+S" ]; action = "scratchpad-toggle"; desc = "Show / hide the scratchpad"; once = true; }
        ]; }

        { title = "Move windows"; icon = "arrows-exchange"; binds = [
            { keys = [ "Mod+Q" ];                      action = "window-close";                      desc = "Close window"; icon = "x"; once = true; }
            { keys = [ "Mod+Shift+H" "Mod+Shift+Left" ];  action = "column-move-left";               desc = "Move window left"; }
            { keys = [ "Mod+Shift+L" "Mod+Shift+Right" ]; action = "column-move-right";              desc = "Move window right"; }
            { keys = [ "Mod+Shift+K" "Mod+Shift+Up" ];    action = "window-move-to-workspace-previous"; desc = "Move window to previous workspace"; }
            { keys = [ "Mod+Shift+J" "Mod+Shift+Down" ];  action = "window-move-to-workspace-next";  desc = "Move window to next workspace"; }
            { show = [ [ "Super" "Shift" "1 … 0" ] ]; desc = "Move window to workspace 1 … 10";
              binds = workspaceBinds "Mod+Shift" "window-move-to-workspace"; }
            { keys = [ "Mod+Shift+S" ];                action = "window-move-to-scratchpad";         desc = "Move window to the scratchpad"; once = true; }
            # Moving a window up/down inside its column (stacked windows).
            { keys = [ "Mod+Shift+Alt+K" "Mod+Shift+Alt+Up" ];   action = "window-move-up";   desc = "Move window up in its column"; }
            { keys = [ "Mod+Shift+Alt+J" "Mod+Shift+Alt+Down" ]; action = "window-move-down"; desc = "Move window down in its column"; }
        ]; }

        { title = "Focus (this workspace only)"; icon = "focus-2"; binds = [
            { keys = [ "Mod+Ctrl+H" "Mod+Ctrl+Left" ];  action = "window-focus-left";  desc = "Focus left"; }
            { keys = [ "Mod+Ctrl+L" "Mod+Ctrl+Right" ]; action = "window-focus-right"; desc = "Focus right"; }
            { keys = [ "Mod+Ctrl+K" "Mod+Ctrl+Up" ];    action = "window-focus-up";    desc = "Focus up (in the column)"; }
            { keys = [ "Mod+Ctrl+J" "Mod+Ctrl+Down" ];  action = "window-focus-down";  desc = "Focus down (in the column)"; }
        ]; }

        # Width = the column, height = the window inside its column.
        { title = "Resize"; icon = "arrows-diagonal"; binds = [
            { keys = [ "Mod+F" ];       action = "window-toggle-maximize";           desc = "Full width on / off";  once = true; }
            { keys = [ "Mod+W" ];       action = "window-cycle-primary-extent";      desc = "Width: ⅓ → ½ → ⅔ → full";      once = true; }
            { keys = [ "Mod+Shift+W" ]; action = "window-cycle-primary-extent-back"; desc = "Width: full → ⅔ → ½ → ⅓";      once = true; }
            { keys = [ "Mod+Shift+F" ]; action = "window-toggle-fullscreen";         desc = "Fullscreen on / off (covers the bar)"; once = true; }
            { keys = [ "Mod+Alt+H" "Mod+Alt+Left" ];  action = "window-modify-primary-extent -0.02";   desc = "Narrower column"; }
            { keys = [ "Mod+Alt+L" "Mod+Alt+Right" ]; action = "window-modify-primary-extent +0.02";   desc = "Wider column"; }
            { keys = [ "Mod+Alt+K" "Mod+Alt+Up" ];    action = "window-modify-secondary-extent -0.02"; desc = "Shorter window"; }
            { keys = [ "Mod+Alt+J" "Mod+Alt+Down" ];  action = "window-modify-secondary-extent +0.02"; desc = "Taller window"; }
        ]; }

        { title = "Screenshots"; icon = "camera"; binds = [
            { keys = [ "Print" ];       action = "spawn noctalia msg screenshot-region";     desc = "Region screenshot";     once = true; }
            { keys = [ "Shift+Print" ]; action = "spawn noctalia msg screenshot-fullscreen"; desc = "Fullscreen screenshot"; once = true; }
            { keys = [ "Ctrl+Print" ];  action = "spawn noctalia msg screenshot-annotate";   desc = "Annotate screenshot";   once = true; }
        ]; }

        # Hardware keys also work on the lock screen (like Hyprland bindl/bindel).
        { title = "Media & hardware"; icon = "music"; binds = [
            { keys = [ "XF86AudioRaiseVolume" "XF86AudioLowerVolume" ]; desc = "Volume +/- 5%"; icon = "volume";
              binds = {
                  "XF86AudioRaiseVolume" = lockedKey true "spawn wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+";
                  "XF86AudioLowerVolume" = lockedKey true "spawn wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";
              }; }
            { keys = [ "XF86AudioMute" ];    action = "spawn wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";   desc = "Mute sound";      locked = true; }
            { keys = [ "XF86AudioMicMute" ]; action = "spawn wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"; desc = "Mute microphone"; locked = true; }
            { keys = [ "XF86AudioPlay" "XF86AudioPause" ]; action = "spawn noctalia msg media toggle"; desc = "Play / pause"; locked = true; }
            { keys = [ "XF86AudioNext" ];    action = "spawn noctalia msg media next";     desc = "Next track";     locked = true; }
            { keys = [ "XF86AudioPrev" ];    action = "spawn noctalia msg media previous"; desc = "Previous track"; locked = true; }
            { keys = [ "XF86MonBrightnessUp" "XF86MonBrightnessDown" ]; desc = "Brightness +/- 10%"; icon = "sun";
              binds = {
                  "XF86MonBrightnessUp"   = lockedKey true "spawn brightnessctl s 10%+";
                  "XF86MonBrightnessDown" = lockedKey true "spawn brightnessctl s 10%-";
              }; }
        ]; }

        # Built into Umbriel: shown in the panel only.
        { title = "Mouse"; icon = "mouse"; binds = [
            { show = [ [ "Super" "Left drag" ] ];  desc = "Move window"; }
            { show = [ [ "Super" "Right drag" ] ]; desc = "Resize window"; }
        ]; }
        { title = "Touchpad"; icon = "hand-finger"; binds = [
            { show = [ [ "3 fingers ↑ ↓" ] ]; desc = "Switch workspace"; }
            { show = [ [ "3 fingers ← →" ] ]; desc = "Scroll through the windows"; }
            { show = [ [ "4 fingers" ] ];     desc = "Workspace overview"; }
        ]; }
    ];

    # Hardware keys (volume, media, brightness) that also work on the lock screen.
    # `repeat` = keep stepping while the key is held.
    lockedKey = repeat: action: { inherit action repeat; allow_when_locked = true; };

    # Workspace keys 1..9 and 0 (= workspace 10), generated instead of written 10 times.
    workspaceBinds = mods: action: lib.listToAttrs (map (n: {
        name  = "${mods}+${toString (lib.mod n 10)}";
        value = "${action} ${toString n}";
    }) (lib.range 1 10));

    # One entry → its Umbriel keybind value (a plain action, or a table with options).
    bindValue = e:
        if e.locked or false then lockedKey (e.repeat or false) e.action
        else let opts = lib.optionalAttrs (e.once or false) { repeat = false; }
                     // lib.optionalAttrs (e ? cooldown_ms) { inherit (e) cooldown_ms; };
             in if opts == { } then e.action else { inherit (e) action; } // opts;

    entries = lib.concatMap (s: s.binds) keybindSections;
    entryBinds = e: (e.binds or { })
        // lib.optionalAttrs (e ? action) (lib.genAttrs e.keys (_: bindValue e));

    # Every key may only be bound once: a typo here would silently replace a bind.
    allKeys = lib.concatMap (e: lib.attrNames (entryBinds e)) entries;
    duplicateKeys = lib.filter (k: lib.count (x: x == k) allKeys > 1) (lib.unique allKeys);

    keybinds =
        assert lib.assertMsg (duplicateKeys == [ ])
            "umbriel.nix: keys bound more than once: ${lib.concatStringsSep ", " duplicateKeys}";
        lib.foldl' (acc: e: acc // entryBinds e) { } entries;

    # Keycap labels for the panel: "Mod+Shift+Left" → [ "Super" "Shift" "←" ].
    keyNames = {
        Mod = "Super"; Left = "←"; Right = "→"; Up = "↑"; Down = "↓"; slash = "/"; Escape = "Esc";
        WheelUp = "Wheel ↑"; WheelDown = "Wheel ↓";
        XF86AudioRaiseVolume = "Volume Up"; XF86AudioLowerVolume = "Volume Down";
        XF86AudioMute = "Mute"; XF86AudioMicMute = "Mic Mute";
        XF86AudioPlay = "Play"; XF86AudioPause = "Pause"; XF86AudioNext = "Next"; XF86AudioPrev = "Prev";
        XF86MonBrightnessUp = "Brightness Up"; XF86MonBrightnessDown = "Brightness Down";
    };
    keycaps = combo: map (k: keyNames.${k} or k) (lib.splitString "+" combo);

    # The "Desktop" tab of the keybinds panel.
    panelData = {
        name = "Desktop";
        icon = "device-desktop";
        sections = map (s: {
            inherit (s) title icon;
            binds = map (e: {
                inherit (e) desc;
                icon = e.icon or "";
                keys = e.show or (map keycaps e.keys);
            }) s.binds;
        }) keybindSections;
    };

    settings = {

        ##################
        ### INCLUDES   ###
        ##################
        # Colours generated by Noctalia (borders, tab bars, overview) to match the theme.
        # Enable it in Noctalia: Settings → Templates → Compositors → Umbriel.
        # Optional: Umbriel ignores it while it doesn't exist.
        include.optional.files = [ "${config.xdg.configHome}/umbriel/noctalia.toml" ];

        ###############
        ### GENERAL ###
        ###############
        general = {
            # Nothing to autostart: Noctalia runs as a systemd service
            # (modules/nixos/desktop/noctalia.nix), and the colour templates/login screen are
            # synced by the noctalia-theme-sync service (noctalia.nix).
            # Don't pop up Umbriel's own cheat sheet at every login (you use yours).
            show_cheatsheet = false;
        };

        # Variables for apps started in this session.
        environment = {
            XCURSOR_SIZE = "12";
        };

        ###############
        ### OUTPUTS ###
        ###############
        # Monitors. Names and modes: `umbriel outputs`.
        # One entry per screen in my.monitors (set in hosts/<name>/home.nix).
        # vrr is left at Umbriel's default ("disabled").
        output = lib.listToAttrs (map (m: {
            name = m.name;
            value = { mode = m.mode; }
                // lib.optionalAttrs (m.bitDepth != null) { bit_depth = m.bitDepth; };
        }) config.my.monitors);

        ##################
        ### APPEARANCE ###
        ##################
        appearance = {
            border_width = 0;     # No borders (like Hyprland: border_size = 0)
            corner_radius = 10;   # Rounded corners
            # Strong blur, like Hyprland (size 10, 3 passes).
            blur = {
                enabled = true;
                radius = 10;
                passes = 3;
            };
            # Soft dark shadow behind windows.
            shadow = {
                enabled = true;
                softness = 4;
                offset_x = 0;
                offset_y = 0;
            };
        };

        colors.shadow = "#1A1A1AEE";

        ##############
        ### LAYOUT ###
        ##############
        layout = {
            # Scrolling: windows are columns in a strip you scroll through (like niri).
            mode = "scrolling";
            # 8 px between windows and around the screen edges.
            gap = 8;
            # Preset column widths (third, half, two-thirds, full),
            # cycled by Super+W / Super+Shift+W.
            extent_presets = [ 0.333 0.5 0.667 1.0 ];
            # New windows fill the screen width (small tools float instead, see
            # window rules). Super+W makes one narrower to fit others beside it.
            scrolling.default_extent_fraction = 1.0;
        };

        #############
        ### INPUT ###
        #############
        input = {
            keyboard.layout = "us";
            # Hovering a window focuses it (like Hyprland follow_mouse = 1).
            focus.follows_mouse = "sloppy";
            touchpad.natural_scroll = true;
            # The NVIDIA driver can make the hardware cursor invisible (my.nvidia).
            cursor = { size = 12; } // lib.optionalAttrs config.my.nvidia { hardware_cursor = false; };
        };

        ####################
        ### WINDOW RULES ###
        ####################
        # Rules combine in order; later ones win.
        window_rule = [
            # Blur behind every (see-through) window.
            { blur = true; }
            # Unfocused windows are 80% opaque, the focused one solid.
            { match.is_focused = false; opacity = 0.7; }
            { match.is_focused = true;  opacity = 1.0; }
            # Noctalia's settings window and screen-share picker open floating.
            {
                match.app_id = "^dev.noctalia.Noctalia$";
                default_floating = true;
                default_floating_size_px = { width = 1020; height = 900; };
            }
            {
                match.app_id = "^dev.noctalia.UmbrielSharePicker$";
                default_floating = true;
                default_floating_size_px = { width = 800; height = 600; };
            }
            # Small tool windows pop up floating and centred, like dialogs.
            {
                match.app_id = [
                    "^org.pulseaudio.pavucontrol$"       # Volume control
                    "^nvidia-settings$"                  # NVIDIA Settings
                    "^org.kicad.pcbcalculator$"          # KiCad calculator tools
                    "^org.kicad.bitmap2component$"       # KiCad image converter
                ];
                default_floating = true;
                default_floating_size_px = { width = 1000; height = 700; };
            }
            {
                # Proton VPN (its window name depends on how it is started).
                match.app_id = [ "^proton.vpn.app.gtk$" "^.protonvpn-app-wrapped$" ];
                default_floating = true;
                default_floating_size_px = { width = 450; height = 750; };
            }
            # Picture-in-picture videos float in the bottom-right corner.
            {
                match.title = "^(Picture-in-Picture|Picture in picture)$";
                default_floating = true;
                default_position = { x = 20; y = 20; anchor = "bottom_right"; };
            }
        ];

        # Blur behind Noctalia's bar, panels, notifications and OSD (recommended by Noctalia).
        layer_rule = [
            {
                match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd)$";
                blur = true;
                blur_ignore_alpha = 0.6;
                blur_optimized = false;
            }
        ];

        # Built from keybindSections above.
        inherit keybinds;
    };
in
{
    # Umbriel itself is installed system-wide (programs.umbriel in modules/nixos/desktop/sessions.nix).
    xdg.configFile."umbriel/config.toml".source = tomlFormat.generate "umbriel-config.toml" settings;

    # The "Desktop" tab of the keybinds panel (Super+Shift+/, keybinds-panel.nix).
    home.file.".local/share/noctalia/plugins/keybinds/data/desktop.json".text = builtins.toJSON panelData;
}
