-- blink.cmp: as-you-type completion (LSP + snippets + buffer words + paths).
--
-- The fuzzy matcher is a prebuilt Rust binary pulled from the tagged release
-- (version = "1.*"), so no Rust toolchain is needed. Its LSP capabilities are
-- wired into the servers in lsp.lua so they advertise full completion support.

return {
  "saghen/blink.cmp",
  version = "1.*", -- use tagged releases -> prebuilt fuzzy-matcher binary
  dependencies = { "rafamadriz/friendly-snippets" }, -- a big snippet collection
  event = "InsertEnter",
  opts = {
    -- super-tab: Tab accepts the highlighted item (or jumps snippets / indents
    -- when the menu is closed); Enter always inserts a newline.
    keymap = { preset = "super-tab" },
    appearance = { nerd_font_variant = "mono" }, -- correct icon spacing for the Nerd Font
    completion = {
      documentation = { auto_show = true, auto_show_delay_ms = 200 },
      menu = { border = "rounded" },
    },
    sources = { default = { "lsp", "path", "snippets", "buffer" } },
    fuzzy = { implementation = "prefer_rust_with_warning" },
  },
  opts_extend = { "sources.default" },
}
