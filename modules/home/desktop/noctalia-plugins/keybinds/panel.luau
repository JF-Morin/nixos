--!nonstrict
-- Keybindings panel (Super+Shift+/): one tab per app, plus a search box across all of them.
--
-- Data (one JSON file per app, see keybinds.py for the format):
--   data/desktop.json, yazi.json, zen.json   written by Nix at build time (keybinds-panel.nix)
--   ~/.cache/noctalia/keybinds/*.json         Neovim, Ghostty, Herdr: read from the apps by
--                                             keybinds-collect each time the panel opens

local PLUGIN = noctalia.expandPath("~/.local/share/noctalia/plugins/keybinds")
local CACHE = noctalia.expandPath("~/.cache/noctalia/keybinds")

local APPS = {
    { id = "desktop", file = PLUGIN .. "/data/desktop.json" },
    { id = "neovim", file = CACHE .. "/neovim.json", live = true },
    { id = "ghostty", file = CACHE .. "/ghostty.json", live = true },
    { id = "herdr", file = CACHE .. "/herdr.json", live = true },
    { id = "yazi", file = PLUGIN .. "/data/yazi.json" },
    { id = "zen", file = PLUGIN .. "/data/zen.json" },
}

local PANEL_W, COLUMNS, GAP = 1600, 3, 14
local COL_W = math.floor((PANEL_W - 2 * 40 - 12 - (COLUMNS - 1) * GAP) / COLUMNS)
local MAX_KEYS_W = 250   -- wider key combos are stacked, one alternative per line
local CHUNK = 18         -- longer sections are split over several cards

local data = {}          -- app id → decoded JSON
local errors = {}        -- app id → message from the collector
local current = 1
local query = ""
local updating = false

----------------------------------------------------------------------------
-- Loading
----------------------------------------------------------------------------

local function load(app)
    local raw = noctalia.readFile(app.file)
    local decoded = raw and noctalia.json.decode(raw) or nil
    if decoded and decoded.sections then
        data[app.id] = decoded
    end
end

local function loadErrors()
    local raw = noctalia.readFile(CACHE .. "/errors.json")
    errors = (raw and noctalia.json.decode(raw)) or {}
end

----------------------------------------------------------------------------
-- Keycaps
----------------------------------------------------------------------------

local function textWidth(text, size)
    return (utf8.len(text) or #text) * size * 0.62
end

local function capWidth(text) return textWidth(text, 11) + 16 end

-- Estimated width of one alternative: caps plus "+" between them (or a small gap in a sequence).
local function altWidth(alt, seq)
    local w = 0
    for _, cap in ipairs(alt) do w = w + capWidth(cap) end
    return w + (#alt - 1) * (seq and 4 or 14)
end

-- Alternatives that differ only in their last key ("Super+H", "Super+←") are shown
-- as one combo ending in "H / ←". Returns the shared caps and the last keys, or nil.
local function sharedPrefix(bind)
    if bind.seq or #bind.keys < 2 then return nil end
    local first = bind.keys[1]
    local lasts = {}
    for _, alt in ipairs(bind.keys) do
        if #alt ~= #first then return nil end
        for i = 1, #alt - 1 do
            if alt[i] ~= first[i] then return nil end
        end
        table.insert(lasts, alt[#alt])
    end
    local prefix = {}
    for i = 1, #first - 1 do table.insert(prefix, first[i]) end
    return prefix, lasts
end

local function keysWidth(bind)
    local prefix, lasts = sharedPrefix(bind)
    if prefix then
        local w = 0
        for _, cap in ipairs(prefix) do w = w + capWidth(cap) + 14 end
        for i, cap in ipairs(lasts) do w = w + capWidth(cap) + (i > 1 and 14 or 0) end
        return w
    end
    local w = 0
    for i, alt in ipairs(bind.keys) do
        w = w + altWidth(alt, bind.seq) + (i > 1 and 22 or 0)
    end
    return w
end

local function keycap(text)
    return ui.row({ fill = "surface_variant", radius = 6, paddingH = 7, paddingV = 3,
                    align = "center", border = "outline_variant", borderWidth = 1 }, {
        ui.label({ text = text, fontSize = 11, fontWeight = "semibold", color = "on_surface" }),
    })
end

local function dim(text) return ui.label({ text = text, fontSize = 11, color = "on_surface_variant" }) end

local function altRow(alt, seq)
    local items = {}
    for i, cap in ipairs(alt) do
        if i > 1 and not seq then table.insert(items, dim("+")) end
        table.insert(items, keycap(cap))
    end
    return items
end

-- All alternatives on one line ("A or B"), or stacked when they would not fit.
local function keysNode(bind, width)
    local prefix, lasts = sharedPrefix(bind)
    if prefix then
        local items = {}
        for _, cap in ipairs(prefix) do
            table.insert(items, keycap(cap))
            table.insert(items, dim("+"))
        end
        for i, cap in ipairs(lasts) do
            if i > 1 then table.insert(items, dim("/")) end
            table.insert(items, keycap(cap))
        end
        return ui.row({ gap = 4, align = "center", width = width }, items)
    end
    if #bind.keys > 1 and keysWidth(bind) > width then
        local lines = {}
        for _, alt in ipairs(bind.keys) do
            table.insert(lines, ui.row({ gap = bind.seq and 4 or 4, align = "center" }, altRow(alt, bind.seq)))
        end
        return ui.column({ gap = 4, width = width }, lines)
    end
    local items = {}
    for i, alt in ipairs(bind.keys) do
        if i > 1 then table.insert(items, dim("or")) end
        for _, node in ipairs(altRow(alt, bind.seq)) do table.insert(items, node) end
    end
    return ui.row({ gap = 4, align = "center", width = width }, items)
end

----------------------------------------------------------------------------
-- Cards
----------------------------------------------------------------------------

local function sectionCard(section)
    -- The key column fits the widest row of this card (within limits).
    local width = 60
    for _, b in ipairs(section.binds) do
        local w = keysWidth(b)
        if #b.keys > 1 and w > MAX_KEYS_W and not sharedPrefix(b) then
            w = 0
            for _, alt in ipairs(b.keys) do w = math.max(w, altWidth(alt, b.seq)) end
        end
        width = math.max(width, w)
    end
    width = math.min(width, MAX_KEYS_W)

    local rows = {}
    for _, b in ipairs(section.binds) do
        local desc = {}
        if b.icon and b.icon ~= "" then
            table.insert(desc, ui.glyph({ name = b.icon, size = 14, color = "primary" }))
        end
        table.insert(desc, ui.label({ text = b.desc, fontSize = 13, color = "on_surface",
                                      flexGrow = 1, maxLines = 2 }))
        table.insert(rows, ui.row({ gap = 10, align = "center" }, {
            keysNode(b, width),
            ui.row({ gap = 8, align = "center", flexGrow = 1 }, desc),
        }))
    end

    local header = {}
    if section.icon and section.icon ~= "" then
        table.insert(header, ui.glyph({ name = section.icon, size = 16, color = "primary" }))
    end
    table.insert(header, ui.label({ text = section.title, fontSize = 14, fontWeight = "bold",
                                    color = "primary", flexGrow = 1 }))

    return ui.column({ width = COL_W, fill = "surface_container", radius = 14, padding = 14, gap = 9 }, {
        ui.row({ gap = 8, align = "center" }, header),
        ui.separator({ color = "outline_variant" }),
        ui.column({ gap = 7 }, rows),
    })
end

-- Split long sections, then spread the cards over the columns, balanced by height.
local function grid(sections)
    local cards = {}
    for _, s in ipairs(sections) do
        local n = #s.binds
        local parts = math.ceil(n / CHUNK)
        for p = 1, parts do
            local binds = {}
            for i = (p - 1) * CHUNK + 1, math.min(p * CHUNK, n) do table.insert(binds, s.binds[i]) end
            table.insert(cards, {
                title = parts > 1 and string.format("%s (%d/%d)", s.title, p, parts) or s.title,
                icon = s.icon, binds = binds,
            })
        end
    end

    local cols, heights = {}, {}
    for c = 1, COLUMNS do cols[c] = {}; heights[c] = 0 end
    for _, card in ipairs(cards) do
        local best = 1
        for c = 2, COLUMNS do if heights[c] < heights[best] then best = c end end
        table.insert(cols[best], sectionCard(card))
        heights[best] = heights[best] + #card.binds + 3
    end
    local nodes = {}
    for c = 1, COLUMNS do
        table.insert(nodes, ui.column({ gap = GAP, width = COL_W }, cols[c]))
    end
    return ui.row({ gap = GAP, align = "start" }, nodes)
end

----------------------------------------------------------------------------
-- Search
----------------------------------------------------------------------------

local function bindText(b)
    local parts = { b.desc }
    for _, alt in ipairs(b.keys) do table.insert(parts, table.concat(alt, " ")) end
    return string.lower(table.concat(parts, " "))
end

-- Every word of the query must appear in the row (description, keys, section or app name).
local function searchResults()
    local words = {}
    for w in string.gmatch(string.lower(query), "%S+") do table.insert(words, w) end
    local sections = {}
    for _, app in ipairs(APPS) do
        local d = data[app.id]
        if d then
            for _, s in ipairs(d.sections) do
                local hits = {}
                local context = string.lower(d.name .. " " .. s.title) .. " "
                for _, b in ipairs(s.binds) do
                    local text = context .. bindText(b)
                    local ok = true
                    for _, w in ipairs(words) do
                        if not string.find(text, w, 1, true) then ok = false; break end
                    end
                    if ok then table.insert(hits, b) end
                end
                if #hits > 0 then
                    table.insert(sections, { title = d.name .. " · " .. s.title, icon = d.icon, binds = hits })
                end
            end
        end
    end
    return sections
end

----------------------------------------------------------------------------
-- Panel
----------------------------------------------------------------------------

local function message(text, color)
    return ui.label({ text = text, fontSize = 13, color = color or "on_surface_variant", maxLines = 3 })
end

local function body()
    if query ~= "" then
        local results = searchResults()
        if #results == 0 then return message("No keybinds match “" .. query .. "”.") end
        return grid(results)
    end
    local app = APPS[current]
    local d = data[app.id]
    if d then return grid(d.sections) end
    if errors[app.id] then
        return message("Could not read these keybinds: " .. errors[app.id], "error")
    end
    return message(app.live and "Reading keybinds…" or "No keybinds found.")
end

local function render()
    local tabs = {}
    for i, app in ipairs(APPS) do
        local d = data[app.id]
        table.insert(tabs, ui.button({
            key = "tab-" .. app.id,
            text = d and d.name or app.id,
            glyph = d and d.icon or nil,
            controlSize = "sm",
            variant = (i == current and query == "") and "primary" or "ghost",
            onClick = function()
                current = i
                render()
            end,
        }))
    end
    if updating then table.insert(tabs, message("Updating…")) end

    panel.render(ui.column({ gap = 14, padding = 6, flexGrow = 1 }, {
        ui.row({ align = "center", gap = 10 }, {
            ui.glyph({ name = "keyboard", size = 22, color = "primary" }),
            ui.label({ text = "Keybindings", fontSize = 20, fontWeight = "bold", color = "on_surface" }),
            ui.spacer({ flexGrow = 1 }),
            ui.input({ key = "search", placeholder = "Search every app…", controlSize = "sm",
                       width = 340, focus = true, onChange = "onSearch" }),
            ui.label({ text = "Ctrl+Tab next app · Esc closes", fontSize = 12, color = "on_surface_variant" }),
            ui.button({ glyph = "x", variant = "ghost", onClick = "onCloseClicked" }),
        }),
        ui.row({ gap = 6, align = "center" }, tabs),
        ui.scroll({ key = "body-" .. (query ~= "" and "search" or APPS[current].id), flexGrow = 1 }, { body() }),
    }))
end

function onSearch(text)
    query = text or ""
    render()
end

function onKey(chord, pressed)
    if not pressed then return end
    if chord == "ctrl+tab" then
        current = current % #APPS + 1
    elseif chord == "ctrl+shift+tab" then
        current = (current - 2) % #APPS + 1
    end
    render()
end

function onOpen(_context)
    for _, app in ipairs(APPS) do load(app) end
    loadErrors()
    updating = true
    render()
    -- Re-read Neovim, Ghostty and Herdr in the background, then refresh.
    noctalia.runAsync({ PLUGIN .. "/keybinds-collect", "collect" }, function(_result)
        for _, app in ipairs(APPS) do
            if app.live then load(app) end
        end
        loadErrors()
        updating = false
        render()
    end)
end

function onCloseClicked()
    panel.close()
end
