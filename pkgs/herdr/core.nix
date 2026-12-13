# herdr-core: the background engine that runs Herdr's terminals and agents.
# Unpacks the ready-made program, also available as `hc`.
{ stdenv, fetchurl }:

let
  sources = import ./sources.nix;
  system = stdenv.hostPlatform.system;
in
stdenv.mkDerivation {
  pname = "herdr-core";
  version = sources.coreVersion;

  src = fetchurl {
    inherit (sources.coreSources.${system}) url hash;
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
}
