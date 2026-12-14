# Small shell scripts, packaged so keybinds can run them by name.
{ writeShellApplication, wireplumber, gawk, coreutils }:

{
    # Switch the default audio output to the next one (Super+A in Umbriel and Hyprland).
    switch-audio-sink = writeShellApplication {
        name = "switch-audio-sink";
        runtimeInputs = [ wireplumber gawk coreutils ];  # wpctl, awk (gawk's match()), sort/tail
        # Run as before: no errexit/nounset/pipefail added.
        bashOptions = [ ];
        # Word splitting of the sink IDs (plain numbers) is intended.
        excludeShellChecks = [ "SC2206" "SC2086" "SC2181" "SC2034" ];
        text = builtins.readFile ./switch-audio-sink.sh;
    };
}
