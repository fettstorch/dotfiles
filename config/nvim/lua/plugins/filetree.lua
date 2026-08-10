-- neo-tree: a project file-hierarchy sidebar (like the VSCode/Cursor explorer),
-- with git status and icons.
--
-- Toggle with <leader><Tab>. Auto-opens when nvim starts with no file argument
-- (see the VimEnter autocmd in lua/config/autocmds.lua).

return {
  "nvim-neo-tree/neo-tree.nvim",
  branch = "v3.x",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-tree/nvim-web-devicons",
    "MunifTanjim/nui.nvim",
  },
  cmd = "Neotree",
  keys = {
    { "<leader><Tab>", "<cmd>Neotree toggle<cr>", desc = "Toggle file tree" },
  },
  opts = {
    filesystem = {
      follow_current_file = { enabled = true }, -- highlight the file you're editing
      use_libuv_file_watcher = true, -- live-refresh on external file changes
      filtered_items = { hide_dotfiles = false, hide_gitignored = false },
    },
    window = {
      width = 32,
      mappings = {
        ["<Tab>"] = "toggle_node", -- expand/collapse without leaving the tree
      },
    },
  },
}
