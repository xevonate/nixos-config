local M = {}

function M.setup()
	-- [ Leader ] --
	vim.g.mapleader = " "
	vim.g.maplocalleader = " "
	vim.keymap.set("n", "<C-h>", "<C-w>h")
	vim.keymap.set("n", "<C-j>", "<C-w>j")
	vim.keymap.set("n", "<C-k>", "<C-w>k")
	vim.keymap.set("n", "<C-l>", "<C-w>l")

	-- [ Clipboard ] --
	-- Ctrl+Shift+C copies the selection; it does nothing outside visual mode.
	-- Ctrl+Shift+V is handled by the terminal itself (pastes text).
	vim.keymap.set({ "n", "i", "c" }, "<C-S-c>", "<Nop>")
	vim.keymap.set("x", "<C-S-c>", '"+y')

	-- [ Editor options ] --
	local opt = vim.opt
	opt.number = true
	opt.relativenumber = true
	opt.tabstop = 2
	opt.shiftwidth = 2
	opt.expandtab = true
	opt.smartindent = true
	opt.ignorecase = true
	opt.smartcase = true
	opt.hlsearch = true
	opt.termguicolors = true
	opt.signcolumn = "yes"
	opt.cursorline = true
	opt.scrolloff = 8
	opt.wrap = false
	opt.splitright = true
	opt.splitbelow = true
	opt.undofile = true
	opt.swapfile = false
	opt.backup = false
	opt.mouse = "a"
	opt.clipboard = "unnamedplus"
	opt.updatetime = 150
	opt.showmode = false
end

M.setup()

return M
