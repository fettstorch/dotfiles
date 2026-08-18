-- diffview.nvim: browse git history and diffs without leaving the editor.
-- File history walks every commit that touched a file; a visual selection
-- narrows it to just those lines. Also the diff backend for gitgraph.nvim.
-- (Blame lives in gitsigns: <leader>gb popup, <leader>gB inline.)

return {
  "sindrets/diffview.nvim",
  dependencies = { "nvim-lua/plenary.nvim" },
  cmd = {
    "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory",
    "DiffviewToggleFiles", "DiffviewFocusFiles",
  },
  keys = {
    { "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", desc = "Git: File history" },
    { "<leader>gh", ":DiffviewFileHistory<cr>", mode = "v", desc = "Git: Line history" },
    { "<leader>gH", "<cmd>DiffviewFileHistory<cr>", desc = "Git: Repo history" },
    { "<leader>gv", "<cmd>DiffviewOpen<cr>", desc = "Git: Diff working tree" },
    { "<leader>gq", "<cmd>DiffviewClose<cr>", desc = "Git: Close diffview" },
  },
  opts = {},
}
