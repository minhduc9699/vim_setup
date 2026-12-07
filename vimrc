" Leader
let mapleader = " "

set encoding=UTF-8
set backspace=2   " Backspace deletes like most programs in insert mode
set nobackup
set nowritebackup
set noswapfile
set history=50
set ruler         " show the cursor position all the time
set showcmd       " display incomplete commands
set incsearch     " do incremental searching
set laststatus=2  " Always display the status line
set autowrite     " Automatically :write before running commands

set autoindent
"set smartindent
set autoread
set autowrite

" Softtabs, 2 spaces
let g:python_recommended_style=0
set tabstop=2
set shiftwidth=2
set softtabstop=2
set shiftround
set expandtab

" Make it obvious where 80 characters is
set textwidth=80
set colorcolumn=+1

" Display extra whitespace
" set list listchars=tab:»·,trail:·,nbsp:·

" Use one space, not two, after punctuation.
set nojoinspaces

" Numbers
set relativenumber
set number
set numberwidth=5

" Open new split panes to right and bottom, which feels more natural
set splitbelow
set splitright

" Autocomplete with dictionary words when spell check is on
set nospell
set complete+=kspell

" Always use vertical diffs
set diffopt+=vertical

" Copy to the native macOS clipboard.
set clipboard=unnamedplus

set lazyredraw
set termguicolors

set background=dark

set nowrap           " do not automatically wrap on load
set formatoptions-=t " do not automatically wrap text when typing

" markdown setting
set conceallevel=0
" indent-blankline.nvim (replaces Yggdroot/indentLine) draws guides + scope
" without touching conceallevel, so the old markdown/conceal workaround is gone.
" Filetype excludes and rainbow colors live in vim/lua/indent-blankline-config.lua.

" Load plugins FIRST so their runtimepath (colorschemes, syntax files, etc.)
" is available before we select/configure a colorscheme below. Otherwise
" `colorscheme quantum` runs before vim-quantum is on the rtp and fails (E185),
" which is why the scheme previously had to be copied into vim/colors/.
" Configure preview before vim-plug loads its lifecycle autocommands.
let g:mkdp_auto_start = 0
let g:mkdp_auto_close = 0
let g:mkdp_browser = 'open'
let g:mkdp_echo_preview_url = 1

if filereadable(expand("~/.vimrc.bundles"))
  source ~/.vimrc.bundles
endif

let g:quantum_italics=1
try
  colorscheme tokyonight-storm
catch /^Vim\%((\a\+)\)\=:E185/
  colorscheme quantum
endtry

filetype plugin indent on

" Switch syntax highlighting on, when the terminal has colors
" Also switch on highlighting the last used search pattern.
if (&t_Co > 2 || has("gui_running")) && !exists("syntax_on")
  syntax on
endif

augroup vimrcEx
  autocmd!
  " When editing a file, always jump to the last known cursor position.
  " Don't do it for commit messages, when the position is invalid, or when
  " inside an event handler (happens when dropping a file on gvim).
  autocmd BufReadPost *
        \ if &ft != 'gitcommit' && line("'\"") > 0 && line("'\"") <= line("$") |
        \   exe "normal g`\"" |
        \ endif
augroup END

autocmd BufEnter *.{js,jsx,ts,tsx} :syntax sync fromstart
autocmd BufLeave *.{js,jsx,ts,tsx} :syntax sync clear
autocmd VimEnter * if argc() > 0 | call lightline#update() | endif
autocmd DiagnosticChanged * call lightline#update()

" Go file config
"au FileType go set noexpandtab
"au FileType go set shiftwidth=4
"au FileType go set softtabstop=4
"au FileType go set tabstop=4

au BufRead,BufNewFile .eslintrc.json setlocal filetype=json
au BufRead,BufNewFile .babelrc setlocal filetype=json
au BufRead,BufNewFile .prettierrc setlocal filetype=json

au BufRead,BufNewFile .babelrc.js setlocal filetype=javascript
au BufRead,BufNewFile .sequelizerc setlocal filetype=javascript

" When the type of shell script is /bin/sh, assume a POSIX-compatible
" shell for syntax highlighting purposes.
let g:is_posix = 1
" Rainbow brackets are now HiPhish/rainbow-delimiters.nvim (treesitter-based),
" configured in vim/lua/indent-blankline-config.lua so it shares ibl's palette.
let g:surround_no_mappings = 1
xmap <Leader>s   <Plug>VSurround
" Use tab with text block

let g:UltiSnipsExpandTrigger = '<f5>'
let g:UltiSnipsListSnippets = 'f4'
" gitlens
let g:blamer_enabled = 1


vmap <Tab> >gv
vmap <S-Tab> <gv

" Get off my lawn
"nnoremap <Left> :echoe "Use h"<CR>
"nnoremap <Right> :echoe "Use l"<CR>
"nnoremap <Up> :echoe "Use k"<CR>
"nnoremap <Down> :echoe "Use j"<CR>

map J <C-e>
map K <C-y>

nnoremap # ^
nnoremap <C-s> :w<CR>
nnoremap <Leader>w <C-w>

" Remove highlight
map <C-h> :nohl<CR>

" NERD tree configuration
noremap <C-\> :NERDTreeToggle<CR>
"nnoremap F :NERDTreeFind<CR>
let NERDTreeShowHidden=1
let NERDTreeIgnore = ['^node_modules$[[dir]]', '^__pycache__$[[dir]]']
let g:NERDTreeGitStatusPorcelainVersion=1
let g:NERDTreeMinimalMenu=1

" TAGBAR key binding
let g:Tlist_Ctags_Cmd='ctags'
nmap <Leader>mm :TagbarToggle<CR>


" Telescope (replaced fzf)
noremap ` <cmd>Telescope find_files<CR>
noremap ; <cmd>Telescope buffers<CR>

" bind \ (backward slash) to grep shortcut
nnoremap F <cmd>Telescope grep_string<CR>
nnoremap f /<C-R><C-W><CR>
nnoremap \ <cmd>Telescope live_grep<CR>

" === COC keybindings removed - now handled by native LSP in lua/lsp-config.lua ===
" Keybindings: gd, gy, gi, gr, ge, <Leader>f now use native LSP

" Easymotion
" s{char}{char} to move to {char}{char} over windows
"nmap <Leader>F <Plug>(easymotion-overwin-f)
" Move to line over windows
"nmap <Leader>L <Plug>(easymotion-overwin-line)
" Search n-chars
map / <Plug>(easymotion-sn)

function! MyFiletype()
  return winwidth(0) > 70 ? WebDevIconsGetFileTypeSymbol() : ''
endfunction

" LSP diagnostic counts, computed in vim/lua/lightline-lsp-status.lua
function! LightlineLspErrors() abort
  return v:lua.lightline_lsp_errors()
endfunction

function! LightlineLspWarnings() abort
  return v:lua.lightline_lsp_warnings()
endfunction

function! LightLineFilename()
  let name = ""
  let subs = split(expand('%'), "/")
  let i = 1
  for s in subs
    let parent = name
    if  i == len(subs)
      let name = len(parent) > 0 ? parent . '/' . s : s
    elseif i == 1
      let name = s
    else
      let part = strpart(s, 0, 10)
      let name = len(parent) > 0 ? parent . '/' . part : part
    endif
    let i += 1
  endfor
  return name
endfunction

" Lightline
let g:lightline = {
      \ 'colorscheme': 'tokyonight',
      \ 'active': {
      \   'left': [ [ 'mode', 'paste' ],
      \             [ 'fileicon', 'filename', 'readonly', 'modified' ] ],
      \   'right': [ [ 'lsp_errors', 'lsp_warnings' ], [ 'lineinfo', 'percent'], ['fileformat', 'fileencoding'], ['gitbranch' ],
      \              ]
      \ },
      \ 'inactive': {
      \   'left': [ [], ['fileicon'], [ 'filename' ] ],
      \   'right': [['gitbranch']]
      \ },
      \ 'separator': { 'left': '', 'right': '' },
      \ 'subseparator': { 'left': '', 'right': '' },
      \ 'component_function': {
      \   'gitbranch': 'gitbranch#name',
      \   'filename': 'LightLineFilename',
      \   'fileicon': 'MyFiletype',
      \   'lsp_errors': 'LightlineLspErrors',
      \   'lsp_warnings': 'LightlineLspWarnings'
      \ },
      \ 'component_type': {
      \   'lsp_errors': 'error',
      \   'lsp_warnings': 'warning'
      \ },
      \ }

" Multi select
let g:multi_cursor_next_key='<C-n>'
let g:multi_cursor_prev_key='<C-p>'
let g:multi_cursor_skip_key='<C-x>'

" Auto close tag
let g:closetag_filenames = '*.html,*.js,*.jsx,*.vue'
let g:closetag_emptyTags_caseSensitive = 1
let g:jsx_ext_required = 0

" ============================================================
" === Lua Configurations ===
" ============================================================
lua require('init')

" Local config
if filereadable($HOME . "/.vimrc.local")
  source ~/.vimrc.local
endif
