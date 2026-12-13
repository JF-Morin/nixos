# NAS (SMB) shares to connect for every user.
# Each one appears as ~/nasty/<name> (see modules/nixos/services/nas.nix).
#   name    = the share's name on the server, also used as the local folder name
#   address = the server's IP address
[
    { name = "appdata"; address = "192.168.1.69"; }
    { name = "photo_video"; address = "192.168.1.69"; }
    { name = "media"; address = "192.168.1.69"; }
    { name = "documents"; address = "192.168.1.69"; }
]
