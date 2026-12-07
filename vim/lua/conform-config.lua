-- vim/lua/conform-config.lua
-- stevearc/conform.nvim: dedicated formatter runner (prettier/black/rustfmt/stylua)
-- for the project's TS/JS/Python/Rust/Lua stack. Manual-only by design: no
-- format_on_save hook here.

local ok, conform = pcall(require, "conform")
if not ok then
  return -- plugin not installed yet (e.g. first PlugInstall run); skip quietly
end

conform.setup({
  formatters_by_ft = {
    javascript = { "prettier" },
    javascriptreact = { "prettier" },
    typescript = { "prettier" },
    typescriptreact = { "prettier" },
    json = { "prettier" },
    css = { "prettier" },
    scss = { "prettier" },
    html = { "prettier" },
    python = { "black" },
    rust = { "rustfmt" },
    lua = { "stylua" },
  },
})

-- <leader>f is already a which-key GROUP ("Find (Telescope)", see
-- whichkey-config.lua) with <leader>ff/fg/fb/fh/fr/fs underneath it, so a
-- leaf mapping directly on <leader>f gets shadowed by that group's popup.
-- <leader>cf avoids the collision. Global (not LSP-attach-gated): works for
-- filetypes with no LSP server too (e.g. lua/stylua).
vim.keymap.set('n', '<Leader>cf', function()
  conform.format({ async = true, lsp_fallback = true })
end, { noremap = true, silent = true, desc = "Format buffer (conform.nvim, LSP fallback)" })
