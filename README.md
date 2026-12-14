# JF's NixOS configuration

One flake for two computers, **desktop** (NVIDIA) and **laptop** (Intel). It
covers the system (NixOS) and the user's setup (home-manager), with Umbriel as
the window manager, Hyprland as a backup session and Noctalia as the desktop shell.

## Folder map

```
flake.nix                 Inputs (nixpkgs, home-manager, ...) and outputs: one system per
                          computer, overlays, packages, deploy targets
lib/mkHost.nix            Builds one computer: shared modules + hosts/<name> + home-manager

config/                   Plain data, no NixOS options
  systems.nix             The computers: name, CPU, locale, users, deployHost
  users.nix               The user accounts
  shares.nix              NAS (SMB) shares mounted in ~/nasty
  ssh/                    Public keys allowed to deploy (services/deploy.nix)

hosts/<name>/             Everything that only applies to one computer
  default.nix             Imports hardware.nix and gpu.nix
  hardware.nix            Disks, kernel modules (from nixos-generate-config)
  gpu.nix                 Graphics driver (+ TLP power settings on the laptop)
  home.nix                Screens (my.monitors), my.nvidia, extra packages

modules/nixos/            System settings shared by every computer
  core/                   base, boot, nix, networking, users, locale
  hardware/               sound, bluetooth, keyboard, spacenav
  desktop/                sessions (Umbriel, Hyprland), portals, fonts, apps,
                          noctalia, greeter (login screen)
  services/               nas, remote-access (SSH, Tailscale), docker, printing, deploy
  gaming.nix              Steam, GameMode

modules/home/             Home-manager settings shared by every user
  host.nix                Options each computer sets: my.flakePath, my.monitors, my.nvidia
  dev/                    git, gh, neovim, language servers, formatters, compilers
  terminal/               zsh, starship, ghostty, eza
  desktop/                umbriel, hyprland, noctalia, keybinds panel
  apps/                   zen browser, herdr

users/<name>/home.nix     One user's own setup: apps, GTK/Qt theme, default apps, Spotify

pkgs/                     Packages made here, added to `pkgs` by an overlay
  herdr/                  Herdr app and core (versions and hashes in sources.nix)
  herdr-notify/           Herdr → Noctalia notifications (Rust)
  scripts/                switch-audio-sink (Super+A)

dotfiles/                 Config files linked live: edit them, no rebuild needed
  nvim/                   Neovim (~/.config/nvim)
  herdr-app/              Herdr themes, settings, keys, layout (see its README)

assets/wallpapers/        Wallpapers
scripts/                  cycle_audio_sink.sh (unused)
```

## Where to change what

| To change... | Edit |
|---|---|
| A setting on every computer | `modules/nixos/` (system) or `modules/home/` (user) |
| A setting on one computer | `hosts/<name>/default.nix` (system) or `hosts/<name>/home.nix` (user) |
| Your own apps and defaults | `users/jf/home.nix` |
| Screens | `my.monitors` in `hosts/<name>/home.nix` (used by Umbriel and Hyprland) |
| Keyboard shortcuts | `modules/home/desktop/umbriel.nix` (and `hyprland.nix`) |
| Add a computer | an entry in `config/systems.nix` + a `hosts/<name>/` folder |
| Add a user | an entry in `config/users.nix` + `users/<name>/home.nix`, listed in the computer's `users` |
| Update Herdr | `pkgs/herdr/sources.nix` |
| Use a newer package | `pkgs.unstable.<name>` (from nixos-unstable) |

## Commands

```sh
# Rebuild the computer you're on
sudo nixos-rebuild switch --flake .#desktop    # or .#laptop

# Update the other computer over Tailscale (deploy-rs, with automatic rollback)
deploy .#laptop                                # from the desktop
deploy --remote-build .#desktop                # from the laptop: builds on the desktop

# Update all inputs (nixpkgs, home-manager, ...)
nix flake update

# Check that everything evaluates
nix flake check --no-build

# Build one of this repo's packages
nix build .#herdr-app
```

On the laptop, update from the desktop with `deploy .#laptop` instead of rebuilding
locally: Bambu Studio isn't prebuilt and takes hours to compile.

## Secrets

The NAS login is not in git. Each user needs
`/etc/nixos/smb-secrets/smb-secrets-<user>` containing:

```
username=...
password=...
```
