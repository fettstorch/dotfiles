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
    {
      "<leader><Tab>",
      function()
        -- Sticky: <leader><Tab> toggles, then bare <Tab> keeps toggling
        -- (quick peek without re-pressing the leader). Any other key exits.
        require("config.sticky").repeater({
          ["\t"] = function()
            vim.cmd("Neotree toggle")
            -- neo-tree fills its buffer asynchronously; let it populate (and
            -- repaint) before the sticky loop blocks on the next key, else the
            -- tree shows up empty until you press something.
            vim.wait(300, function()
              for _, w in ipairs(vim.api.nvim_list_wins()) do
                if vim.bo[vim.api.nvim_win_get_buf(w)].filetype == "neo-tree" then
                  return vim.api.nvim_buf_line_count(vim.api.nvim_win_get_buf(w)) > 1
                end
              end
              return true -- no tree window (just closed) -> no need to wait
            end, 10)
          end,
        }, "\t")()
      end,
      desc = "Toggle file tree (repeat <Tab>)",
    },
  },
  opts = {
    filesystem = {
      follow_current_file = { enabled = true }, -- highlight the file you're editing
      use_libuv_file_watcher = true, -- live-refresh on external file changes
      filtered_items = { hide_dotfiles = false, hide_gitignored = false },
    },
    window = {
      width = 32,
    },
  },
}
