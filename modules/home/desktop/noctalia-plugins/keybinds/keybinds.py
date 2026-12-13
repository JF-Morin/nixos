#!/usr/bin/env python3
"""Collects the keybinds of your apps for the Noctalia keybinds panel (jf/keybinds).

Every app becomes one JSON file:
    {"name": "Neovim", "icon": "...", "sections": [
        {"title": "...", "icon": "...", "binds": [
            {"desc": "...", "keys": [["Ctrl", "W"], ...], "seq": false}]}]}
`keys` lists alternatives (shown with "or"). Each alternative is a list of keycaps:
pressed together ("Ctrl" + "W") or, when "seq" is true, one after the other ("g" "g").

Commands:
    keybinds.py collect [CACHE_DIR]    Neovim, Ghostty and Herdr (run when the panel opens)
    keybinds.py yazi KEYMAP.toml OUT   Yazi's built-in keymap (run at build time by Nix)
"""
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import tomllib
from pathlib import Path

HOME = Path.home()
DEFAULT_CACHE = HOME / ".cache" / "noctalia" / "keybinds"

# Nicer names for keys, shared by every app.
KEY_NAMES = {
    "ctrl": "Ctrl", "control": "Ctrl", "c": "Ctrl", "alt": "Alt", "m": "Alt", "a": "Alt",
    "shift": "Shift", "s": "Shift", "super": "Super", "cmd": "Super", "d": "Super",
    "left": "←", "right": "→", "up": "↑", "down": "↓",
    "arrow_left": "←", "arrow_right": "→", "arrow_up": "↑", "arrow_down": "↓",
    "pageup": "PgUp", "pagedown": "PgDn", "page_up": "PgUp", "page_down": "PgDn",
    "pgup": "PgUp", "pgdn": "PgDn", "home": "Home", "end": "End",
    "enter": "Enter", "cr": "Enter", "return": "Enter", "esc": "Esc", "escape": "Esc",
    "tab": "Tab", "space": "Space", "bs": "Backspace", "backspace": "Backspace",
    "del": "Del", "delete": "Del", "insert": "Ins", "ins": "Ins",
    "comma": ",", "period": ".", "minus": "-", "plus": "+", "equal": "=", "slash": "/",
    "backslash": "\\", "semicolon": ";", "apostrophe": "'", "grave_accent": "`",
    "bracket_left": "[", "bracket_right": "]", "lt": "<", "bar": "|",
}
MODIFIERS = {"Ctrl", "Alt", "Shift", "Super"}


def key_name(k: str) -> str:
    """One key → its keycap label (letters keep their case; modifiers and names are prettified)."""
    if len(k) == 1:
        return k
    low = k.lower()
    if low.startswith("digit_"):
        return low[6:]
    if re.fullmatch(r"f\d+", low):
        return low.upper()
    return KEY_NAMES.get(low) or k.replace("_", " ").title()


def humanize(text: str) -> str:
    text = re.sub(r"[_\-.]+", " ", text).strip()
    return text[:1].upper() + text[1:]


def write_json(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile("w", dir=path.parent, delete=False, encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False)
    os.replace(f.name, path)


def merge(binds):
    """Rows with the same description (and style) become one row with key alternatives."""
    out, index = [], {}
    for b in binds:
        k = (b["desc"], b.get("seq", False))
        if k in index:
            row = out[index[k]]
            row["keys"] += [alt for alt in b["keys"] if alt not in row["keys"]]
        else:
            index[k] = len(out)
            out.append(dict(b, keys=list(b["keys"])))
    return out


def collapse_numbers(binds):
    """"Go to tab 1".."Go to tab 9" on Alt+1..Alt+9 → one row "Go to tab N" on Alt + 1 … 9."""
    groups, order = {}, []
    for b in binds:
        m = re.fullmatch(r"(.*?)(\d+)", b["desc"])
        alt = b["keys"][0] if len(b["keys"]) == 1 and not b.get("seq") else None
        if m and alt and alt[-1] == m.group(2):
            gk = (m.group(1), tuple(alt[:-1]))
            if gk not in groups:
                groups[gk] = []
                order.append(gk)
            groups[gk].append(b)
        else:
            order.append(b)
    result = []
    for item in order:
        if isinstance(item, tuple):
            g = groups[item]
            if len(g) >= 3:
                nums = sorted(int(x["keys"][0][-1]) for x in g)
                result.append({"desc": item[0] + "N", "keys": [list(item[1]) + [f"{nums[0]} … {nums[-1]}"]]})
            else:
                result.extend(g)
        else:
            result.append(item)
    return result


def tidy(sections, order=None):
    """Merge, collapse and sort sections; drop empty ones."""
    out = []
    for title, sec in sections.items():
        binds = collapse_numbers(merge(sec["binds"]))
        if binds:
            out.append({"title": title, "icon": sec.get("icon", ""), "binds": binds})
    if order:
        rank = {t: i for i, t in enumerate(order)}
        out.sort(key=lambda s: rank.get(s["title"], len(rank)))
    return out


def add(sections, title, bind, icon=""):
    sections.setdefault(title, {"icon": icon, "binds": []})["binds"].append(bind)


# --- Vim-style notation (Neovim, Yazi): "<C-w>v", "<leader>ff", "gg" -------------

def vim_tokens(lhs):
    return re.findall(r"<[^<>]+>|.", lhs)


def vim_token(tok):
    """"<C-w>" → ["Ctrl", "W"]; "<Esc>" → ["Esc"]; "x" → ["x"]."""
    if tok == " ":
        return ["Space"]
    if not (tok.startswith("<") and tok.endswith(">") and len(tok) > 2):
        return [tok]
    parts = tok[1:-1].split("-")
    if parts[-1] == "":            # "<C-->": the key is "-"
        parts = parts[:-2] + ["-"]
    *mods, key = parts
    caps = [KEY_NAMES.get(m.lower()) or m for m in mods]
    key = key_name(key)
    if mods and len(key) == 1:
        key = key.upper()          # <C-w> and <C-W> are the same key
    return caps + [key]


def vim_keys(lhs):
    """One key → caps pressed together; several keys → a sequence of caps."""
    toks = vim_tokens(lhs)
    if len(toks) == 1:
        return [vim_token(toks[0])], False
    return [["+".join(vim_token(t)) for t in toks]], True


# --- Neovim -------------------------------------------------------------------------

NVIM_DUMP = r"""
local out = {}
for _, mode in ipairs({ "n", "x", "i", "o", "t" }) do
  for _, m in ipairs(vim.api.nvim_get_keymap(mode)) do
    if m.desc and m.desc ~= "" and not m.lhs:match("^<Plug>") then
      table.insert(out, { mode = mode, lhs = m.lhs, desc = m.desc })
    end
  end
end
local f = io.open(vim.env.KEYBINDS_OUT, "w"); f:write(vim.json.encode(out)); f:close()
vim.cmd("qa!")
"""

NVIM_MODES = {"n": "Normal mode", "x": "Visual mode", "i": "Insert mode",
              "o": "Text objects", "t": "Terminal mode"}


def nvim_groups():
    """Leader group names from which-key specs: { "<leader>f", group = "Find" }."""
    groups = {}
    for f in (HOME / ".config" / "nvim").rglob("*.lua"):
        try:
            text = f.read_text(errors="ignore")
        except OSError:
            continue
        for key, name in re.findall(r'"<leader>(\S)"\s*,\s*group\s*=\s*"([^"]+)"', text):
            groups[key] = name
    return groups


def collect_neovim():
    nvim = shutil.which("nvim")
    if not nvim:
        return None
    with tempfile.TemporaryDirectory() as tmp:
        script, out = Path(tmp, "dump.lua"), Path(tmp, "out.json")
        script.write_text(NVIM_DUMP)
        # Wait a moment after startup so plugins register their keymaps.
        subprocess.run([nvim, "--headless", "-i", "NONE", "-c",
                        f"lua vim.defer_fn(function() dofile('{script}') end, 300)"],
                       env=dict(os.environ, KEYBINDS_OUT=str(out)), timeout=30,
                       stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        maps = json.loads(out.read_text())

    groups = nvim_groups()
    sections = {}
    for m in sorted(maps, key=lambda m: m["lhs"].lower()):
        lhs, mode = m["lhs"], m["mode"]
        # Neovim's built-in defaults only say ":help …"; auto-pair plugins add one per bracket.
        if m["desc"].startswith(":help") or re.search(r"action for .+ pair", m["desc"]):
            continue
        if mode == "n" and lhs.startswith(" ") and len(lhs) > 1:
            # Leader maps: one card per which-key group (Space f… = Find).
            rest = lhs[1:]
            title = f"Leader · {groups[rest[0]]}" if len(rest) > 1 and rest[0] in groups else "Leader"
            steps = ["Space"] + ["+".join(vim_token(t)) for t in vim_tokens(rest)]
            bind = {"desc": m["desc"], "keys": [steps], "seq": True}
            add(sections, title, bind, "keyboard")
        else:
            keys, seq = vim_keys(lhs)
            add(sections, NVIM_MODES[mode], {"desc": m["desc"], "keys": keys, "seq": seq})
    order = ["Leader"] + [f"Leader · {g}" for g in groups.values()] + list(NVIM_MODES.values())
    return {"name": "Neovim", "icon": "code", "sections": tidy(sections, order)}


# --- Ghostty ------------------------------------------------------------------------

GHOSTTY_SECTIONS = [  # (title, icon, action prefixes)
    ("Clipboard", "clipboard", ("copy", "paste", "select_all")),
    ("Tabs", "app-window", ("new_tab", "close_tab", "next_tab", "previous_tab", "last_tab",
                            "goto_tab", "move_tab", "toggle_tab_overview")),
    ("Splits", "layout-columns", ("new_split", "goto_split", "resize_split", "equalize_splits",
                                  "toggle_split_zoom")),
    ("Font size", "text-size", ("increase_font_size", "decrease_font_size", "reset_font_size")),
    ("Scrolling", "arrows-vertical", ("scroll", "jump_to_prompt")),
    ("Window", "app-window", ("new_window", "close_window", "close_surface", "toggle_fullscreen",
                              "toggle_maximize", "quit", "close_all_windows")),
]


GHOSTTY_DESC = {
    "copy_to_clipboard": "Copy", "paste_from_clipboard": "Paste",
    "paste_from_selection": "Paste selection", "select_all": "Select all",
    "new_tab": "New tab", "close_tab": "Close tab", "next_tab": "Next tab",
    "previous_tab": "Previous tab", "last_tab": "Last tab", "goto_tab": "Go to tab",
    "toggle_tab_overview": "Tab overview", "new_split": "New split", "goto_split": "Split",
    "resize_split": "Resize split", "equalize_splits": "Equal split sizes",
    "toggle_split_zoom": "Zoom split", "increase_font_size": "Bigger font",
    "decrease_font_size": "Smaller font", "reset_font_size": "Reset font size",
    "new_window": "New window", "close_window": "Close window", "close_surface": "Close",
    "toggle_fullscreen": "Fullscreen", "quit": "Quit", "reload_config": "Reload config",
    "open_config": "Open config", "inspector": "Inspector", "clear_screen": "Clear screen",
    "jump_to_prompt": "Jump to prompt", "scroll_page_up": "Scroll page up",
    "scroll_page_down": "Scroll page down", "scroll_to_top": "Scroll to top",
    "scroll_to_bottom": "Scroll to bottom",
}
# Arguments that add nothing for a reader ("copy_to_clipboard:mixed").
GHOSTTY_QUIET_ARGS = {"mixed", "plain", "this", "os_open", "toggle"}


def ghostty_desc(name, arg):
    if name == "move_tab":
        return "Move tab " + ("left" if arg.startswith("-") else "right")
    if name == "jump_to_prompt":
        return "Previous prompt" if arg.startswith("-") else "Next prompt"
    words = [w for w in arg.split(",") if w and w not in GHOSTTY_QUIET_ARGS]
    if name.endswith("font_size"):
        words = []
    base = GHOSTTY_DESC.get(name) or humanize(name)
    return base + (" " + " ".join(humanize(w).lower() for w in words[:1]) if words else "")


def ghostty_combo(trigger):
    # "ctrl++" is Ctrl and the + key.
    parts = trigger[:-2].split("+") + ["+"] if trigger.endswith("++") else trigger.split("+")
    caps = []
    for part in parts:
        part = part.split(":")[-1]           # "physical:a" → "a"
        caps.append(key_name(part).upper() if len(part) == 1 else key_name(part))
    return caps


def collect_ghostty():
    ghostty = shutil.which("ghostty")
    if not ghostty:
        return None
    text = subprocess.run([ghostty, "+list-keybinds"], capture_output=True, text=True,
                          timeout=30).stdout
    sections = {}
    for line in text.splitlines():
        m = re.match(r"keybind\s*=\s*(.+?)=([a-z_]+(?::.*)?)$", line.strip())
        if not m:
            continue
        trigger, action = m.groups()
        while re.match(r"^(global|all|unconsumed|performable):", trigger):
            trigger = trigger.split(":", 1)[1]
        name, _, arg = action.partition(":")
        desc = ghostty_desc(name, arg)
        steps = trigger.split(">")
        if len(steps) > 1:
            bind = {"desc": desc, "keys": [["+".join(ghostty_combo(s)) for s in steps]], "seq": True}
        else:
            bind = {"desc": desc, "keys": [ghostty_combo(trigger)]}
        for title, icon, prefixes in GHOSTTY_SECTIONS:
            if name.startswith(prefixes):
                add(sections, title, bind, icon)
                break
        else:
            add(sections, "Other", bind, "dots")
    return {"name": "Ghostty", "icon": "terminal-2",
            "sections": tidy(sections, [s[0] for s in GHOSTTY_SECTIONS] + ["Other"])}


# --- Herdr --------------------------------------------------------------------------

HERDR_SECTIONS = {"space": ("Spaces", "layout-grid"), "tab": ("Tabs", "app-window"),
                  "pane": ("Panes", "layout-columns"), "agent": ("Agents", "robot"),
                  "layout": ("Layout", "layout"), "app": ("App", "apps"), "mod": ("Mods", "puzzle")}


HERDR_SEND = {"\x17": "Delete previous word", "\x1bb": "Word left", "\x1bf": "Word right"}
HERDR_WORDS = {"prev": "previous"}


def herdr_combo(key):
    if key.endswith("--"):
        parts = key[:-2].split("-") + ["-"]
    else:
        parts = key.split("-")
    caps = [key_name(p) for p in parts]
    return [c.upper() if len(c) == 1 else c for c in caps]


def collect_herdr():
    path = HOME / ".config" / "herdr-app" / "keys.json"
    if not path.exists():
        return None
    data = json.loads(path.read_text())
    sections = {}
    for context, binds in data.items():
        if not isinstance(binds, dict):
            continue
        for key, action in binds.items():
            action = str(action)
            if action.startswith("send:"):       # raw keys sent to the program in the pane
                noun, verb, arg = context, "", ""
                desc = HERDR_SEND.get(action[5:], "Send keys")
            else:
                noun, _, rest = action.partition(".")
                verb, _, arg = rest.partition(":")
                verb = HERDR_WORDS.get(verb, verb)
                desc = humanize(verb or noun) + (f" {arg}" if arg else "")
            title, icon = HERDR_SECTIONS.get(noun, (humanize(noun), "terminal-2"))
            add(sections, title, {"desc": desc, "keys": [herdr_combo(key)]}, icon)
    return {"name": "Herdr", "icon": "chart-bar",
            "sections": tidy(sections, [v[0] for v in HERDR_SECTIONS.values()])}


# --- Yazi (build time) --------------------------------------------------------------

YAZI_LAYERS = {"mgr": "", "tasks": "Tasks window", "spot": "Spot (file info)",
               "pick": "Picker", "input": "Text input", "confirm": "Confirm dialog",
               "cmp": "Completion", "help": "Help window"}
YAZI_MGR = [  # (title, icon, first words of `run`)
    ("General", "settings", ("escape", "quit", "close", "suspend", "help", "tasks")),
    ("Move around", "arrows-move", ("arrow", "leave", "enter", "back", "forward", "seek", "cd",
                                    "follow", "spot")),
    ("Select", "checkbox", ("toggle", "toggle_all", "visual_mode")),
    ("File actions", "file", ("open", "yank", "unyank", "paste", "link", "hardlink", "remove",
                              "create", "rename", "copy", "shell")),
    ("View & sort", "eye", ("hidden", "linemode", "sort")),
    ("Search & filter", "search", ("search", "find", "find_arrow", "filter", "plugin")),
    ("Tabs", "app-window", ("tab_create", "tab_close", "tab_switch", "tab_swap")),
]


def collect_yazi(keymap_path, out_path):
    data = tomllib.loads(Path(keymap_path).read_text())
    sections = {}
    for layer, title in YAZI_LAYERS.items():
        for entry in data.get(layer, {}).get("keymap", []):
            on = entry["on"] if isinstance(entry["on"], list) else [entry["on"]]
            run = entry["run"] if isinstance(entry["run"], str) else " ".join(entry["run"])
            if len(on) == 1:
                keys, seq = vim_keys(on[0])
            else:
                keys, seq = [["+".join(vim_token(t)) for t in on]], True
            bind = {"desc": entry.get("desc", humanize(run)), "keys": keys, "seq": seq}
            if layer == "mgr":
                word = run.split()[0]
                for t, icon, words in YAZI_MGR:
                    if word in words:
                        add(sections, t, bind, icon)
                        break
                else:
                    add(sections, "Other", bind, "dots")
            else:
                add(sections, title, bind, "app-window")
    order = [t for t, _, _ in YAZI_MGR] + ["Other"] + [t for t in YAZI_LAYERS.values() if t]
    write_json(Path(out_path), {"name": "Yazi", "icon": "files", "sections": tidy(sections, order)})


# --- Main ---------------------------------------------------------------------------

def collect(cache):
    errors = {}
    for app, fn in (("neovim", collect_neovim), ("ghostty", collect_ghostty), ("herdr", collect_herdr)):
        try:
            data = fn()
            if data:
                write_json(cache / f"{app}.json", data)
        except Exception as e:  # one broken app must not hide the others
            errors[app] = f"{type(e).__name__}: {e}"
    write_json(cache / "errors.json", errors)


if __name__ == "__main__":
    if len(sys.argv) >= 2 and sys.argv[1] == "collect":
        collect(Path(sys.argv[2]) if len(sys.argv) > 2 else DEFAULT_CACHE)
    elif len(sys.argv) == 4 and sys.argv[1] == "yazi":
        collect_yazi(sys.argv[2], sys.argv[3])
    else:
        sys.exit(__doc__)
