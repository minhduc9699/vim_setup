-- markdown-preview.nvim configuration.

vim.g.mkdp_auto_start = 0
vim.g.mkdp_auto_close = 0

vim.keymap.set('n', '<Leader>mp', '<Plug>MarkdownPreviewToggle', { noremap = true })
vim.keymap.set('n', '<Leader>mr', '<Plug>MarkdownPreviewRefresh', { noremap = true })
vim.keymap.set('n', '<Leader>ms', '<Plug>MarkdownPreviewStop', { noremap = true })
