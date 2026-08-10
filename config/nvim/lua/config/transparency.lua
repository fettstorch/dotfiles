-- Let Ghostty's translucent, blurred background show through Neovim instead of
-- the colorscheme painting its own opaque background.
--
-- We only strip the *background* from the groups that fill large areas, and we
-- merge into the existing highlight so foreground colors and other attributes
-- are preserved. It runs again on every :colorscheme so future themes (e.g.
-- Catppuccin) stay transparent too.

local group = vim.api.nvim_create_augroup("transparency", { clear = true })

-- Groups that paint a background across empty space; clearing their bg lets the
-- terminal show through. Floating windows (NormalFloat/FloatBorder) are left
-- OPAQUE on purpose so hover/diagnostic popups stay readable over buffer text;
-- Cursorline/Visual/etc. also keep their bg so selections stay visible.
local groups = {
  "Normal",
  "NormalNC",
  "SignColumn",
  "EndOfBuffer",
  "MsgArea",
}

local function make_transparent()
  for _, name in ipairs(groups) do
    local hl = vim.api.nvim_get_hl(0, { name = name })
    hl.bg = nil
    hl.ctermbg = nil
    vim.api.nvim_set_hl(0, name, hl)
  end
end

vim.api.nvim_create_autocmd("ColorScheme", {
  group = group,
  callback = make_transparent,
})

-- Apply once now for the currently active colorscheme.
make_transparent()
