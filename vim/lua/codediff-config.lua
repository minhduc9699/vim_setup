-- vim/lua/codediff-config.lua
-- Side-by-side review of working-tree changes, mainly for checking what a coding
-- agent changed before committing. Opens in its own tab; `q` closes it.
-- The diff library is downloaded automatically on first :CodeDiff.

local ok, codediff = pcall(require, 'codediff')
if not ok then
  return
end

codediff.setup({
  explorer = {
    view_mode = 'tree', -- folders instead of a flat list; easier with many changed files
    width = 50,
  },
})

vim.keymap.set('n', '<leader>dv', '<cmd>CodeDiff<CR>', { desc = 'Diff view: all changes' })
vim.keymap.set('n', '<leader>dh', '<cmd>CodeDiff history %<CR>', { desc = 'Diff view: file history' })
vim.keymap.set('n', '<leader>dH', '<cmd>CodeDiff history<CR>', { desc = 'Diff view: repo history' })
