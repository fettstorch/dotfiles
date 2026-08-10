-- Telescope: fuzzy finder for files, project-wide text (live grep), buffers,
-- and LSP symbols/references. Uses ripgrep + fd (installed via flake.nix).
--
-- Loads lazily on first use of any key below. Pickers live under the `,` leader;
-- inside a picker, Ctrl-j/Ctrl-k move the selection (matching the HJKL vocab).

local function picker(name)
  return function()
    require("telescope.builtin")[name]()
  end
end

return {
  "nvim-telescope/telescope.nvim",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-tree/nvim-web-devicons", -- file-type icons (needs the Nerd Font, which is installed)
  },
  cmd = "Telescope",
  keys = {
    -- files & text
    { "<leader>ff", picker("find_files"), desc = "Find files" },
    { "<leader>fg", picker("live_grep"), desc = "Live grep (project text)" },
    { "<leader>fw", picker("grep_string"), desc = "Grep word under cursor" },
    { "<leader>fb", picker("buffers"), desc = "Open buffers" },
    { "<leader>fr", picker("oldfiles"), desc = "Recent files" },
    { "<leader>fh", picker("help_tags"), desc = "Help tags" },
    { "<leader>fk", picker("keymaps"), desc = "Keymaps" },
    -- LSP pickers
    { "<leader>fs", picker("lsp_document_symbols"), desc = "Document symbols" },
    { "<leader>fS", picker("lsp_dynamic_workspace_symbols"), desc = "Workspace symbols" },
    { "<leader>fR", picker("lsp_references"), desc = "References (picker)" },
    { "<leader>fd", picker("diagnostics"), desc = "Diagnostics" },
    -- Cursor Cmd habits, bridged from Ghostty (see config/ghostty/config).
    { "<D-p>", picker("find_files"), desc = "Find files (cmd+p)" },
    { "<D-F>", picker("live_grep"), desc = "Live grep (cmd+shift+f)" },
    { "<D-t>", picker("lsp_dynamic_workspace_symbols"), desc = "Workspace symbols (cmd+t)" },
  },
  opts = {
    defaults = {
      mappings = {
        i = {
          ["<C-j>"] = "move_selection_next",
          ["<C-k>"] = "move_selection_previous",
        },
      },
    },
  },
}
