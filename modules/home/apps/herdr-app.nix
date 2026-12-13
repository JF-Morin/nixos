# Herdr: desktop app for terminals and coding agents. Not in nixpkgs, so it is
# downloaded from releases.herdr.dev and packaged here.
# To update: change the version and the hashes (Nix shows the right hash on failure).
{ config, pkgs, lib, inputs, ... }:

let
  appVersion = "0.1.21";   # The window/app
  coreVersion = "0.1.23";  # The background engine that runs the terminals and agents

  # Download link and checksum per CPU type.
  appSources = {
    "x86_64-linux" = {
      url = "https://releases.herdr.dev/app/${appVersion}/herdr-app-linux-x86_64.tar.gz";
      hash = "sha256-vNUFWyMJJozdnn+ktt36Pjq8XG/7Ez3L5hzqRKSlHTU=";
    };
    "aarch64-linux" = {
      url = "https://releases.herdr.dev/app/${appVersion}/herdr-app-linux-aarch64.tar.gz";
      hash = "sha256-z19gdynL0qZxQs7q37CAbO8HxzZ+TofcOADlPvuLv6I=";
    };
  };

  coreSources = {
    "x86_64-linux" = {
      url = "https://releases.herdr.dev/core/${coreVersion}/herdr-core-linux-x86_64.tar.gz";
      hash = "sha256-wneaGD2NrlGD4Io0krf8sk6V1domOGQoNlqISpwCBm0=";
    };
    "aarch64-linux" = {
      url = "https://releases.herdr.dev/core/${coreVersion}/herdr-core-linux-aarch64.tar.gz";
      hash = "sha256-fqLUo+0dW4uTMx9yZmqr9uIZ3HPBeRqEq0/0pu+TSD0=";
    };
  };

  system = pkgs.stdenv.hostPlatform.system;

  # herdr-core: unpack the ready-made program, also available as `hc`.
  herdr-core = pkgs.stdenv.mkDerivation {
    pname = "herdr-core";
    version = coreVersion;

    src = pkgs.fetchurl {
      inherit (coreSources.${system}) url hash;
    };

    dontUnpack = true;  # The tarball is extracted by hand below
    dontStrip = true;   # Leave the binary as shipped

    installPhase = ''
      runHook preInstall
      mkdir -p $out/bin
      tar -xzf $src -C $out/bin herdr-core
      chmod +x $out/bin/herdr-core
      ln -s $out/bin/herdr-core $out/bin/hc
      runHook postInstall
    '';
  };

  # herdr-app: the ready-made program, adapted to run on NixOS.
  herdr-app = pkgs.stdenv.mkDerivation {
    pname = "herdr-app";
    version = appVersion;

    src = pkgs.fetchurl {
      inherit (appSources.${system}) url hash;
    };

    # autoPatchelfHook points the program at Nix's libraries (NixOS has no /usr/lib);
    # makeWrapper creates the launcher script below.
    nativeBuildInputs = [ pkgs.autoPatchelfHook pkgs.makeWrapper ];

    # Libraries the program needs.
    buildInputs = with pkgs; [
      stdenv.cc.cc.lib  # libgcc_s.so.1
      libxkbcommon
      wayland
      vulkan-loader
      fontconfig
      freetype
      libxcb
    ];

    dontStrip = true;

    # Install the program, its icon and a launcher entry (Herdr in the app menu).
    # The launcher also gives it the Wayland and Vulkan libraries it loads at runtime.
    installPhase = ''
      runHook preInstall

      install -Dm755 herdr-app $out/bin/.herdr-app-unwrapped
      install -Dm644 herdr-app.svg \
        $out/share/icons/hicolor/scalable/apps/herdr-app.svg

      mkdir -p $out/share/applications
      cat > $out/share/applications/herdr-app.desktop << EOF
      [Desktop Entry]
      Name=Herdr
      Comment=Desktop app for terminals and coding agents
      Exec=herdr-app
      Icon=herdr-app
      Type=Application
      Categories=Development;
      EOF

      makeWrapper $out/bin/.herdr-app-unwrapped $out/bin/herdr-app \
        --prefix LD_LIBRARY_PATH : ${pkgs.lib.makeLibraryPath (with pkgs; [
          wayland
          vulkan-loader
        ])}

      runHook postInstall
    '';
  };

  # Desktop notifications (Noctalia) when an agent is blocked or finishes
  # while the Herdr window isn't focused. See herdr-notify/src/main.rs.
  herdr-notify = pkgs.callPackage ./herdr-notify { };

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
