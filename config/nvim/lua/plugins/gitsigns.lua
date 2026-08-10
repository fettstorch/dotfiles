-- gitsigns.nvim: in-editor git awareness -- sign-column diff markers, hunk
-- navigation/staging/reset/preview, and line blame. Full operations (commit,
-- branch, log graph, ...) live in lazygit (<leader>gg, see snacks.lua).

return {
  "lewis6991/gitsigns.nvim",
  event = { "BufReadPre", "BufNewFile" },
  opts = {
    on_attach = function(bufnr)
      local gs = require("gitsigns")
      local function map(mode, lhs, rhs, desc)
        vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = "Git: " .. desc })
      end

      -- Navigate hunks.
      map("n", "]c", function() gs.nav_hunk("next") end, "Next hunk")
      map("n", "[c", function() gs.nav_hunk("prev") end, "Previous hunk")

      -- Hunk actions (also work on a visual selection for stage/reset).
      map("n", "<leader>gs", gs.stage_hunk, "Stage hunk")
      map("v", "<leader>gs", function() gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Stage hunk")
      map("n", "<leader>gr", gs.reset_hunk, "Reset hunk")
      map("v", "<leader>gr", function() gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Reset hunk")
      map("n", "<leader>gp", gs.preview_hunk, "Preview hunk")

      -- Blame.
      map("n", "<leader>gb", function() gs.blame_line({ full = true }) end, "Blame line")
      map("n", "<leader>gB", gs.toggle_current_line_blame, "Toggle inline blame")

      -- Diff the current file against the index.
      map("n", "<leader>gd", gs.diffthis, "Diff this file")
    end,
  },
}
