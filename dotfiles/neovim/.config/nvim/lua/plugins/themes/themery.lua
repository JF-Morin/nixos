-- Theme switcher: <leader>ut opens a picker with live preview.
-- The chosen theme is saved and restored on the next start.
return {
  "zaldih/themery.nvim",
  lazy = false,
  priority = 999, -- after the colorscheme plugins
  keys = {
    { "<leader>ut", "<cmd>Themery<cr>", desc = "Theme switcher" },
  },
  config = function()
    -- Fallback used until a theme has been picked in Themery
    pcall(vim.cmd.colorscheme, "tokyonight-night")

    require("themery").setup({
      themes = {
        "tokyonight-night",
        "tokyonight-storm",
        "tokyonight-moon",
        "catppuccin-mocha",
        "catppuccin-macchiato",
        "catppuccin-frappe",
        "kanagawa-wave",
        "kanagawa-dragon",
        "rose-pine-main",
        "rose-pine-moon",
        "gruvbox",
        "onedark",
        "nord",
      },
      livePreview = true,
    })
  end,
}
