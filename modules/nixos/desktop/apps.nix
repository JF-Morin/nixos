# System-wide desktop apps and app formats: file manager, Flatpak, AppImage.
{ ... }:

{
    # Luciole: Noctalia's file manager (tabs, split view, previews).
    # Trash and network folders use GVfs (below).
    programs.luciole.enable = true;

    # GVfs: lets file managers (Luciole) browse network shares, phones and trash.
    services.gvfs.enable = true;

    # Flatpak
    # Lets you install sandboxed apps from Flathub (`flatpak install ...`).
    services.flatpak.enable = true;

    # AppImage
    # Lets downloaded .AppImage files run directly, like on other Linux distributions.
    programs.appimage = {
        enable = true;
        binfmt = true;  # Run them by double-click or ./file.AppImage
    };
}
