-- indent-blankline.nvim v3: indent guides, scope, and shared rainbow palette.

local ok, ibl = pcall(require, "ibl")
if not ok then
  return
end

local hooks = require("ibl.hooks")

local rainbow = {
  "TokyoRainbowRed",
  "TokyoRainbowOrange",
  "TokyoRainbowYellow",
  "TokyoRainbowGreen",
  "TokyoRainbowCyan",
  "TokyoRainbowBlue",
  "TokyoRainbowViolet",
}

vim.g.rainbow_delimiters = { highlight = rainbow }

hooks.register(hooks.type.HIGHLIGHT_SETUP, function()
  vim.api.nvim_set_hl(0, "TokyoRainbowRed", { fg = "#f7768e" })
  vim.api.nvim_set_hl(0, "TokyoRainbowOrange", { fg = "#ff9e64" })
  vim.api.nvim_set_hl(0, "TokyoRainbowYellow", { fg = "#e0af68" })
  vim.api.nvim_set_hl(0, "TokyoRainbowGreen", { fg = "#9ece6a" })
  vim.api.nvim_set_hl(0, "TokyoRainbowCyan", { fg = "#7dcfff" })
  vim.api.nvim_set_hl(0, "TokyoRainbowBlue", { fg = "#7aa2f7" })
  vim.api.nvim_set_hl(0, "TokyoRainbowViolet", { fg = "#bb9af7" })
end)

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
