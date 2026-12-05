local M = {}

function M.setup()
  local status_ok, autopairs = pcall(require, "nvim-autopairs")
  if not status_ok then
    return
  end

  local has_treesitter = pcall(require, "nvim-treesitter")
  local use_ts = true

  if not has_treesitter then
    use_ts = false

    vim.notify(
      "[ autopairs ]: nvim-treesitter not found. Falling back to basic mode.",
      vim.log.levels.WARN
    )
  end

  autopairs.setup({
    check_ts  = use_ts,
    fast_wrap = {},
  })
end


M.setup()

return M
