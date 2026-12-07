-- Diagnostic counts for lightline. Icons match the DiagnosticSign* signs
-- defined in lsp-config.lua. Empty string hides the component when count is 0.
local function make_counter(severity, icon)
  return function()
    local n = vim.diagnostic.count(0)[severity] or 0
    return n > 0 and (icon .. ' ' .. n) or ''
  end
end

_G.lightline_lsp_errors = make_counter(vim.diagnostic.severity.ERROR, '✘')
_G.lightline_lsp_warnings = make_counter(vim.diagnostic.severity.WARN, '')
