-- Insert gets a green bar and replace a red underline, while normal and visual keep the terminal block.
vim.opt.guicursor = table.concat({
  "n-v-c-sm:block",
  "i-ci-ve:ver30-ModeCursorInsert",
  "r-cr-o:hor30-ModeCursorReplace",
  "t:block-blinkon500-blinkoff500-TermCursor",
}, ",")

-- Colors follow the colorscheme, so an Omarchy theme change updates them.
local function define_highlights()
  local function color(group)
    return vim.api.nvim_get_hl(0, { name = group, link = false }).fg
  end
  vim.api.nvim_set_hl(0, "ModeCursorInsert", { bg = color("DiagnosticOk") })
  vim.api.nvim_set_hl(0, "ModeCursorReplace", { bg = color("DiagnosticError") })
end

vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("mode_cursor", { clear = true }),
  callback = define_highlights,
})

define_highlights()
