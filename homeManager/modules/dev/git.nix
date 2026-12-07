# Git: version control. Settings go to ~/.config/git/config.
{ config, pkgs, user,  ... }:

{
    programs.git = {
        enable = true;
        settings = {
            # Name and email written in your commits.
            user = {
                name  = "JF-Morin";
                email = user.email;
            };
            # Shortcuts, e.g. `git st` = `git status`.
            alias = {
                aa   = "add --all";
                ai   = "add -i";
                br   = "branch";
                bra  = "branch -a";
                brd  = "branch -d";
                brr  = "branch -r";
                ci   = "commit";
                cia  = "commit -a";
                cim  = "commit -m";
                ciam = "commit -am";
                cl   = "clone";
                f    = "fetch";
                fo   = "fetch origin";
                fu   = "fetch upstream";
                lg   = "log --oneline";
                lg2  = "log --oneline --graph --decorate";
                m    = "merge";
                ma   = "merge --abort";
                mc   = "merge --continue";
                mt   = "mergetool";
                co   = "checkout";
                cob  = "checkout -b";
                ps   = "push";
                psu  = "push -u";
                pl   = "pull";
                rb   = "rebase";
                rst  = "reset";
                st   = "status";
            };
            init.defaultBranch = "main";   # Branch name for new repositories
            core.editor         = "nvim";  # Editor for commit messages
            web.browser         = "brave"; # Browser for `git help --web`
            # Colours in git output.
            color = {
                ui     = "auto";
                branch = {
                    current = "yellow bold";
                    local   = "green bold";
                    remote  = "cyan bold";
                };
                diff = {
                    meta       = "yellow bold";
                    frag       = "magenta bold";
                    old        = "red bold";
                    new        = "green bold";
                    whitespace = "red reverse";
                };
                status = {
                    added     = "green bold";
                    changed   = "yellow bold";
                    untracked = "red bold";
                };
            };
            # Tools for viewing differences and fixing merge conflicts.
            diff.tool       = "vimdiff";
            difftool.prompt = false;          # Open without asking
            merge.tool          = "nvimdiff";
            merge.conflictstyle = "zdiff3";   # Conflicts also show the original text
            mergetool = {
                prompt     = false;
                keepBackup = false;           # Don't leave *.orig files behind
            };
        };
    };
}
