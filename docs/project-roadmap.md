# Project Roadmap

## Phase 1: Modernization (Current)
- [x] **Neovim Upgrade**: Migrate from COC to native LSP.
- [x] **Plugin Refresh**: Replace `fzf` with `Telescope`, `gitgutter` with `gitsigns`.
- [x] **Shell Optimization**: Lazy-load NVM for faster Zsh startup.
- [x] **Documentation**: Update README and establish PDR/Architecture docs.
- [x] **macOS/WSL Parity**: Port WSL-era shell, tmux, and Neovim improvements back to root macOS config, including Neovim 0.12+, automatic parser installation, CodeDiff/history, tab navigation, diagnostics, and manual Markdown preview.
- [x] **Tmux Workflow Parity**: Heavy pane borders and slanted tabs; PREFIX/COPY/SYNC indicator and 24-hour clock; history/focus settings; easy-motion navigation with macOS clipboard integration.
- [x] **Installer Refresh**: Make macOS installer idempotent and add modern helper tools.

## Phase 2: Refinement & Standardization
- [ ] **Lua Migration**: Move more logic from `vimrc` to Lua modules (e.g., options, mappings).
- [ ] **Installer Improvements**: Add support for Linux (Ubuntu/Arch) outside the isolated WSL config.
- [ ] **Testing**: Add automated tests for the installation script (Docker-based).
- [x] **Theme consistency**: Tokyo Night applied to Neovim and Tmux, with fallback before plugin install.

## Phase 3: Advanced Features
- [ ] **Debug Adapter Protocol (DAP)**: Implement debugging support within Neovim.
- [ ] **AI Integration**: Integrate AI coding assistants (Copilot/Codeium) cleanly.
- [ ] **Remote Development**: Optimize for SSH/remote editing workflows.

## Backlog
- Add `stow` support for better dotfile management?
- Create a "light" mode version for low-power machines.
