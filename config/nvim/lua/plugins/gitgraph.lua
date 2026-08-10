-- gitgraph.nvim: a visual commit-graph (branch DAG) like the git-graph
-- extension. Enter on a commit opens its diff via diffview.nvim.

return {
  "isakbm/gitgraph.nvim",
  dependencies = { "sindrets/diffview.nvim" },
  keys = {
    {
      "<leader>gl",
      function()
        require("gitgraph").draw({}, { all = true, max_count = 5000 })
      end,
      desc = "Git graph",
    },
    {
      "<D-9>",
      function()
        require("gitgraph").draw({}, { all = true, max_count = 5000 })
      end,
      desc = "Git graph (cmd+9)",
    },
  },
  opts = {
    hooks = {
      -- Open the selected commit's diff in diffview.
      on_select_commit = function(commit)
        vim.cmd("DiffviewOpen " .. commit.hash .. "^!")
      end,
      on_select_range_commit = function(from, to)
        vim.cmd("DiffviewOpen " .. from.hash .. "~1.." .. to.hash)
      end,
    },
  },
}
