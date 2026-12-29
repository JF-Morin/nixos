# Join a Wi-Fi network from a QR code (the "WIFI:T:WPA;S:name;P:password;;"
# format that phones and routers show).
#
#   wifi-qr              scan with the webcam (a preview window opens; it closes on the first code)
#   wifi-qr clip         read the image in the clipboard (e.g. after a region screenshot)
#   wifi-qr FILE         read an image file

notify() {
    echo "$1"
    notify-send -a "Wi-Fi QR" -i network-wireless "$1" "${2:-}" 2>/dev/null || true
}

fail() {
    notify "Wi-Fi QR: $1" "${2:-}"
    exit 1
}

# Only look for QR codes (not barcodes), print the bare text.
zbar_opts=(--raw -q -Sdisable -Sqrcode.enable)

case "${1:-camera}" in
    camera)
        codes=$(zbarcam --oneshot "${zbar_opts[@]}") || fail "no code read from the camera"
        ;;
    clip)
        tmp=$(mktemp --suffix=.png)
        trap 'rm -f "$tmp"' EXIT
        wl-paste --type image/png > "$tmp" 2>/dev/null || fail "no image in the clipboard"
        codes=$(zbarimg "${zbar_opts[@]}" "$tmp") || fail "no QR code in the clipboard image"
        ;;
    -h|--help)
        echo "usage: wifi-qr [camera|clip|FILE]   (default: camera)"
        exit 0
        ;;
    *)
        [[ -f "$1" ]] || fail "no such file: $1"
        codes=$(zbarimg "${zbar_opts[@]}" "$1") || fail "no QR code in $1"
        ;;
esac

code=$(grep -m1 '^WIFI:' <<< "$codes") || fail "not a Wi-Fi QR code" "$codes"

# Fields are "K:value;" in any order. \ escapes ; , : " and \ inside values.
ssid="" pass="" auth="" hidden=""
store() {
    local key=${1%%:*} val=${1#*:}
    case "$key" in
        S) ssid=$val ;;
        P) pass=$val ;;
        T) auth=$val ;;
        H) hidden=$val ;;
    esac
}
body=${code#WIFI:} field="" esc=0
for ((i = 0; i < ${#body}; i++)); do
    c=${body:i:1}
    if ((esc)); then field+=$c; esc=0; continue; fi
    case "$c" in
        \\) esc=1 ;;
        \;) [[ -n "$field" ]] && store "$field"; field="" ;;
        *)  field+=$c ;;
    esac
done
[[ -n "$field" ]] && store "$field"

[[ -n "$ssid" ]] || fail "the QR code has no network name"

args=(device wifi connect "$ssid")
if [[ "${auth^^}" != "NOPASS" && -n "$pass" ]]; then
    args+=(password "$pass")
fi
if [[ "${hidden,,}" == "true" ]]; then
    args+=(hidden yes)
fi

notify "Connecting to $ssid…"
nmcli device wifi rescan 2>/dev/null || true   # fails if a scan just ran: harmless
sleep 2
if out=$(nmcli "${args[@]}" 2>&1); then
    notify "Connected to $ssid"
else
    fail "could not connect to $ssid" "$out"
fi
