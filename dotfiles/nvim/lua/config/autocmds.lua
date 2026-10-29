-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Keep Neovim surfaces transparent so Kitty's background and opacity are used.
local transparent_groups = {
  "Normal",
  "NormalNC",
  "NormalFloat",
  "FloatBorder",
  "SignColumn",
  "EndOfBuffer",
  "MsgArea",
  "CursorLine",
  "CursorLineNr",
  "StatusLine",
  "StatusLineNC",
  "WinBar",
  "WinBarNC",
  "TabLine",
  "TabLineFill",
  "Pmenu",
  "PmenuSbar",
  "TelescopeNormal",
  "TelescopeBorder",
  "NeoTreeNormal",
  "NeoTreeNormalNC",
  "SnacksNormal",
  "SnacksNormalNC",
}

local function use_terminal_background()
  for _, group in ipairs(transparent_groups) do
    local highlight = vim.api.nvim_get_hl(0, { name = group, link = false })
    highlight.bg = nil
    highlight.ctermbg = nil
    vim.api.nvim_set_hl(0, group, highlight)
  end

  -- Lualine generates colorscheme-specific highlight group names at runtime.
  for group, highlight in pairs(vim.api.nvim_get_hl(0, {})) do
    if group:match("^lualine_") then
      highlight.bg = nil
      highlight.ctermbg = nil
      vim.api.nvim_set_hl(0, group, highlight)
    end
  end
end

local transparent_background = vim.api.nvim_create_augroup("transparent_background", { clear = true })

vim.api.nvim_create_autocmd("ColorScheme", {
  group = transparent_background,
  callback = use_terminal_background,
})

-- TokyoNight applies its highlights directly during LazyVim setup instead of
-- emitting ColorScheme, so apply transparency once more after startup.
vim.api.nvim_create_autocmd("User", {
  group = transparent_background,
  pattern = "LazyVimStarted",
  callback = use_terminal_background,
})

use_terminal_background()
