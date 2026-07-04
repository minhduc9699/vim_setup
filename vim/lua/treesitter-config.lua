-- Treesitter configuration for nvim-treesitter `main`.

local ok, ts = pcall(require, 'nvim-treesitter')
if not ok then
  vim.schedule(function()
    vim.notify('nvim-treesitter not found on runtimepath', vim.log.levels.WARN)
  end)
  return
end

ts.setup({})

-- Exclude parsers Neovim already bundles to avoid parser/query mismatches.
local ensure_installed = {
  'javascript', 'typescript', 'tsx', 'json',
  'html', 'css', 'scss',
  'bash', 'yaml', 'python', 'sql',
}

local have = {}
for _, lang in ipairs(ts.get_installed('parsers')) do
  have[lang] = true
end

vim.api.nvim_create_user_command('TSInstallMissing', function()
  local missing = {}
  for _, lang in ipairs(ensure_installed) do
    if not have[lang] then
      table.insert(missing, lang)
    end
  end

  if #missing > 0 then
    ts.install(missing)
  else
    vim.notify('All configured treesitter parsers are installed')
  end
end, {})

local max_filesize = 100 * 1024

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('treesitter_highlight', { clear = true }),
  callback = function(args)
    local buf = args.buf
    local stat = vim.uv.fs_stat(vim.api.nvim_buf_get_name(buf))
    if stat and stat.size > max_filesize then
      return
    end

    local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
    if not lang then
      return
    end

    local ok_query, query = pcall(vim.treesitter.query.get, lang, 'highlights')
    if not ok_query or not query then
      return
    end

    pcall(vim.treesitter.start, buf, lang)
  end,
})

vim.opt.foldmethod = 'expr'
vim.opt.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
vim.opt.foldenable = false
vim.opt.foldlevel = 99
