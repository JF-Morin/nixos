# Language, regional formats and time zone.
{ config, pkgs, sysConfig, ...} :
{

    # Set the time zone automatically from your location.
    services.automatic-timezoned.enable = true;

    # Main system language (from config/systems.nix).
    i18n.defaultLocale = sysConfig.system.locale;

    # French formats for addresses, units, money, paper size, numbers,
    # phone numbers and dates/times, while the interface stays in English.
    i18n.extraLocaleSettings = {
        LC_ADDRESS = "fr_FR.UTF-8";
        LC_IDENTIFICATION = "fr_FR.UTF-8";
        LC_MEASUREMENT = "fr_FR.UTF-8";
        LC_MONETARY = "fr_FR.UTF-8";
        LC_NAME = "fr_FR.UTF-8";
        LC_NUMERIC = "fr_FR.UTF-8";
        LC_PAPER = "fr_FR.UTF-8";
        LC_TELEPHONE = "fr_FR.UTF-8";
        LC_TIME = "fr_FR.UTF-8";
    };
}
