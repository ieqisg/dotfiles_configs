vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.opt.termguicolors = true
vim.opt.ignorecase = true
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true
vim.opt.signcolumn = "yes"
vim.opt.clipboard = "unnamedplus"
vim.opt.guicursor = "a:block-Cursor"
vim.opt.expandtab = true
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.smartindent = true
vim.o.updatetime = 250

-- Cursor color (re-applied after every colorscheme load)
local cursor_color = { bg = "#5de4c7", fg = "#111318" } -- change these

vim.api.nvim_set_hl(0, "Cursor", cursor_color)
vim.api.nvim_create_autocmd("ColorScheme", {
  callback = function()
    vim.api.nvim_set_hl(0, "Cursor", cursor_color)
  end,
})
