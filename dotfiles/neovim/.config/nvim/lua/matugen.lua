 local M = {}

function M.setup()
  require('base16-colorscheme').setup({
    base00 = '#303643',
    base01 = '#2e3440',
    base02 = '#3b4252',
    base03 = '#6f7d98',
    base04 = '#d8dee9',
    base05 = '#d8dee9',
    base06 = '#d8dee9',
    base07 = '#d8dee9',
    base08 = '#bf616a',
    base09 = '#b48ead',
    base0A = '#81a1c1',
    base0B = '#88c0d0',
    base0C = '#226e83',
    base0D = '#612e58',
    base0E = '#25486b',
    base0F = '#daecf1',
  })
end

if _G.__matugen_signal then
  _G.__matugen_signal:stop()
  _G.__matugen_signal:close()
end

local signal = vim.uv.new_signal()
_G.__matugen_signal = signal
signal:start(
  'sigusr1',
  vim.schedule_wrap(function()
    package.loaded['matugen'] = nil
    require('matugen').setup()
  end)
)

return M
