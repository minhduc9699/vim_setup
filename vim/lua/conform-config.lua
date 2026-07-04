-- stevearc/conform.nvim: manual formatter runner.

local ok, conform = pcall(require, "conform")
if not ok then
  return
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

vim.keymap.set('n', '<Leader>cf', function()
  conform.format({ async = true, lsp_fallback = true })
end, { noremap = true, silent = true, desc = "Format buffer" })
