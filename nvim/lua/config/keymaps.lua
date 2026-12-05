-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- fff.nvim as the picker (overrides LazyVim/snacks picker defaults).
-- Deferred one tick so it wins regardless of VeryLazy handler/plugin load order.
vim.schedule(function()
  local function fff(fn)
    return function()
      require("fff")[fn]()
    end
  end

  vim.keymap.set("n", "<leader><space>", fff("find_files"), { desc = "Find Files (fff)" })
  vim.keymap.set("n", "<leader>ff", fff("find_files"), { desc = "Find Files (fff)" })
  vim.keymap.set("n", "<leader>/", fff("live_grep"), { desc = "Grep (fff)" })
  vim.keymap.set("n", "<leader>sg", fff("live_grep"), { desc = "Grep (fff)" })
  vim.keymap.set({ "n", "x" }, "<leader>sw", fff("live_grep_under_cursor"), { desc = "Grep Word/Selection (fff)" })
  vim.keymap.set("n", "<leader>fz", function()
    require("fff").live_grep({ grep = { modes = { "fuzzy", "plain" } } })
  end, { desc = "Fuzzy Grep (fff)" })
end)

-- Alt+M cycles NeoTree: open at 15% -> expand to 95% (both focused) -> close and go back to the previous window.
local NEOTREE_WIDTH_RATIO = 0.15
local NEOTREE_BIG_WIDTH_RATIO = 0.95
local neotree_prev_win

local function neotree_win()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "neo-tree" then
      return win
    end
  end
end

local function set_width(win, ratio)
  vim.api.nvim_win_set_width(win, math.floor(vim.o.columns * ratio))
  -- Redraw now instead of waiting for neo-tree's 500ms resize timer.
  local state = require("neo-tree.sources.manager").get_state_for_window(win)
  if state then
    state.win_width = require("neo-tree.utils").get_inner_win_width(win)
    require("neo-tree.ui.renderer").redraw(state)
  end
end

vim.keymap.set("n", "<M-m>", function()
  local win = neotree_win()
  if vim.api.nvim_get_current_win() ~= win then
    neotree_prev_win = vim.api.nvim_get_current_win()
  end

  if not win then
    vim.cmd("Neotree focus")
    set_width(vim.api.nvim_get_current_win(), NEOTREE_WIDTH_RATIO)
  elseif vim.api.nvim_win_get_width(win) < vim.o.columns * 0.5 then
    vim.api.nvim_set_current_win(win)
    set_width(win, NEOTREE_BIG_WIDTH_RATIO)
  else
    vim.cmd("Neotree close")
    if neotree_prev_win and vim.api.nvim_win_is_valid(neotree_prev_win) then
      vim.api.nvim_set_current_win(neotree_prev_win)
    end
  end
end, { desc = "NeoTree: 15% -> 95% -> close" })

-- Terminal mode: a quick double <Esc> is the way to go from insert to normal mode.
-- The default <C-\><C-n> is disabled (mapped to <Nop>) so it no longer works.
-- (Snacks terminals have their own 200ms buffer-local double <Esc>, which takes
-- precedence; this makes it work in plain `:terminal` buffers too.)
vim.keymap.set("t", "<C-\\><C-n>", "<Nop>", { desc = "Disabled (use <Esc><Esc>)" })
vim.keymap.set("t", "<Esc><Esc>", [[<C-\><C-n>]], { desc = "Terminal: exit to normal mode" })

-- Alt+T cycles a terminal in a bottom split under the main editor window (not under the file tree):
--   1st press: open it small (~20% of the screen height)
--   2nd press: expand it to ~90% of the screen height
--   3rd press: close it (only the code window remains); the shell keeps running in a hidden
--              buffer, so the next press reopens the same session.
local TERM_HEIGHT_RATIO = 0.20
local TERM_BIG_HEIGHT_RATIO = 0.90

local function is_floating(win)
  return vim.api.nvim_win_get_config(win).relative ~= ""
end

local function buftype(win)
  return vim.bo[vim.api.nvim_win_get_buf(win)].buftype
end

local function small_height()
  return math.max(3, math.floor(vim.o.lines * TERM_HEIGHT_RATIO))
end

local function find_term_win()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if not is_floating(win) and buftype(win) == "terminal" then
      return win
    end
  end
end

-- The current window if it is a normal file window, else the widest non-terminal one.
local function editor_win()
  local cur = vim.api.nvim_get_current_win()
  if buftype(cur) == "" then
    return cur
  end
  local best
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if
      not is_floating(win)
      and buftype(win) ~= "terminal"
      and (not best or vim.api.nvim_win_get_width(win) > vim.api.nvim_win_get_width(best))
    then
      best = win
    end
  end
  return best or cur
end

-- A terminal buffer that is not displayed in any window but whose shell is still alive.
local function hidden_term_buf()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buftype == "terminal" and vim.fn.bufwinid(buf) == -1 then
      return buf
    end
  end
end

-- When the shell exits (e.g. `exit`), drop its buffer so a dead terminal is never reopened.
vim.api.nvim_create_autocmd("TermClose", {
  group = vim.api.nvim_create_augroup("term_toggle", { clear = true }),
  callback = function(args)
    vim.schedule(function()
      if vim.api.nvim_buf_is_valid(args.buf) then
        vim.api.nvim_buf_delete(args.buf, { force = true })
      end
    end)
  end,
})

vim.keymap.set({ "n", "t" }, "<M-t>", function()
  local win = find_term_win()
  if win then
    local small = small_height()
    if vim.api.nvim_win_get_height(win) > small + 1 then
      -- Expanded -> close (the buffer is hidden, the shell keeps running).
      vim.cmd("stopinsert")
      vim.api.nvim_win_close(win, false)
    else
      -- Small -> expanded (90%).
      vim.api.nvim_win_set_height(win, math.floor(vim.o.lines * TERM_BIG_HEIGHT_RATIO))
      vim.api.nvim_set_current_win(win)
    end
    return
  end

  -- Closed -> open small, reusing the hidden terminal if there is one.
  local hidden = hidden_term_buf()
  vim.api.nvim_set_current_win(editor_win())
  vim.cmd("belowright " .. small_height() .. "split")
  if hidden then
    vim.api.nvim_win_set_buf(0, hidden)
  else
    vim.cmd("terminal")
  end
  vim.bo.bufhidden = "hide"
end, { desc = "Terminal: open small -> 90% -> close" })
