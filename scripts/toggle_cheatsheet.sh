#!/usr/bin/env bash
# Opens or closes the keybindings cheat sheet (Super+Shift+/).
# Works in Umbriel (default) and Hyprland (backup session).
SCRIPT="$HOME/Projects/nixos/scripts/cheatsheet.sh"
CMD="python3 '$SCRIPT'; printf '\n  \033[2mPress any key to close...\033[0m\n'; read -rn1"

if [ -n "$UMBRIEL_SOCKET" ]; then
    # Umbriel: close the cheat sheet if it's open...
    ID=$(umbriel windows --json | python3 -c '
import json, sys
data = json.load(sys.stdin)
windows = data.get("ok", data) if isinstance(data, dict) else data
print(next((str(w["id"]) for w in windows if w.get("app_id") == "cheatsheet"), ""))')
    if [ -n "$ID" ]; then
        umbriel msg window-close "$ID"
        exit
    fi
    # ...otherwise open it (a window rule in umbriel.nix makes it float, centred).
    exec ghostty --class=cheatsheet --title=Keybindings -e bash -c "$CMD"
fi

# Hyprland
if hyprctl clients -j | grep -q '"class": "cheatsheet"'; then
    hyprctl dispatch closewindow class:cheatsheet
    exit
fi

hyprctl dispatch exec \
    "[float; center; size 900 580] ghostty --class=cheatsheet --title=Keybindings -e bash -c \"$CMD\""
