-- `nvim <dir>` (e.g. from yazi) should make that directory the cwd, not its parent.
if vim.fn.argc() == 1 and vim.fn.isdirectory(vim.fn.argv(0)) == 1 then
  vim.cmd.cd(vim.fn.fnameescape(vim.fn.argv(0)))
end

-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")

-- Use 4 spaces for tabs and indentation
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.filetype.plugin = true
vim.opt.autoindent = true
