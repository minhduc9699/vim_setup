-- vim/lua/autopairs-config.lua
-- windwp/nvim-autopairs: auto-close brackets/quotes, treesitter-aware, and
-- integrated with nvim-cmp so confirming a function completion also inserts ().

local ok, autopairs = pcall(require, "nvim-autopairs")
if not ok then
  return -- plugin not installed yet (e.g. first PlugInstall run); skip quietly
end

autopairs.setup({
  check_ts = true, -- use treesitter to skip pairing inside strings/comments
  fast_wrap = {}, -- press <M-e> to wrap the next word/quote in a pair
})

-- Tie into nvim-cmp: when a completion is confirmed, append matching parens for
-- functions/methods. Hooks cmp's confirm_done event, so it works with the
-- existing `<CR> = cmp.confirm` mapping in completion.lua (no change needed there).
local cmp_ok, cmp = pcall(require, "cmp")
if cmp_ok then
  local cmp_autopairs = require("nvim-autopairs.completion.cmp")
  cmp.event:on("confirm_done", cmp_autopairs.on_confirm_done())
end
