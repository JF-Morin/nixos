# Neovim editor. Its Lua configuration lives in dotfiles/nvim (linked below).
{ config, pkgs, lib, ... }:

let
  # Treesitter parsers (syntax highlighting per language), built by Nix.
  g = pkgs.vimPlugins.nvim-treesitter.grammarPlugins;

  # Languages beyond the 7 Neovim ships built-in
  # (c, lua, markdown, markdown_inline, query, vim, vimdoc are already bundled).
  # luadoc / luap / printf are injected by the Lua parser for doc-comments and
  # pattern/format strings — they must be present or the highlighter crashes.
  extraParsers = [
    "bash" "c_sharp" "cpp" "css" "csv" "dart" "dockerfile"
    "go" "html" "http" "javascript" "json"
    "luadoc" "luap" "nix" "printf" "python"
    "regex" "rust" "scss" "sql" "svelte"
    "tsx" "typst" "typescript" "vue" "xml" "yaml" "zig"
  ];
in
{
  home.packages = with pkgs; [
    neovim
    ripgrep  # live grep (snacks, telescope)
    fd       # file finder
  ];

  # Nix-compiled parsers, always ABI-compatible with the installed Neovim.
  # treesitter.lua prepends stdpath('data')/nix-ts-parsers to runtimepath so
  # Neovim finds these .so files as parser/<lang>.so.
  xdg.dataFile = builtins.listToAttrs (map (lang: {
    name  = "nvim/nix-ts-parsers/parser/${lang}.so";
    value.source = "${g.${lang}}/parser/${lang}.so";
  }) extraParsers);

  # Default editor for the terminal (git, sudoedit, ...).
  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
  };

  # Typing vi or vim opens Neovim.
  home.shellAliases = {
    vi  = "nvim";
    vim = "nvim";
  };

  # ~/.config/nvim links to dotfiles/nvim in the repo (not a copy in the Nix
  # store), so the Lua files stay editable without a rebuild and lazy.nvim can
  # update lazy-lock.json there.
  xdg.configFile."nvim" = {
    source = config.lib.file.mkOutOfStoreSymlink "${config.my.flakePath}/dotfiles/nvim";
    force = true;  # replace the link made by hand before this was managed
  };
}
