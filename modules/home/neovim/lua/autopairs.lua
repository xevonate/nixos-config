local M = {}

function M.setup()
  local status_ok, autopairs = pcall(require, "nvim-autopairs")
  if not status_ok then
    return
  end

  -- treesitter is optional (cfg.nvim.plugins)
  local use_ts = pcall(require, "nvim-treesitter")

  autopairs.setup({
    check_ts  = use_ts,
    fast_wrap = {},
  })
end


M.setup()

return M
