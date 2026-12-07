-- Treesitter configuration (nvim-treesitter `main` branch / Neovim 0.12)
--
-- The `main` branch is the only one that supports Neovim 0.12 (master is frozen
-- at 0.10/0.11). Its API differs from master:
--   * setup() only configures `install_dir`. It does NOT accept
--     `ensure_installed`, `highlight`, `indent`, etc.
--   * Parsers are installed via require('nvim-treesitter').install({...}),
--     compiled by the `tree-sitter` CLI (must be on PATH; see ~/.local/bin).
--   * Highlighting is opt-in per buffer via vim.treesitter.start().
-- Installing a parser also copies its queries (highlights + injections) into the
-- on-runtimepath install dir, so e.g. fenced ```python blocks inside Markdown
-- and `run:` blocks inside YAML get highlighted as their real language.

local ok, ts = pcall(require, 'nvim-treesitter')
if not ok then
  vim.schedule(function()
    vim.notify('nvim-treesitter not found on runtimepath', vim.log.levels.WARN)
  end)
  return
end

-- Keep the default install_dir (~/.local/share/nvim/site, already on the rtp).
ts.setup({})

-- ============================================================
-- PARSER INSTALLATION
-- ============================================================
-- DELIBERATELY EXCLUDES parsers Neovim already bundles (c, lua, markdown,
-- markdown_inline, query, vim, vimdoc). Installing our own copies of those
-- shadows Neovim's bundled parser while its bundled query stays on the
-- runtimepath, causing node-type mismatches (e.g. Invalid node type "tab").
-- Markdown itself uses Neovim's built-in parser (its ftplugin auto-starts it);
-- we only install the languages used INSIDE code fences / injections so those
-- get highlighted too.
local ensure_installed = {
  -- Web development
  'javascript', 'typescript', 'tsx', 'json',
  'html', 'css', 'scss',

  -- Scripting / config + common Markdown code-fence languages
  'bash', 'yaml', 'python', 'sql'
}

-- Install only what's missing (async; the first run compiles in the background --
-- reopen the file or restart Neovim once it finishes).
local have = {}
for _, lang in ipairs(ts.get_installed('parsers')) do
  have[lang] = true
end
local missing = {}
for _, lang in ipairs(ensure_installed) do
  if not have[lang] then
    table.insert(missing, lang)
  end
end
if #missing > 0 then
  ts.install(missing)
end

-- ============================================================
-- SYNTAX HIGHLIGHTING (per-buffer, main-branch style)
-- ============================================================
local max_filesize = 100 * 1024 -- 100 KB; skip treesitter on very large files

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

    -- Only enable treesitter if its highlights query actually COMPILES against
    -- the available parser. This skips filetypes with no parser AND guards
    -- against parser/query mismatches that otherwise throw at redraw time --
    -- outside any pcall around start() -- e.g. Neovim's bundled `vim` parser
    -- lacks the "tab" node its bundled query references. Such filetypes fall
    -- back to legacy :syntax highlighting.
    local ok_q, query = pcall(vim.treesitter.query.get, lang, 'highlights')
    if not ok_q or not query then
      return
    end

    -- Enables AST highlighting AND language injections (e.g. bash inside YAML).
    pcall(vim.treesitter.start, buf, lang)
  end,
})

-- ============================================================
-- FOLDING (treesitter-based)
-- ============================================================
vim.opt.foldmethod = 'expr'
vim.opt.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
vim.opt.foldenable = false -- don't fold by default when opening files
vim.opt.foldlevel = 99      -- high default fold level
