# =============================================================================
# common.nix: system settings shared by every computer.
# Computer-specific parts are in hosts/<name>/ (hardware, GPU, power).
# =============================================================================
{ config, pkgs, sysConfig, ... }:

{
    #####################################################
    # Create users from the settings.users
    #####################################################
    # Zsh must be enabled system-wide to be used as a login shell.
    programs.zsh.enable = true;
    # Shell for any user that doesn't choose one.
    users.defaultUserShell = pkgs.zsh;
    # Create one account per user listed for this computer (config/users.nix).
    users.users = builtins.listToAttrs (map (user: {
        name = user.username;
        value = {
            isNormalUser = user.isNormalUser;
            description = user.description;
            # Groups give permissions: "networkmanager" to change Wi-Fi,
            # "wheel" to use sudo, "docker" to run Docker without sudo.
            extraGroups = [ "networkmanager" ] ++ (if user.isAdmin then [ "wheel" "docker" ] else []);
            shell = pkgs.${user.defaultShell};
        };
    }) sysConfig.users);


    #####################################################
    # Create SMB shares for all users
    #####################################################
    # Samba: Windows-style file sharing (SMB). Also lets this computer share folders.
    services.samba.enable = true;

    # Create all necessary parent folder (nasty) and secrets
    # tmpfiles rules create folders at boot ("d" = directory, mode, owner, group).
    systemd.tmpfiles.rules = [] ++ (builtins.concatMap (user: [
        # Create the secrets file
        #"f+ /etc/nixos/smb-secrets-${user.username} 0600 root root - username=SMB_USERNAME\\npassword=SMB_PASSWORD"
        # Folder for the NAS login files (created by hand, not stored in git):
        # /etc/nixos/smb-secrets/smb-secrets-<user> containing username=... and password=...
        "d /etc/nixos/smb-secrets 0755 root root"

        # Create parent folder for shares in NASTY
        "d /home/${user.username}/nasty 0755 ${user.username} users -"
        
    ] ++ (map (share: 
            # Create a dedicated local folder for every share in the descriptions
            "d /home/${user.username}/nasty/${share.name} 0755 ${user.username} users -"
        ) sysConfig.shares)
    ) sysConfig.users);

    # Create all mount folders with the user's credentials
    # One network drive per user and share: //<address>/<share> appears at ~/nasty/<share>.
    # Shares also connect in the background when the network comes up (services/nas-mount.nix).
    fileSystems = builtins.listToAttrs (builtins.concatMap (user:
        map (share:{
            name = "/home/${user.username}/nasty/${share.name}";
            value = {
                device = "//${share.address}/${share.name}";
                fsType = "cifs";                       # cifs = the Linux SMB client
                options = [
                    # File with the NAS username and password.
                    "credentials=/etc/nixos/smb-secrets/smb-secrets-${user.username}"
                    # Connect when the folder is first opened, not during boot,
                    # so a missing NAS never slows the boot down.
                    "x-systemd.automount"
                    "noauto"
                    # It's a network drive: wait for the network before connecting.
                    "_netdev"
                    "x-systemd.requires=network-online.target"
                    "x-systemd.after=network-online.target"
                    # Give up after 30 seconds if the NAS doesn't answer.
                    "x-systemd.mount-timeout=30"
                    # Show every file as owned by this user and the "users" group.
                    "uid=${user.username}"
                    "gid=users"
                    "forceuid"
                    "forcegid"
                    # Permissions shown for files and folders (rwxr-xr-x).
                    "file_mode=0755"
                    "dir_mode=0755"
                    # Handle accented file names correctly.
                    "iocharset=utf8"
                    # SMB protocol version 3.0.
                    "vers=3.0"
                ];
            };
        }) sysConfig.shares
    ) sysConfig.users);


    # dconf: settings database used by GTK/GNOME apps (themes, app preferences).
    programs.dconf.enable = true;
    # Polkit: lets normal apps ask for admin rights (e.g. mounting, power off, login-screen sync).
    security.polkit.enable = true;
    # D-Bus: the message bus apps and services use to talk to each other.
    services.dbus.enable = true;


    ########################################
    # Boot
    ########################################
    # Bootloader.
    # systemd-boot: the simple UEFI boot menu that lists system versions.
    boot.loader.systemd-boot.enable = true;
    boot.loader.systemd-boot.configurationLimit = 3; # Boot menu entries to keep
    # Allow NixOS to register itself in the computer's UEFI boot list.
    boot.loader.efi.canTouchEfiVariables = true;


    ########################################
    # Network
    ########################################
    networking.hostName = "JF-"+"${sysConfig.system.name}"; # Define your hostname.
    #networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.
    # Enable networking
    # NetworkManager handles Wi-Fi and Ethernet (also used by the Noctalia network menu).
    networking.networkmanager.enable = true;
    # Do not hold up the boot until the network is connected (shares: see services/nas-mount.nix)
    systemd.services.NetworkManager-wait-online.enable = false;

    # Avahi: finds devices on the local network by name (e.g. printers, "nas.local").
    services.avahi = {
        enable = true;
        nssmdns4 = true;        # Resolve *.local names
        openFirewall = true;    # Allow its discovery traffic through the firewall
    };

    # Configure network proxy if necessary
    # networking.proxy.default = "http://user:password@proxy:port/";
    # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";


    ########################################
    # Nix and software
    ########################################
    # Docker: runs apps in containers (starts at boot).
    virtualisation.docker.enable = true;

    # Enable flakes
    # Turn on the `nix` command and flakes (this config is a flake).
    nix.settings.experimental-features = [ "nix-command" "flakes" ];

    # Automatic garbage collection: keep last 30 days, run weekly
    # Deletes system versions older than 30 days and the files only they used.
    nix.gc = {
        automatic = true;
        dates     = "weekly";
        options   = "--delete-older-than 30d";
    };

    # Deduplicate identical files in the store
    # Saves disk space by storing identical files only once.
    nix.settings.auto-optimise-store = true;

    # Limit how much Nix compiles at once. By default it runs one build per CPU
    # thread, each using every thread, which can run out of memory on big C++
    # programs (Bambu Studio filled 31 GB RAM + 34 GB swap and was killed).
    nix.settings.max-jobs = 4;   # Packages built at the same time
    nix.settings.cores = 8;      # CPU threads each package build may use


    # Luciole: Noctalia's file manager (tabs, split view, previews).
    # Trash and network folders use GVfs (services.gvfs, enabled below).
    programs.luciole.enable = true;

    # Flatpak
    # Lets you install sandboxed apps from Flathub (`flatpak install ...`).
    services.flatpak.enable = true;

    # AppImage
    # Lets downloaded .AppImage files run directly, like on other Linux distributions.
    programs.appimage = {
        enable = true;
        binfmt = true;  # Run them by double-click or ./file.AppImage
    };

    # Enable CUPS to print documents.
    services.printing.enable = true;

    
    ########################################
    # Window managers (desktop sessions)
    ########################################
    # Umbriel: the default window manager (from the Noctalia project).
    # Installs it, adds it to the login screen and sets up its screen-sharing portal.
    # Its look and shortcuts are in modules/home/desktop/umbriel.nix.
    programs.umbriel.enable = true;

    # Hyprland: the previous window manager, kept as a backup session that can be
    # picked on the login screen. Its settings are in modules/home/desktop/hyprland.nix.
    programs.hyprland = {
        enable = true;
        withUWSM = true;         # Start it through UWSM, which manages the session's services
        xwayland.enable = true;  # Run older X11 apps inside Wayland
    };

    # Fonts installed for every user.
    fonts.packages = with pkgs; [
        nerd-fonts.jetbrains-mono  # Main font, includes icons for the terminal and bar
        font-awesome               # Icon font
        mona-sans                  # GitHub's interface font (Herdr's panels)
    ];


    environment =  {
        # Programs installed for every user.
        systemPackages = [
            pkgs.cifs-utils  # Tools needed to connect SMB (NAS) shares
        ];    

        # Variables set for every user session.
        sessionVariables = {

            # Disables hardware-rendered mouse cursors. 
            # Fixes the common issue on Wayland where the mouse cursor becomes completely invisible on NVIDIA GPUs.
            WLR_NO_HARDWARE_CURSORS = "1";

            # Forces Electron and Chromium-based apps (like VS Code, Discord, and Chrome) to use Wayland natively.
            NIXOS_OZONE_WL = "1"; 

            # Forces Firefox to use Wayland natively instead of running through XWayland.
            MOZ_ENABLE_WAYLAND = "1";
        };
    };

    # Portals: let apps open file pickers, share the screen, etc. in a way
    # that works on Wayland and inside sandboxes (Flatpak).
    xdg.portal = {
        enable = true;
        extraPortals = [
            pkgs.xdg-desktop-portal-hyprland  # Screen sharing and screenshots in Hyprland
            pkgs.xdg-desktop-portal-gtk       # File pickers and other dialogs
        ];
        # (Luciole's file-picker portal comes with programs.luciole below.)
        config = {
            # Any other session: GTK for everything, Luciole as the file picker.
            common = {
                default = [ "gtk" ];
                "org.freedesktop.impl.portal.FileChooser" = [ "luciole" "gtk" ];
            };
            # In Umbriel: its own portal (screen sharing, screenshots, shortcuts) first,
            # GTK for the rest, Luciole as the "Open/Save file" window.
            umbriel = {
                default = [ "umbriel" "gtk" ];
                "org.freedesktop.impl.portal.FileChooser" = [ "luciole" "gtk" ];
            };
            # In Hyprland: use the Hyprland portal first, GTK for the rest.
            hyprland = {
                default = [ "hyprland" "gtk" ];
                # "Inhibit" stops the screen from sleeping (e.g. during videos).
                "org.freedesktop.impl.portal.Inhibit" = ["hyprland"];
                "org.freedesktop.impl.portal.FileChooser" = [ "luciole" "gtk" ];
            };
        };
    };


    ########################################
    # Gaming and devices
    ########################################
    # Steam, with the system settings it needs (32-bit libraries, controllers, firewall).
    programs.steam.enable = true;
    #programs.steam.gamescopeSession = true;

    # GameMode: temporarily boosts performance while a game runs.
    programs.gamemode.enable = true;

    # Space mouse
    # Driver for 3Dconnexion 3D mice (used in CAD apps like FreeCAD and Blender).
    hardware.spacenavd.enable = true;


    ########################################
    # Remote access and services
    ########################################
    # Enable the OpenSSH daemon.
    # Lets you log in to this computer from another one with `ssh`.
    services.openssh.enable = true;

    # Enable SMB service
    # GVfs: lets file managers (Luciole) browse network shares, phones and trash.
    services.gvfs.enable = true;
    # Tailscale: private VPN that connects your devices from anywhere.
    services.tailscale.enable = true;

    # This value determines the NixOS release from which the default
    # settings for stateful data, like file locations and database versions
    # on your system were taken. It‘s perfectly fine and recommended to leave
    # this value at the release version of the first install of this system.
    # Before changing this value read the documentation for this option
    # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
    # Set per computer in config/systems.nix.
    system.stateVersion = sysConfig.system.stateVersion; # Did you read the comment?

}
