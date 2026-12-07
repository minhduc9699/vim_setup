# Modern Neovim & Dotfiles Setup for macOS

A modern, high-performance configuration for **Neovim**, **Zsh**, and **Tmux**, tailored for JavaScript/TypeScript developers on macOS.

![Screenshot](screenshot.png)

## Features

### 🚀 Modern Neovim
*   **Hybrid Configuration**: Robust `vimrc` core with modern Lua modules.
*   **Native LSP**: Full IDE features (Go to Definition, Hover, Refactor) via `mason.nvim` & `nvim-lspconfig`.
*   **Intelligent Completion**: `nvim-cmp` with LuaSnip for snippet support.
*   **TreeSitter**: AST-based syntax highlighting, language injections, and folding with automatic parser installation.
*   **Fuzzy Finding**: `Telescope` searches hidden and ignored files, excluding `node_modules/`, `.git/`, `dist/`, and `build/`.
*   **Git Integration**: `gitsigns.nvim`, `lazygit`, and CodeDiff for working-tree changes and history.
*   **Diagnostics**: Lightline shows error and warning counts for the current buffer.
*   **Markdown Preview**: Manual browser preview with start, toggle, and stop controls.
*   **Formatting**: `conform.nvim` for manual Prettier, Black, rustfmt, and Stylua formatting.
*   **Editing Polish**: Auto-pairs, rainbow delimiters, and modern indent guides.
*   **Key Hints**: `which-key.nvim` popup ensures you never forget a keybinding.

### ⚡ Optimized Zsh
*   **Performance**: NVM lazy-loading (~300ms faster startup).
*   **Theme**: Powerlevel10k with instant prompt and git status.
*   **Productivity**: Autosuggestions, syntax highlighting, `fzf`, `zoxide`, `eza`, and `yazi`.

### 🖥️ Power Tmux
*   **Workflow**: Vim-style navigation (`h`, `j`, `k`, `l`) and copy mode.
*   **Visuals**: Tokyo Night, heavy pane borders with titles, slanted window tabs, TrueColor (24-bit), and undercurl support.
*   **Status**: PREFIX/COPY/SYNC indicators, network and CPU/RAM widgets, and a rightmost 24-hour clock, refreshed every five seconds.
*   **Persistence**: Auto-save and restore sessions via `tmux-resurrect` and `tmux-continuum`.
*   **Sessions**: `sesh`, `zoxide`, and `tmux-fzf` for fast project/session navigation.
*   **Copy Navigation**: `tmux-easy-motion` jumps to hinted positions using Vim motions.

---

## Prerequisites

*   **macOS** (Optimized for Apple Silicon/Intel Macs)
*   **Neovim 0.12+** and **tree-sitter CLI** (installed by `./install.sh --macos`; older Neovim versions are upgraded to Homebrew's stable release)
*   **iTerm2** (Recommended for proper font/color support)
*   **Nerd Font** (Required for icons, e.g., [MesloLGS NF](https://github.com/romkatv/powerlevel10k#meslo-nerd-font-patched-for-powerlevel10k))

## Installation

1.  **Clone the repository**:
    ```bash
    git clone https://github.com/codeaholicguy/dotfiles.git
    cd dotfiles
    ```

2.  **Run the install script**:
    This handles Homebrew, Zsh, Neovim, Tmux, and symlinking.
    ```bash
    chmod +x install.sh
    ./install.sh --macos
    ```

3.  **Install Neovim Plugins**:
    Open Neovim and install the plugins managed by `vim-plug`.
    ```bash
    nvim
    :PlugInstall
    ```
    *Restart Neovim after installation to load Lua configurations.*

4.  **Install Language Servers**:
    LSP servers are managed via Mason.
    ```vim
    :MasonInstall typescript-language-server html-lsp css-lsp json-lsp python-lsp-server rust-analyzer
    :MasonInstall prettier black rustfmt stylua
    ```
    Tree-sitter installs missing configured parsers in the background on startup.
    Reopen the file or restart Neovim after the first installation completes.
    Neovim's bundled parsers are reused rather than replaced.

5.  **Preview Markdown**:
    Press `<Leader>mp` to toggle the browser preview, `<Leader>mr` to start it,
    or `<Leader>ms` to stop it. Preview does not start or close automatically
    when entering or leaving a Markdown buffer. The browser uses macOS `open`.

## Quick Start Guide

### Keybindings Cheat Sheet

**Leader Key**: `Space`

| Action | Mapping | Mnemonic |
|--------|---------|----------|
| **File Navigation** | | |
| Find Files | `<Leader>ff` or `` ` `` | **F**ind **F**iles |
| Find Text (Grep) | `<Leader>fg` or `\` | **F**ind **G**rep |
| File Tree | `Ctrl-\` | Toggle NERDTree |
| Recent Buffers | `<Leader>fb` | **F**ind **B**uffers |
| **Code Intelligence** | | |
| Go to Definition | `gd` | **G**o **D**efinition |
| Hover Documentation | `K` | Like `man` pages |
| Rename Symbol | `<Leader>rn` | **R**e**n**ame |
| Code Actions | `<Leader>ca` | **C**ode **A**ction |
| Format Code | `<Leader>cf` | **C**ode **F**ormat |
| **Git** | | |
| LazyGit Interface | `<Leader>gg` | **G**it **G**ui |
| Conflict Diff | `<Leader>gd` | **G**it **D**iff |
| Working-tree Diff | `<Leader>dv` | **D**iff **V**iew |
| Current File History | `<Leader>dh` | **D**iff **H**istory |
| Repository History | `<Leader>dH` | |
| Next Hunk | `]c` | |
| Prev Hunk | `[c` | |
| **Window/Buffer** | | |
| Switch Window | `Ctrl-h/j/k/l` | Vim directions |
| Close Buffer | `<Leader>bd` | **B**uffer **D**elete |
| Next Tab Page | `TAB` | |
| Prev Tab Page | `Shift-TAB` | |
| Next Buffer | `]b` | Neovim built-in |
| Prev Buffer | `[b` | Neovim built-in |
| **Markdown** | | |
| Toggle Preview | `<Leader>mp` | **M**arkdown **P**review |
| Start Preview | `<Leader>mr` | |
| Stop Preview | `<Leader>ms` | |

### Tmux Basics
*   **Prefix**: `Ctrl-Space` (Remapped from `Ctrl-b` for ergonomics)
*   **Split Vertical**: `Prefix + s` (side by side)
*   **Split Horizontal**: `Prefix + S` (stacked)
*   **Navigate Panes**: `Prefix + h/j/k/l`
*   **Project Session**: `Prefix + o` (`sesh` + `zoxide`)
*   **Switch Session**: `Prefix + f` (`tmux-fzf`)
*   **Install Tmux Plugins**: `Prefix + I`
*   **Reload Configuration**: `Prefix + r`
*   **Easy-motion**: `Ctrl-Space`, then `Space`, then a Vim motion such as `w` or `b`, then the displayed hint. In copy mode, start with `Space` without the prefix.
*   **Select and Copy**: In copy mode, `v` begins selection and `y` copies it to the macOS clipboard.
*   **History and Focus**: New panes retain 5,000 history lines; messages display for four seconds and focus events are enabled. Reloading does not enlarge existing panes' history limits.

## Configuration Structure

The configuration is modular to allow easy maintenance and upgrades.

```text
~/dotfiles/
├── vimrc                  # Core Vim/Neovim settings (options, mappings)
├── vimrc.bundles          # Plugin list (vim-plug)
├── vim/
│   └── lua/               # Lua modules for modern Neovim plugins
│       ├── lsp-config.lua        # Native LSP & Mason setup
│       ├── treesitter-config.lua # Syntax highlighting
│       ├── completion.lua        # nvim-cmp & snippets
│       ├── telescope-config.lua  # Fuzzy finder setup
│       └── ... (formatting, autopairs, gitsigns, bufferline, whichkey)
├── zshrc                  # Zsh configuration
├── tmux.conf              # Tmux configuration
└── tmux/                  # Tmux helper scripts and plugin overrides
    ├── netspeed.sh        # macOS network speed widget
    ├── system-stats.sh    # macOS CPU/RAM status widget
    └── tokyo-night.tmux   # Tokyo Night status override
```

## Customization

*   **Adding Vim Plugins**: Edit `vimrc.bundles` and add `Plug 'username/repo'`, then run `:PlugInstall`.
*   **Modifying LSP**: Edit `vim/lua/lsp-config.lua` to add new language servers or change attach logic.
*   **macOS Integration**: Native clipboard support and Tokyo Night with Quantum fallback remain configured in `vimrc`.
*   **Shell Aliases**: Add your custom aliases to `zshrc`.

## Credits

Thanks to the community and authors of these amazing tools:
*   [vim-plug](https://github.com/junegunn/vim-plug)
*   [Dracula Theme](https://github.com/dracula/dracula-theme)
*   [Oh My Zsh](https://github.com/ohmyzsh/ohmyzsh)
*   [Powerlevel10k](https://github.com/romkatv/powerlevel10k)
