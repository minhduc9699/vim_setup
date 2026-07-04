-- Fugitive git conflict resolution helpers.

vim.keymap.set('n', '<leader>gd', ':Gvdiffsplit!<CR>', {
  noremap = true,
  silent = true,
  desc = 'Conflict: open 3-way diff',
})

vim.keymap.set('n', '<leader>gh', ':diffget //2<CR>', {
  noremap = true,
  silent = true,
  desc = 'Conflict: take ours',
})

vim.keymap.set('n', '<leader>gl', ':diffget //3<CR>', {
  noremap = true,
  silent = true,
  desc = 'Conflict: take theirs',
})

local function take_both()
  local buf = 0
  local cursor = vim.api.nvim_win_get_cursor(0)[1]
  local total = vim.api.nvim_buf_line_count(buf)

  local function getline(n)
    return vim.api.nvim_buf_get_lines(buf, n - 1, n, false)[1] or ''
  end

  local start_l
  for i = cursor, 1, -1 do
    local line = getline(i)
    if line:match('^<<<<<<<') then
      start_l = i
      break
    end
    if line:match('^>>>>>>>') and i ~= cursor then
      vim.notify('Not inside a conflict', vim.log.levels.WARN)
      return
    end
  end

  if not start_l then
    vim.notify('No conflict found at cursor', vim.log.levels.WARN)
    return
  end

  local sep_l, end_l
  for i = start_l + 1, total do
    local line = getline(i)
    if line:match('^=======') and not sep_l then
      sep_l = i
    elseif line:match('^>>>>>>>') then
      end_l = i
      break
    end
  end

  if not (sep_l and end_l) then
    vim.notify('Malformed conflict', vim.log.levels.WARN)
    return
  end

  vim.api.nvim_buf_set_lines(buf, end_l - 1, end_l, false, {})
  vim.api.nvim_buf_set_lines(buf, sep_l - 1, sep_l, false, {})
  vim.api.nvim_buf_set_lines(buf, start_l - 1, start_l, false, {})
end

vim.keymap.set('n', '<leader>gb', take_both, {
  noremap = true,
  silent = true,
  desc = 'Conflict: take both',
})

vim.keymap.set('n', '<leader>gs', ':Gwrite<CR>', {
  noremap = true,
  silent = true,
  desc = 'Conflict: write and stage file',
})
