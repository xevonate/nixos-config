local M = {}

function M.setup()
  -- [ Leader ] --
  vim.g.mapleader = " "
  vim.g.maplocalleader = " "
  vim.keymap.set("n", "<C-h>", "<C-w>h")
  vim.keymap.set("n", "<C-j>", "<C-w>j")
  vim.keymap.set("n", "<C-k>", "<C-w>k")
  vim.keymap.set("n", "<C-l>", "<C-w>l")

  -- [ Editor options ] --
  local opt = vim.opt
  opt.number         = true
  opt.relativenumber = true
  opt.tabstop        = 4
  opt.shiftwidth       = 4
  opt.expandtab      = true
  opt.smartindent    = true
  opt.ignorecase     = true
  opt.smartcase      = true
  opt.hlsearch       = true
  opt.termguicolors  = true
  opt.signcolumn     = "yes"
  opt.cursorline     = true
  opt.scrolloff      = 8
  opt.wrap           = false
  opt.splitright     = true
  opt.splitbelow     = true
  opt.undofile       = true
  opt.swapfile       = false
  opt.backup         = false
  opt.mouse          = "a"
  opt.clipboard      = "unnamedplus"
  opt.updatetime     = 150
  opt.showmode       = false
end


M.setup()

return M
