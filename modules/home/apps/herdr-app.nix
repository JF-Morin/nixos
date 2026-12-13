# Herdr: desktop app for terminals and coding agents. This file sets it up for
# the user (service, themes, mods, settings). The programs are packaged in
# pkgs/herdr (to update: pkgs/herdr/sources.nix) and pkgs/herdr-notify.
{ config, pkgs, lib, inputs, ... }:

let
  # The programs themselves are built in pkgs/herdr and pkgs/herdr-notify.
  inherit (pkgs) herdr-app herdr-core herdr-notify;

  # Herdr's own setup files in this repo (dotfiles/herdr-app). An absolute path,
  # as for Neovim: the themes link to it, so edits there apply without a rebuild.
  herdrDotfiles = "${config.home.homeDirectory}/Projects/nixos/dotfiles/herdr-app";

  # Herdr Power Tools: extra panels (mods) for Herdr. To update, change rev and
  # the hash (Nix shows the right hash on failure).
  powertools = pkgs.fetchFromGitHub {
    owner = "stefanoginella";
    repo = "herdr-powertools";
    rev = "fa24e0063a10eaad9db0af7bad263479c0edd4d4";
    hash = "sha256-oCe1OHV9QCA5FVirQbj46idhc+ntXI1vjIy2pQs5bWs=";
  };

  # The mods used, each from its package in the repository.
  powertoolsMods = [
    { package = "spaces-sidebar"; mod = "spaces-sidebar"; }  # Spaces in folders
    { package = "file-explorer";  mod = "file-explorer";  }  # Files panel
    { package = "file-editor";    mod = "file-editor";    }  # Editor pane
    { package = "file-editor";    mod = "editor-links";   }  # Ctrl-click paths into the editor
    { package = "project-search"; mod = "project-search"; }  # Search panel
    { package = "git-diff";       mod = "git-diff";       }  # Diff viewer
  ];

  # Copies the files Herdr changes itself back into the repo, to commit them.
  herdr-config-save = pkgs.writeShellScriptBin "herdr-config-save" ''
    set -e
    from="${config.xdg.configHome}/herdr-app"
    to="${herdrDotfiles}"
    for f in settings.json keys.json layouts/my-layout.json; do
      install -D -m 644 "$from/$f" "$to/$f"
      echo "saved $f"
    done
    echo "Now review and commit: git -C ${config.home.homeDirectory}/Projects/nixos diff dotfiles/herdr-app"
  '';

in {
  # Install both programs for this user.
  home.packages = [
    herdr-app
    herdr-core
    # Used by the File Editor mod's previews: PDFs (pdfinfo, pdftoppm) and HTML snapshots.
    pkgs.poppler-utils
    pkgs.chromium
    herdr-config-save  # copies Herdr's own changes back to the repo
  ];

  # Background service that runs herdr-notify after login and restarts it if it stops.
  systemd.user.services.herdr-notify = {
    # default.target, not graphical-session.target, so it runs in any session.
    # The program finds the running compositor (Umbriel or Hyprland) itself.
    Unit.Description = "Desktop notifications for herdr agents";
    Service = {
      ExecStart = "${herdr-notify}/bin/herdr-notify";
      Environment = [
        "PATH=${lib.makeBinPath [ herdr-app herdr-core pkgs.libnotify pkgs.pipewire ]}:/run/current-system/sw/bin"
        "HERDR_NOTIFY_SOUNDS=${pkgs.sound-theme-freedesktop}/share/sounds/freedesktop/stereo"
        "HERDR_NOTIFY_ICON=${herdr-app}/share/icons/hicolor/scalable/apps/herdr-app.svg"
      ];
      Restart = "always";
      RestartSec = "3s";
    };
    Install.WantedBy = [ "default.target" ];
  };

  # ---- Herdr's own setup: themes, mods, layout, keys, settings ----
  # Herdr reads its setup from ~/.config/herdr-app and writes some of it itself,
  # so each kind of file is handled differently (see dotfiles/herdr-app).

  # Themes: Herdr only reads them. Linked straight to the repo, as Neovim's
  # config is, so they can be edited without a rebuild.
  xdg.configFile = lib.genAttrs [ "nord" "github-dark" ] (name: {
    target = "herdr-app/themes/${name}.json";
    source = config.lib.file.mkOutOfStoreSymlink "${herdrDotfiles}/themes/${name}.json";
    force = true;  # replace the plain copies made before this was managed
  });

  home.activation.herdrSetup = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    herdr="${config.xdg.configHome}/herdr-app"
    mkdir -p "$herdr/mods" "$herdr/layouts"

    # Mods from Herdr Power Tools, at the pinned commit. Copied, not linked:
    # Herdr writes its own helper files (jsconfig.json, *.d.ts) into each mod's
    # folder, which a read-only link would refuse. Those files are left alone.
    ${lib.concatMapStrings (m: ''
      ${pkgs.rsync}/bin/rsync -rlt --delete --chmod=Du+w,Fu+w \
        --exclude=jsconfig.json --exclude='*.d.ts' \
        "${powertools}/packages/${m.package}/mods/${m.mod}/" "$herdr/mods/${m.mod}/"
    '') powertoolsMods}

    # Files Herdr changes itself: put in place only when missing (a new
    # machine), so changes made in Herdr are never overwritten. Copy them back
    # to the repo with `herdr-config-save`.
    seed() {
      [ -e "$herdr/$1" ] || install -m 644 "${herdrDotfiles}/$1" "$herdr/$1"
    }
    seed settings.json
    seed keys.json
    seed layouts/my-layout.json
  '';
}
