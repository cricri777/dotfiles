-- Use the active Omarchy theme when present, otherwise keep LazyVim's default colorscheme.
local omarchy_theme = vim.fn.expand("~/.local/state/omarchy/current/theme/neovim.lua")
if vim.fn.filereadable(omarchy_theme) == 1 then
  return dofile(omarchy_theme)
end
return {}
