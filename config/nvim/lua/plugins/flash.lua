-- flash.nvim: EasyMotion-style motion, wired to match the previous Cursor setup.
--   <leader>.  jump forward  (like EasyMotion ,,f)
--   <leader>m  jump backward (like EasyMotion ,,F)
-- Type the character(s) you're aiming for; a label appears over each match in
-- that direction -- press the label to jump. Works in normal, visual, and
-- operator-pending mode (e.g. d<leader>.x deletes forward up to the target).
--
-- `s` is deliberately left as Vim's built-in substitute (flash's default trigger).

local function jump(forward)
  return function()
    require("flash").jump({
      search = { forward = forward, wrap = false, multi_window = false },
    })
  end
end

return {
  "folke/flash.nvim",
  event = "VeryLazy",
  opts = {},
  keys = {
    { "<leader>.", mode = { "n", "x", "o" }, jump(true), desc = "Flash forward" },
    { "<leader>m", mode = { "n", "x", "o" }, jump(false), desc = "Flash backward" },
  },
}
