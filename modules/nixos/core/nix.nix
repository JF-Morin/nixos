# Nix itself: flakes, garbage collection, build limits.
{ ... }:

{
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
}
