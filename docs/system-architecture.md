# System Architecture

## 1. High-Level Architecture

The system is composed of three main layers that interact to provide the development environment:

1.  **Shell Layer (Zsh)**: The foundational interface, handling command execution, environment variables, and navigation.
2.  **Terminal Multiplexer Layer (Tmux)**: Manages windows, panes, project sessions, persistent sessions, and layout.
3.  **Editor Layer (Neovim)**: The primary tool for code editing, running within the terminal layers.

```mermaid
graph TD
    User[User] --> iTerm2[iTerm2 (Terminal Emulator)]
    iTerm2 --> Zsh[Zsh (Shell)]
    Zsh --> Tmux[Tmux (Multiplexer)]
    Tmux --> Neovim[Neovim (Editor)]
    Neovim --> LSP[LSP Servers (Node/Mason)]
    Neovim --> Git[Git (VCS)]
```

## 2. Component Detail

### 2.1 Neovim Architecture
The Neovim setup uses a hybrid architecture:

- **Runtime**: Neovim 0.12+ with the tree-sitter CLI available on PATH for compiling parsers.
- **Vimscript Core (`vimrc`)**: Handles basic editor settings (options, basic mappings) and plugin definition (`vim-plug`). This ensures compatibility and stability.
- **Lua Extensions (`vim/lua/`)**: Handles complex plugin configurations and modern features. Neovim's embedded LuaJIT provides superior performance for these tasks.
  - **LSP Client**: Connects to external language servers (tsserver, etc.) via stdin/stdout.
  - **Treesitter**: Uses the `nvim-treesitter` main branch. Missing configured parsers compile asynchronously on startup; bundled Neovim parsers are reused. Per-buffer highlighting starts when a compatible query is available, with a 100 KB file-size cutoff. Tree-sitter folding is configured but disabled by default.
  - **Cmp**: Aggregates completion sources (LSP, snippets, buffer).
  - **Conform**: Runs formatters manually on `<Leader>cf` with LSP fallback.
  - **CodeDiff**: Opens working-tree changes or file/repository history in a separate tab. Its diff library downloads on first use.
  - **Navigation**: Bufferline displays buffers; Tab/Shift-Tab navigate tab pages, while Neovim's built-in `]b`/`[b` navigate buffers.
  - **Lightline**: Lua counters expose current-buffer diagnostics to Vimscript status-line functions; `DiagnosticChanged` refreshes the display.
  - **Telescope**: Searches hidden and ignored files, with `node_modules/`, `.git/`, `dist/`, and `build/` excluded.
  - **Markdown Preview**: Lifecycle options are set before plugin loading. Preview starts and stops manually and opens through macOS `open`.
- **macOS Integration**: Native clipboard (`unnamedplus`) and the Tokyo Night/Quantum theme fallback remain in `vimrc`.

### 2.2 Zsh Architecture
- **Oh My Zsh**: Provides the plugin framework.
- **Powerlevel10k**: Renders the prompt asynchronously to avoid blocking the user input.
- **Lazy Loading**: Functions wrap heavy commands (like `nvm`) to defer their initialization until first use.
- **Modern CLI Tools**: `zoxide`, `eza`, and `yazi` improve navigation without adding shell startup work.

### 2.3 Tmux Architecture
- **Server-Client Model**: Tmux runs a background server that holds sessions. The client attaches to this server.
- **Plugin Manager (TPM)**: Manages tmux plugins similarly to `vim-plug`.
- **Runtime Settings**: Compatible with tmux 3.5a; new panes use a 5,000-line history limit,
  messages remain visible for four seconds, focus events are enabled, and status refreshes every five seconds.
  Reloading does not increase existing panes' history limits.
- **Project Sessions**: `sesh` uses `zoxide` history to jump directly into project sessions.
- **Integration**:
  - **Clipboard**: Uses tmux clipboard support and `pbcopy` to communicate with the system clipboard.
  - **Copy Navigation**: `IngoMeyer441/tmux-easy-motion` replaces tmux-thumbs. Prefix + Space
    starts motion/hint navigation; copy mode starts with Space directly. `v` still selects and `y` copies.
    After TPM loads, `tmux.conf` idempotently changes only the installed
    `~/.tmux/plugins/tmux-easy-motion/scripts/easy_motion.py` first line from
    `#!/usr/bin/env python` to `#!/usr/bin/env python3` for macOS.
    Reloads reapply this adaptation. The installed checkout is locally modified; upstream
    updates touching this file may require reconciliation before TPM can update it.
  - **Navigation**: Scripts bridge Vim and Tmux pane switching.
  - **Persistence**: `tmux-resurrect` and `tmux-continuum` save and restore sessions.
  - **Theme Override**: Root `tmux/tokyo-night.tmux` is linked into the installed plugin directory, matching the WSL setup.
    Post-TPM settings apply heavy pane borders, titles, active-pane indicators, and slanted window tabs.
    Theme message styles remain in use.
  - **Status Widgets**: Root `tmux/netspeed.sh` and `tmux/system-stats.sh` are linked into `~/.tmux/` for macOS-safe network, CPU, and RAM segments. The theme supplies one network widget; post-TPM settings append CPU/RAM and a rightmost `%H:%M` clock.
    The left mode indicator prioritizes PREFIX, COPY, SYNC, then normal TMUX state.

## 3. Data Flow

### 3.1 Installation Flow
1.  `install.sh` checks for OS and dependencies.
2.  Installs missing tools via Homebrew, including tree-sitter CLI. Installs or upgrades Neovim if the executable on PATH is below 0.12 and checks the resulting executable again.
3.  Backs up existing dotfiles to `~/.dotfiles-backup/<timestamp>`.
4.  Creates symbolic links from the repo to `~/.<config>`.
5.  Leaves `~/.p10k.zsh` unmanaged so machine-specific prompt choices survive.

### 3.2 Configuration Loading Flow (Neovim)
1.  `init.vim` (linked from `vimrc`) loads.
2.  Basic settings applied.
3.  Plugins loaded via `vim-plug`.
4.  `lua require('init')` is called.
5.  Lua modules (`lsp-config`, `treesitter-config`, etc.) load through guarded `require` calls; missing Tree-sitter parsers install in the background.
6.  `vimrc.local` is sourced if present (for machine-specific overrides).

## 4. Integration Points

- **LSP**: Neovim <-> Mason <-> Language Servers (tsserver, html-lsp, etc.)
- **Git**: Neovim <-> Gitsigns <-> Git CLI
- **Shell**: Tmux <-> Zsh <-> System Environment
