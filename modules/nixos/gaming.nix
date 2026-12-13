# Gaming.
{ ... }:

{
    # Steam, with the system settings it needs (32-bit libraries, controllers, firewall).
    programs.steam.enable = true;
    #programs.steam.gamescopeSession = true;

    # GameMode: temporarily boosts performance while a game runs.
    programs.gamemode.enable = true;
}
