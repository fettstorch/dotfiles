-- Sticky leader-repeat. After the first <leader><key>, the mode "sticks":
-- keep tapping the bare key(s) to repeat the action without re-pressing the
-- leader. Any other key leaves the mode and still performs its normal job.

local M = {}

-- steps: map from a key (getcharstr form, e.g. "a", "\t" = <Tab>, "\1" = <C-a>,
-- "\19" = <C-s>) to the function that performs its action.
-- first: the key that entered the mode.
-- Returns a function to use as a keymap rhs.
function M.repeater(steps, first)
  return function()
    local key = first
    while true do
      local action = steps[key]
      if not action then
        -- Not a repeat key: hand it back so it does its normal thing, then exit.
        if key ~= "" then
          vim.api.nvim_feedkeys(key, "m", false)
        end
        return
      end
      action()
      vim.cmd("redraw")
      local ok, ch = pcall(vim.fn.getcharstr)
      if not ok then
        return
      end
      key = ch
    end
  end
end

return M
