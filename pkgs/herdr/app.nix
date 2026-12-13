# herdr-app: Herdr's desktop app (the window), the ready-made program adapted to run on NixOS.
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  libxkbcommon,
  wayland,
  vulkan-loader,
  fontconfig,
  freetype,
  libxcb,
}:

let
  sources = import ./sources.nix;
  system = stdenv.hostPlatform.system;
in
stdenv.mkDerivation {
  pname = "herdr-app";
  version = sources.appVersion;

  src = fetchurl {
    inherit (sources.appSources.${system}) url hash;
  };

  # autoPatchelfHook points the program at Nix's libraries (NixOS has no /usr/lib);
  # makeWrapper creates the launcher script below.
  nativeBuildInputs = [ autoPatchelfHook makeWrapper ];

  # Libraries the program needs.
  buildInputs = [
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
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [
        wayland
        vulkan-loader
      ]}

    runHook postInstall
  '';
}
