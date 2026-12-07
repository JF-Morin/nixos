-- Colorscheme plugins. They load at startup (lazy = false) so Themery can
-- switch between them instantly. Add a plugin here, then its colorscheme
-- name to the list in themery.lua.
return {
  { "folke/tokyonight.nvim",    lazy = false, priority = 1000 },
  { "catppuccin/nvim",          name = "catppuccin", lazy = false, priority = 1000 },
  { "rebelot/kanagawa.nvim",    lazy = false, priority = 1000 },
  { "rose-pine/neovim",         name = "rose-pine", lazy = false, priority = 1000 },
  { "ellisonleao/gruvbox.nvim", lazy = false, priority = 1000 },
  { "navarasu/onedark.nvim",    lazy = false, priority = 1000 },
  { "gbprod/nord.nvim",         lazy = false, priority = 1000 },
}
