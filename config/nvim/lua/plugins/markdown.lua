-- render-markdown.nvim: render Markdown inside the buffer (styled headings,
-- lists, checkboxes, code blocks, tables, callouts) using Treesitter. Raw markup
-- is shown on the current line / in Insert mode so it stays editable.

return {
  "MeanderingProgrammer/render-markdown.nvim",
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
    "nvim-tree/nvim-web-devicons",
  },
  ft = { "markdown" },
  opts = {},
  keys = {
    { "<leader>tm", "<cmd>RenderMarkdown toggle<cr>", desc = "Toggle markdown render" },
  },
}
