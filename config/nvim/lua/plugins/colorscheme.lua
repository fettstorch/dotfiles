-- Catppuccin Frappe, matching Ghostty's theme, with a transparent background
-- so the terminal's blur shows through.
--
-- Anatomy of a lazy.nvim spec (you'll reuse this shape for every plugin):
--   [1]      the GitHub "owner/repo" to install
--   lazy     false = load at startup (a colorscheme must be ready immediately)
--   priority high so it loads before other startup plugins
--   opts     table passed to the plugin's setup()
--   config   runs after the plugin loads; here it applies the colorscheme

return {
  "catppuccin/nvim",
  name = "catppuccin",
  lazy = false,
  priority = 1000,
  opts = {
    flavour = "frappe", -- matches config/ghostty/config
    transparent_background = true,
    -- transparent_background also clears backgrounds we DO want, so restore a
    -- few: floating popups (readability) and the split separators (visibility).
    custom_highlights = function(c)
      return {
        NormalFloat = { bg = c.surface0 }, -- lighter panel, distinct from the transparent editor
        FloatBorder = { bg = c.surface0, fg = c.blue }, -- accented, clearly visible border
        -- Split separators: a solid statusline bar divides horizontal splits;
        -- a brighter WinSeparator draws the vertical divider line.
        StatusLine = { bg = c.surface0, fg = c.text }, -- active window's bar
        StatusLineNC = { bg = c.mantle, fg = c.overlay0 }, -- inactive windows' bar
        WinSeparator = { fg = c.blue }, -- vertical divider between side-by-side splits
      }
    end,
  },
  config = function(_, opts)
    require("catppuccin").setup(opts)
    vim.cmd.colorscheme("catppuccin")
  end,
}
