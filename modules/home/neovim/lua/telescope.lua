local M = {}

function M.setup()
  local status_ok, telescope = pcall(require, "telescope")
  if not status_ok then
    return
  end

  local actions_status_ok, actions = pcall(require, "telescope.actions")
  if not actions_status_ok then
    return
  end

  telescope.setup({
    defaults = {
      sorting_strategy = "ascending",
      layout_config    = { prompt_position = "top", preview_width = 0.55 },
      border           = true,
      borderchars      = { "─", "│", "─", "│", "╭", "╮", "╯", "╰" },
      mappings = {
        i = {
          ["<C-k>"] = actions.move_selection_previous,
          ["<C-j>"] = actions.move_selection_next,
          ["<C-q>"] = actions.send_to_qflist,
          ["<Esc>"] = actions.close,
        },
      },
    },
    pickers = {
      find_files = { hidden = true },
      live_grep  = { additional_args = { "--hidden" } },
    },
  })

  local fzf_ready = pcall(telescope.load_extension, "fzf")
  if not fzf_ready then
    vim.notify("[ telescope ]: fzf extension could not be loaded.", vim.log.levels.WARN)
  end

  -- Bindings
  local map = vim.keymap.set
  map("n", "<leader>ff", "<cmd>Telescope find_files<CR>",              { desc = "Find files"        })
  map("n", "<leader>fg", "<cmd>Telescope live_grep<CR>",               { desc = "Live grep"         })
  map("n", "<leader>fb", "<cmd>Telescope buffers<CR>",                 { desc = "Buffers"           })
  map("n", "<leader>fh", "<cmd>Telescope help_tags<CR>",               { desc = "Help tags"         })
  map("n", "<leader>fr", "<cmd>Telescope oldfiles<CR>",                { desc = "Recent files"      })
  map("n", "<leader>fd", "<cmd>Telescope diagnostics<CR>",             { desc = "Diagnostics"       })
  map("n", "<leader>fs", "<cmd>Telescope lsp_document_symbols<CR>",   { desc = "Document symbols"  })
  map("n", "<leader>fw", "<cmd>Telescope lsp_workspace_symbols<CR>",  { desc = "Workspace symbols" })
  map("n", "gr",         "<cmd>Telescope lsp_references<CR>",          { desc = "References"        })
end


M.setup()

return M
