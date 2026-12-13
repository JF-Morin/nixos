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

    -- Every installed colorscheme (all variants), except the ones that ship
    -- with Neovim. Built at startup, so restart after adding a theme plugin.
    local builtin = {}
    for _, f in ipairs(vim.fn.globpath(vim.env.VIMRUNTIME, "colors/*", false, true)) do
      builtin[vim.fn.fnamemodify(f, ":t:r")] = true
    end
    local themes = vim.tbl_filter(function(name)
      return not builtin[name]
    end, vim.fn.getcompletion("", "color"))

    require("themery").setup({
      themes = themes,
      livePreview = true,
    })
  end,
}
