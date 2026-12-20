local M = {}

function M.setup()
  local status_ok, gitsigns = pcall(require, "gitsigns")
  if not status_ok then
    return
  end

  gitsigns.setup({
    signs = {
      add          = { text = "┃" },
      change       = { text = "┃" },
      delete       = { text = "_" },
      topdelete    = { text = "‾" },
      changedelete = { text = "~" },
      untracked    = { text = "┆" },
    },
    signcolumn  = true,
    numhl       = false,
    linehl      = false,
    word_diff   = false,
    current_line_blame = false,
    current_line_blame_opts = {
      virt_text     = true,
      virt_text_pos = "eol",
      delay         = 300,
    },
    preview_config = {
      border = "rounded",
      style  = "minimal",
      relative = "cursor",
      row = 1,
      col = 1,
    },
    on_attach = function(bufnr)
      local gs  = require("gitsigns")
      local map = vim.keymap.set

      local function opts(desc)
        return { buffer = bufnr, desc = desc }
      end

      -- navigation
      map("n", "]c", function()
        if vim.wo.diff then return "]c" end
        vim.schedule(gs.next_hunk)
        return "<Ignore>"
      end, { buffer = bufnr, expr = true, desc = "Next hunk" })

      map("n", "[c", function()
        if vim.wo.diff then return "[c" end
        vim.schedule(gs.prev_hunk)
        return "<Ignore>"
      end, { buffer = bufnr, expr = true, desc = "Previous hunk" })

      -- stage / reset
      map("n", "<leader>hs", gs.stage_hunk,   opts("Stage hunk"))
      map("v", "<leader>hs", function() gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, opts("Stage hunk"))
      map("n", "<leader>hr", gs.reset_hunk,   opts("Reset hunk"))
      map("v", "<leader>hr", function() gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, opts("Reset hunk"))
      map("n", "<leader>hS", gs.stage_buffer, opts("Stage buffer"))
      map("n", "<leader>hR", gs.reset_buffer, opts("Reset buffer"))
      map("n", "<leader>hu", gs.undo_stage_hunk, opts("Undo stage hunk"))

      -- preview / blame
      map("n", "<leader>hp", gs.preview_hunk,        opts("Preview hunk"))
      map("n", "<leader>hb", gs.toggle_current_line_blame, opts("Toggle line blame"))
      map("n", "<leader>hd", gs.diffthis,            opts("Diff this"))

      -- text object for hunks (e.g. dih to delete inner hunk)
      map({ "o", "x" }, "ih", gs.select_hunk, opts("Select hunk"))
    end,
  })
end


M.setup()

return M
