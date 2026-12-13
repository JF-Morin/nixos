# Docker: runs apps in containers (starts at boot).
# Admin users get the "docker" group (core/users.nix).
{ ... }:

{
    virtualisation.docker.enable = true;
}
