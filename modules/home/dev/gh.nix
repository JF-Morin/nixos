# GitHub command line (`gh`): pull requests, issues, login.
{ config, pkgs, user, ... }:

{
    programs.gh = {
        enable = true;
        # Git uses your `gh auth login` to push/pull from GitHub (no password prompts).
        gitCredentialHelper.enable = true;
    };
}
