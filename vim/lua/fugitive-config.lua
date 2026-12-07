-- Fugitive git conflict resolution
-- VSCode-style 3-way merge keymaps under the <leader>g "Git" group.
-- (The <leader>g group label is registered in whichkey-config.lua.)
--
-- Conflict workflow:
--   1. <leader>gd  open the 3-way merge diff for the conflicted file
--   2. on each conflict (jump with ]c / [c) pick a side:
--        <leader>gh  take the LEFT  (//2 = ours / current / HEAD)
--        <leader>gl  take the RIGHT (//3 = theirs / incoming)
--        <leader>gb  take BOTH (keeps ours then theirs, drops the markers)
--      or edit the middle buffer by hand for any other combination
--   3. <leader>gs  write + git-add the resolved file, then :only to close splits

-- Open the 3-way merge diff (ours | working | theirs)
vim.keymap.set('n', '<leader>gd', ':Gvdiffsplit!<CR>', {
  noremap = true,
  silent = true,
  desc = 'Conflict: open 3-way diff',
})

-- Accept Current Change (ours / HEAD, the left pane)
vim.keymap.set('n', '<leader>gh', ':diffget //2<CR>', {
  noremap = true,
  silent = true,
  desc = 'Conflict: take ours (left)',
})

-- Accept Incoming Change (theirs / merging-in, the right pane)
vim.keymap.set('n', '<leader>gl', ':diffget //3<CR>', {
  noremap = true,
  silent = true,
  desc = 'Conflict: take theirs (right)',
})

-- Accept Both Changes: keep ours + theirs, remove the conflict markers
-- around the cursor's conflict. Works on the middle/working buffer (the one
-- that still carries the <<<<<<< ======= >>>>>>> markers).
local function take_both()
  local buf = 0
  local cursor = vim.api.nvim_win_get_cursor(0)[1] -- 1-indexed line
  local total = vim.api.nvim_buf_line_count(buf)
  local function getline(n)
    return vim.api.nvim_buf_get_lines(buf, n - 1, n, false)[1] or ''
  end

  -- Find the conflict start (<<<<<<<) at or above the cursor.
  local start_l
  for i = cursor, 1, -1 do
    local l = getline(i)
    if l:match('^<<<<<<<') then
      start_l = i
      break
    end
    -- Hitting an end marker above (and not on it) means we're not in a conflict.
    if l:match('^>>>>>>>') and i ~= cursor then
      vim.notify('Not inside a conflict', vim.log.levels.WARN)
      return
    end
  end
  if not start_l then
    vim.notify('No conflict found at cursor', vim.log.levels.WARN)
    return
  end

  -- Find the separator (=======) and end (>>>>>>>) below the start.
  local sep_l, end_l
  for i = start_l + 1, total do
    local l = getline(i)
    if l:match('^=======') and not sep_l then
      sep_l = i
    elseif l:match('^>>>>>>>') then
      end_l = i
      break
    end
  end
  if not (sep_l and end_l) then
    vim.notify('Malformed conflict (missing ===== or >>>>>)', vim.log.levels.WARN)
    return
  end

  -- Delete bottom-up so earlier line numbers stay valid: end, separator, start.
  vim.api.nvim_buf_set_lines(buf, end_l - 1, end_l, false, {})
  vim.api.nvim_buf_set_lines(buf, sep_l - 1, sep_l, false, {})
  vim.api.nvim_buf_set_lines(buf, start_l - 1, start_l, false, {})
end

vim.keymap.set('n', '<leader>gb', take_both, {
  noremap = true,
  silent = true,
  desc = 'Conflict: take both (ours + theirs)',
})

-- Write the resolved file and stage it (git add)
vim.keymap.set('n', '<leader>gs', ':Gwrite<CR>', {
  noremap = true,
  silent = true,
  desc = 'Conflict: write + stage file',
})
