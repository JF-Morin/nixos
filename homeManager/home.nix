# =============================================================================
# home.nix: the user's own setup (apps, themes, dotfiles), managed by home-manager.
# Applied to every user unless they have their own homeManager/<name>.home.nix.
# =============================================================================
{ config, pkgs, pkgs-unstable, inputs, user, sysConfig, ... }:

{
    #################################################
    # Set username, home directory and version
    #################################################
    home.username = user.username;
    home.homeDirectory = "/home/" + user.username;
    # Home-manager release this setup was first created with. Like
    # system.stateVersion, leave it unchanged even after upgrading.
    # Set per computer in config/systems.nix.
    home.stateVersion = sysConfig.system.stateVersion; # Please read the comment before changing.


    #################################################
    # Import modules
    #################################################
    imports = [
        ./modules/dev       # Programming tools, git, editors
        ./modules/terminal  # Shell, prompt, terminal app
        ./modules/wm        # Hyprland and the Noctalia desktop shell
        ./modules/apps      # Apps with custom settings (Zen browser, Herdr)
    ];

    #################################################
    # Add packages
    #################################################
    # Base packages
    home.packages = with pkgs; [
        # Applications
        obsidian                  # Notes (Markdown)
        vlc                       # Video and music player
        gimp-with-plugins         # Photo editing
        inkscape-with-extensions  # Vector drawing (SVG)
        brave                     # Web browser (Chromium-based)
        discord                   # Chat
        steam                     # Games (also enabled system-wide in configuration.nix)
        libreoffice               # Office suite (documents, spreadsheets, slides)
        kicad                     # Electronics circuit and PCB design
        #firefox
        blender                   # 3D modelling and rendering
        # Zen browser (Firefox-based), the default browser
        inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default

        # Terminal
        yazi # Terminal file eplorer
        lazygit # Git TUI
        #nerdfonts   # Fonts
        font-awesome # Fonts
        bat # Like cat, but better
        fastfetch # System info
        zoxide # Smart 'cd' replacement
        ripgrep-all # Ripgrep, with PDF, doc, zip etc

        # Networking
        tailscale # VPN service (the `tailscale` command; the service is in configuration.nix)
        nmap # Network mapping
        proton-vpn # Proton VPN
        # Remote desktop client. Forced through XWayland: on native Wayland
        # (Hyprland) keystrokes don't reach the remote PC.
        (pkgs.symlinkJoin {
            name = "rustdesk";
            paths = [ rustdesk ];
            nativeBuildInputs = [ pkgs.makeWrapper ];
            postBuild = ''
                wrapProgram $out/bin/rustdesk \
                    --set GDK_BACKEND x11 \
                    --set-default DISPLAY :0
            '';
        })


        # Tools
        flatpak # Install apps from Flathub
        fzf #fuzzy finder
        unzip # Extract .zip files
        gzip # Compress/extract .gz files
        ffmpeg # Image/Video compression, convertion, etc
        btop # Interactive process viewer
        wget # Download files from the command line
        curl # Download files and test web APIs
        glow # Terminal markdown viewer
        imagemagick # Convert and edit images from the command line
        webp-pixbuf-loader # Lets GTK apps show .webp images (e.g. wallpapers)

        # AI tool's
        pkgs-unstable.claude-code # Claude Code (newest version from unstable)

        # Hyprland
        libnotify # for notifications (notify-send)
        pavucontrol # Detailed volume and audio device settings

        # (Noctalia itself is installed system-wide by programs.noctalia in nixos/modules/noctalia.nix)

    ]
        # Packages for "desktop"
        ++ pkgs.lib.optionals (sysConfig.system.name == "desktop")[
            freecad-wayland # 3D CAD modelling
            # 3D printer slicer; renders through Mesa Zink to avoid a blank 3D view on NVIDIA
            (pkgs-unstable.bambu-studio.override { withNvidiaGLWorkaround = true; })
            # `deploy .#laptop`: build the laptop's configuration here and push it to the laptop
            inputs.deploy-rs.packages.${pkgs.stdenv.hostPlatform.system}.default
        ]
        # Packages for "laptop"
        ++ pkgs.lib.optionals (sysConfig.system.name == "laptop")[
            brightnessctl # Screen brightness keys
            bambu-studio # 3D printer slicer (not prebuilt: compiled on the desktop and pushed with deploy-rs)
        ];

    # Automatic garbage collection of home-manager generations: keep last 30 days, run weekly
    nix.gc = {
        automatic = true;
        dates     = "weekly";
        options   = "--delete-older-than 30d";
    };

    # Make Qt apps follow the system theme.
    qt = {
        enable = true;
    };

    # Theme and font for GTK apps (GIMP, pavucontrol, ...).
    gtk = {
        enable = true;
        # No theme for GTK4 apps: they keep their built-in libadwaita look,
        # which adw-gtk3 (below) already copies for GTK3 apps.
        gtk4.theme = null;
        theme = {
            name    = "adw-gtk3";
            package = pkgs.adw-gtk3;
        };
        font = {
            name = "JetBrainsMono Nerd Font Mono";
            size = 12;
        };
    };

    # Delegate GTK color variables entirely to Noctalia's dynamic noctalia.css
    xdg.configFile."gtk-3.0/gtk.css" = {
        force = true;
        text  = ''@import url("noctalia.css");'';
    };
    xdg.configFile."gtk-4.0/gtk.css" = {
        force = true;
        text  = ''@import url("noctalia.css");'';
    };

    # Default apps for opening links and files.
    xdg.mimeApps = {
        enable = true;
        defaultApplications = {
            # Web / Http
            "text/html" = "zen.desktop";
            "x-scheme-handler/http" = "zen.desktop";
            "x-scheme-handler/https" = "zen.desktop";
            "x-scheme-handler/about" = "zen.desktop";
            "x-scheme-handler/unknown" = "zen.desktop";

            # PDFs
            "application/pdf" = "zen.desktop";

            # Image files   
            "image/png" = "zen.desktop";
            "image/jpeg" = "zen.desktop";
            "image/webp" = "zen.desktop";
            "image/gif" = "zen.desktop";
            "image/svg+xml" = "zen.desktop";
            "image/avif" = "zen.desktop";

            # Folders: open in Luciole (Noctalia's file manager, installed in configuration.nix)
            "inode/directory" = "dev.noctalia.luciole.desktop";
        };
    };


    # Home Manager is pretty good at managing dotfiles. The primary way to manage
    # plain files is through 'home.file'.
    home.file = {
        # ".screenrc".source = dotfiles/screenrc;
    };

    # Environment variables for this user (none yet).
    home.sessionVariables = {
        # EDITOR = "emacs";
    };

    # Spotify, themed and extended with Spicetify.
    programs.spicetify = {
        enable = true;
        # Extra pages inside Spotify.
        enabledCustomApps = with inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system}.apps; [
            marketplace   # Browse and install themes/extensions from inside Spotify
            lyricsPlus    # Full-page lyrics
            newReleases   # New releases from artists you follow
        ];
        # Small features added to Spotify.
        enabledExtensions = with inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system}.extensions; [
            shuffle           # Truly random shuffle
            hidePodcasts      # Hide podcasts and audiobooks
            adblock           # Block ads
            fullAppDisplay    # Full-screen "now playing" view
            popupLyrics       # Lyrics in a separate window
            beautifulLyrics   # Animated lyrics view
            lastfm            # Show Last.fm play counts
            trashbin          # Hide songs/artists you never want to hear
            keyboardShortcut  # Vim-style keyboard navigation
            coverAmbience     # Background colour taken from the album cover
            volumePercentage  # Show the volume as a number
        ];
    };

    # Patch herdr-core's claude agent-detection to also match the Nix-wrapped
    # binary name (.claude-wrapped). herdr-core uses the kernel process name
    # for detection, but Nix's makeCWrapper renames the actual binary to
    # .claude-wrapped rather than claude.
    home.activation.fixHerdrClaudeDetection = config.lib.dag.entryAfter ["writeBoundary"] ''
      _claude_toml="$HOME/.local/state/herdr/agent-detection/remote/claude.toml"
      if [ -f "$_claude_toml" ] && ! ${pkgs.gnugrep}/bin/grep -q '".claude-wrapped"' "$_claude_toml"; then
        ${pkgs.gnused}/bin/sed -i 's/^aliases = \[/aliases = [".claude-wrapped", /' "$_claude_toml"
      fi
    '';

    # Let Home Manager install and manage itself.
    programs.home-manager.enable = true;
}
