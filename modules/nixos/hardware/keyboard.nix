# Keyboard remaps, for every keyboard and everywhere (desktop, login screen, TTYs).
# keyd changes the keys before any program sees them.
{ ... }:

{
    services.keyd = {
        enable = true;
        keyboards.default = {
            ids = [ "*" ];  # Every keyboard
            settings = {
                # Caps Lock is Escape
                main = {
                    capslock = "esc";
                };
                # Shift + Caps Lock: the real Caps Lock
                shift = {
                    capslock = "capslock";
                };
            };
        };
    };
}
