local M = {}


local function setup_rose_pine()
  require("rose-pine").setup({
    variant      = "auto",   -- auto, main, moon, dawn
    dark_variant = "main",   -- main, moon 

    dim_inactive_windows           = false,
    extend_background_behind_borders = true,

    enable = {
      terminal        = true,
      legacy_highlights = false,
      migrations      = true,
    },

    styles = {
      bold         = true,
      italic       = false,
      transparency = false,
    },

    groups = {
      border         = "muted",
      link           = "iris",
      panel          = "surface",

      error          = "love",
      hint           = "iris",
      info           = "foam",
      note           = "pine",
      todo           = "rose",
      warn           = "gold",

      git_add        = "foam",
      git_change     = "rose",
      git_delete     = "love",
      git_dirty      = "rose",
      git_ignore     = "muted",
      git_merge      = "iris",
      git_rename     = "pine",
      git_stage      = "iris",
      git_text       = "rose",
      git_untracked  = "subtle",

      h1 = "iris",
      h2 = "foam",
      h3 = "rose",
      h4 = "gold",
      h5 = "pine",
      h6 = "foam",
    },

    highlight_groups = {
      NormalFloat = { bg = "surface" },
      FloatBorder = { fg = "highlight_high", bg = "surface" },

      DiagnosticVirtualTextError = { fg = "love", bg = "love", blend = 10 },
      DiagnosticVirtualTextWarn  = { fg = "gold", bg = "gold", blend = 10 },
      DiagnosticVirtualTextInfo  = { fg = "foam", bg = "foam", blend = 10 },
      DiagnosticVirtualTextHint  = { fg = "iris", bg = "iris", blend = 10 },

      LspInlayHint = { fg = "muted", bg = "overlay", blend = 40 },

      Pmenu    = { fg = "subtle", bg = "surface" },
      PmenuSel = { fg = "text", bg = "highlight_med" },
    },
  })
end


local function apply_colorscheme()
  local ok, err = pcall(vim.cmd.colorscheme, "rose-pine")
  if not ok then
    vim.notify("Unable to load rose-pine: " .. tostring(err), vim.log.levels.WARN)
  end
end


function M.setup()
  setup_rose_pine()
  apply_colorscheme()
end

M.setup()

return M
