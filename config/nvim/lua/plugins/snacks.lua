-- snacks.nvim: small utilities. Enabled here:
--   * image   - inline image preview (Kitty graphics + ImageMagick)
--   * lazygit - full git operations TUI (needs the lazygit binary from flake.nix)

return {
  "folke/snacks.nvim",
  lazy = false,
  priority = 1000,
  opts = {
    image = { enabled = true },
  },
  keys = {
    { "<leader>gg", function() Snacks.lazygit() end, desc = "Lazygit" },
  },
}
