--!nonstrict
-- Keybindings cheat sheet panel (Super+Shift+/).
-- Shows keybinds.json, which Nix converts from homeManager/modules/wm/keybinds.toml
-- and installs next to this file (see noctalia.nix). Edit the .toml, then rebuild.

local DATA = noctalia.expandPath("~/.local/share/noctalia/plugins/keybinds/keybinds.json")

local PANEL_W, PAD, GAP, COLUMNS = 1600, 6, 14, 3
local COL_W = math.floor((PANEL_W - 2 * 40 - 2 * PAD - (COLUMNS - 1) * GAP) / COLUMNS)
local KEYS_W = 255

-- {token} → keycap text
local KEY_NAMES = { super = "Super", shift = "Shift", ctrl = "Ctrl", alt = "Alt" }
-- {token} → Tabler glyph name (for titles and descriptions)
local GLYPHS = {
    super = "brand-windows", terminal = "terminal-2", browser = "world", folder = "folder",
    files = "files", chart = "chart-bar", gear = "settings", audio = "volume", lock = "lock",
    help = "help", mouse = "mouse", camera = "camera", music = "music",
}

local sections, errorText = nil, nil

local function trim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end

local function split(s, sep)
    local out, start = {}, 1
    while true do
        local i, j = s:find(sep, start, true)
        if not i then table.insert(out, s:sub(start)); break end
        table.insert(out, s:sub(start, i - 1))
        start = j + 1
    end
    return out
end

local function keycap(text)
    return ui.row({ fill = "surface_variant", radius = 6, paddingH = 7, paddingV = 3,
                    align = "center", border = "outline_variant", borderWidth = 1 }, {
        ui.label({ text = text, fontSize = 11, fontWeight = "semibold", color = "on_surface" }),
    })
end

local function dim(text) return ui.label({ text = text, fontSize = 11, color = "on_surface_variant" }) end

-- "{super} + {shift} + h  or  ←" → [Super] + [Shift] + [H]  or  [←]
local function keyCombo(key)
    local items = {}
    for a, alt in ipairs(split(key, "  or  ")) do
        if a > 1 then table.insert(items, dim("or")) end
        for p, part in ipairs(split(alt, " + ")) do
            part = trim(part)
            local token = part:match("^{(%w+)}$")
            if token then part = KEY_NAMES[token] or token end
            if #part == 1 then part = part:upper() end
            if p > 1 then table.insert(items, dim("+")) end
            table.insert(items, keycap(part))
        end
    end
    return ui.row({ gap = 4, align = "center" }, items)
end

-- "{terminal} Terminal" → glyph + "Terminal"
local function withIcon(text, size, color, weight)
    local token, rest = text:match("^{(%w+)}%s*(.*)$")
    local items = {}
    if token and GLYPHS[token] then
        table.insert(items, ui.glyph({ name = GLYPHS[token], size = size + 2, color = "primary" }))
        text = rest
    end
    table.insert(items, ui.label({ text = text:gsub("{%w+}%s*", ""), fontSize = size, color = color,
                                   fontWeight = weight, flexGrow = 1 }))
    return ui.row({ gap = 8, align = "center", flexGrow = 1 }, items)
end

local function sectionCard(section)
    -- Title "{super} + {shift}  Super+Shift — Shift Window" → "Super+Shift — Shift Window"
    local title = trim(section.title:gsub("^[{}%w%s+]-%s%s+", ""))
    local icon = section.title:match("^{(%w+)}%s%s") -- single-icon titles keep their glyph
    local heading = (icon and ("{" .. icon .. "} ") or "") .. title

    local rows = {}
    for _, bind in ipairs(section.bind or {}) do
        table.insert(rows, ui.row({ gap = 10, align = "center" }, {
            ui.row({ width = KEYS_W, align = "center" }, { keyCombo(bind.key) }),
            withIcon(bind.desc, 13, "on_surface", "normal"),
        }))
    end

    return ui.column({ width = COL_W, fill = "surface_container", radius = 14, padding = 14, gap = 9 }, {
        withIcon(heading, 14, "primary", "bold"),
        ui.separator({ color = "outline_variant" }),
        ui.column({ gap = 7 }, rows),
    })
end

local function render()
    local body
    if errorText then
        body = ui.label({ text = errorText, color = "error", maxLines = 4 })
    elseif not sections then
        body = ui.label({ text = "Loading…", color = "on_surface_variant" })
    else
        -- Spread the sections over the columns, keeping them balanced by height.
        local cols, heights = {}, {}
        for c = 1, COLUMNS do cols[c] = {}; heights[c] = 0 end
        for _, s in ipairs(sections) do
            local best = 1
            for c = 2, COLUMNS do if heights[c] < heights[best] then best = c end end
            table.insert(cols[best], sectionCard(s))
            heights[best] = heights[best] + #(s.bind or {}) + 3
        end
        local colNodes = {}
        for c = 1, COLUMNS do
            table.insert(colNodes, ui.column({ gap = GAP, width = COL_W, align = "stretch" }, cols[c]))
        end
        body = ui.row({ gap = GAP, align = "start" }, colNodes)
    end

    panel.render(ui.column({ gap = 16, padding = PAD }, {
        ui.row({ align = "center", gap = 10 }, {
            ui.glyph({ name = "keyboard", size = 22, color = "primary" }),
            ui.label({ text = "Keybindings", fontSize = 20, fontWeight = "bold", color = "on_surface", flexGrow = 1 }),
            ui.label({ text = "Esc to close", fontSize = 12, color = "on_surface_variant" }),
            ui.button({ glyph = "x", variant = "ghost", onClick = "onCloseClicked" }),
        }),
        body,
    }))
end

function onOpen(_context)
    local raw, err = noctalia.readFile(DATA)
    local data = raw and noctalia.json.decode(raw) or nil
    if data then
        sections, errorText = data.section or {}, nil
    else
        sections, errorText = nil, "Could not read " .. DATA .. ": " .. tostring(err)
    end
    render()
end

function onCloseClicked()
    panel.close()
end
