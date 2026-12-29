--!nonstrict
-- Control-center tile: join a Wi-Fi network from a QR code (pkgs/scripts/wifi-qr.sh).
-- Click: scan with the webcam. Right-click: read the clipboard image (after a region screenshot).
-- @wifiQr@ is replaced with the script's store path by noctalia.nix.

local busy = false

local function render()
    shortcut.setLabel(if busy then "Scanning…" else "Wi-Fi QR")
    shortcut.setIcon("qrcode")
    shortcut.setActive(busy)
    shortcut.setEnabled(true)
end

local function run(mode)
    if busy then return end
    busy = true
    render()
    -- The script shows its own notifications; the callback only resets the tile.
    noctalia.runAsync({ "@wifiQr@", mode }, function()
        busy = false
        render()
    end, 60000)
end

render()

function onClick()
    run("camera")
end

function onRightClick()
    run("clip")
end
