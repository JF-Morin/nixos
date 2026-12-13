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

in {
  # Install both programs for this user.
  home.packages = [
    herdr-app
    herdr-core
    # Used by the File Editor mod's previews: PDFs (pdfinfo, pdftoppm) and HTML snapshots.
    pkgs.poppler-utils
    pkgs.chromium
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
}
