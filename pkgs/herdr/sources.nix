# Herdr release downloads. Not in nixpkgs, so the ready-made programs are
# downloaded from releases.herdr.dev.
# To update: change the version and the hashes (Nix shows the right hash on failure).
rec {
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
}
