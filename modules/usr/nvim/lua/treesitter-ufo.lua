local M = {}

function M.setup()
  vim.o.foldcolumn     = "0"
  vim.o.foldlevel      = 99
  vim.o.foldlevelstart = 99
  vim.o.foldenable     = true

  local ts_status, ts_config = pcall(require, "nvim-treesitter.config")
  if ts_status then
    ts_config.setup({
      highlight = { enable = true },
      indent    = { enable = true },
    })
  else
    vim.notify("[ treesitter ]: Plugin not found.", vim.log.levels.WARN)
  end

  local ufo_status, ufo = pcall(require, "ufo")
  if not ufo_status then
    return
  end

  ufo.setup({
    provider_selector = function(_, filetype, _)
      local map = {
        c   = { "lsp", "treesitter" },
        cpp = { "lsp", "treesitter" },
        lua = { "treesitter" },
      }
      return map[filetype] or { "treesitter", "indent" }
    end,

    fold_virt_text_handler = function(virtText, lnum, endLnum, width, truncate)
      local newVirtText = {}
      local suffix = ("  ↙ %d lines"):format(endLnum - lnum)
      local sufWidth = vim.fn.strdisplaywidth(suffix)
      local targetWidth = width - sufWidth
      local curWidth = 0
      for _, chunk in ipairs(virtText) do
        local chunkText = chunk[1]
        local chunkWidth = vim.fn.strdisplaywidth(chunkText)
        if targetWidth > curWidth + chunkWidth then
          table.insert(newVirtText, chunk)
        else
          chunkText = truncate(chunkText, targetWidth - curWidth)
          table.insert(newVirtText, { chunkText, chunk[2] })
          chunkWidth = vim.fn.strdisplaywidth(chunkText)
          if curWidth + chunkWidth < targetWidth then
            suffix = suffix .. (" "):rep(targetWidth - curWidth - chunkWidth)
          end
          break
        end
        curWidth = curWidth + chunkWidth
      end
      table.insert(newVirtText, { suffix, "MoreMsg" })
      return newVirtText
    end,
  })

  -- Bindings
  vim.keymap.set("n", "zR", ufo.openAllFolds,  { desc = "Open all folds" })
  vim.keymap.set("n", "zM", ufo.closeAllFolds, { desc = "Close all folds" }) -- mały fix opisu przy okazji ;)
end


M.setup()

return M
