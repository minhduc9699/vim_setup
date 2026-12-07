-- vim/lua/indent-blankline-config.lua
-- indent-blankline.nvim (v3): indent guides with rainbow (multi-color) levels
-- and active-scope highlighting. Replaces the old vimscript Yggdroot/indentLine.
--
-- Rainbow recipe (per the ibl docs): declare highlight groups, register them on
-- the HIGHLIGHT_SETUP hook so they survive a `:colorscheme` change, then feed the
-- same group list to the indent guides, the scope, and -- via vim.g.rainbow_delimiters
-- -- HiPhish/rainbow-delimiters.nvim's brackets, so all three share one palette.
-- Colors track the Tokyo Night palette to match `colorscheme tokyonight-storm`.

local ok, ibl = pcall(require, "ibl")
if not ok then
  return -- plugin not installed yet (e.g. first PlugInstall run); skip quietly
end

local hooks = require("ibl.hooks")

-- Indent depth cycles through these groups, giving each level its own color.
local rainbow = {
  "TokyoRainbowRed",
  "TokyoRainbowOrange",
  "TokyoRainbowYellow",
  "TokyoRainbowGreen",
  "TokyoRainbowCyan",
  "TokyoRainbowBlue",
  "TokyoRainbowViolet",
}

-- rainbow-delimiters.nvim reuses the exact same groups, so bracket colors line up
-- with the indent/scope rainbow. (The plugin auto-enables per treesitter parser
-- and needs no setup() call -- just this global config table.)
vim.g.rainbow_delimiters = { highlight = rainbow }

-- Define the colors on a hook so they re-apply after any colorscheme load.
hooks.register(hooks.type.HIGHLIGHT_SETUP, function()
  vim.api.nvim_set_hl(0, "TokyoRainbowRed", { fg = "#f7768e" })
  vim.api.nvim_set_hl(0, "TokyoRainbowOrange", { fg = "#ff9e64" })
  vim.api.nvim_set_hl(0, "TokyoRainbowYellow", { fg = "#e0af68" })
  vim.api.nvim_set_hl(0, "TokyoRainbowGreen", { fg = "#9ece6a" })
  vim.api.nvim_set_hl(0, "TokyoRainbowCyan", { fg = "#7dcfff" })
  vim.api.nvim_set_hl(0, "TokyoRainbowBlue", { fg = "#7aa2f7" })
  vim.api.nvim_set_hl(0, "TokyoRainbowViolet", { fg = "#bb9af7" })
end)

-- Color the scope marker to match the rainbow level it sits on.
hooks.register(hooks.type.SCOPE_HIGHLIGHT, hooks.builtin.scope_highlight_from_extmark)

ibl.setup({
  indent = {
    char = "│",
    highlight = rainbow,
  },
  scope = {
    enabled = true,
    highlight = rainbow,
    show_start = true,
    show_end = true,
  },
  exclude = {
    filetypes = {
      "help",
      "markdown",
      "dashboard",
      "lazy",
      "mason",
      "nerdtree",
      "NvimTree",
      "TelescopePrompt",
      "tagbar",
    },
  },
})
