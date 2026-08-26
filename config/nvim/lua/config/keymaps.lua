-- Key mappings. Faithful port of the previous vimrc.
-- `desc` strings show up in :map and in which-key later.

local map = vim.keymap.set

-- Move between splits with Ctrl-h/j/k/l (the repo-wide HJKL vocabulary).
-- Karabiner rewrites Ctrl-h/j/k/l to arrow keys globally, so in Normal mode we
-- also bind the arrows to window motions (that's what actually reaches nvim
-- here). Insert-mode arrows are left alone, so Ctrl-hjkl still moves the cursor
-- while typing. The <C-*> maps keep working where Karabiner isn't active (SSH).
for lhs, dir in pairs({ ["<C-h>"] = "h", ["<C-j>"] = "j", ["<C-k>"] = "k", ["<C-l>"] = "l" }) do
  map("n", lhs, "<C-w>" .. dir, { desc = "Go to " .. dir .. " split" })
end
map("n", "<Left>", "<C-w>h", { desc = "Go to left split" })
map("n", "<Down>", "<C-w>j", { desc = "Go to lower split" })
map("n", "<Up>", "<C-w>k", { desc = "Go to upper split" })
map("n", "<Right>", "<C-w>l", { desc = "Go to right split" })

-- Resize the current split (also the file tree). After the first press the
-- leader sticks: keep tapping a/s (width) or <C-a>/<C-s> (height) to repeat;
-- any other key leaves resize mode. wincmd (not raw <C-w>) avoids the terminal.
local sticky = require("config.sticky")
local resize = {
  ["a"] = function() vim.cmd("5wincmd >") end,
  ["s"] = function() vim.cmd("5wincmd <") end,
  ["\1"] = function() vim.cmd("3wincmd +") end, -- <C-a>
  ["\19"] = function() vim.cmd("3wincmd -") end, -- <C-s>
}
map("n", "<leader>a", sticky.repeater(resize, "a"), { desc = "Resize: widen (repeat a/s/C-a/C-s)" })
map("n", "<leader>s", sticky.repeater(resize, "s"), { desc = "Resize: narrow" })
map("n", "<leader><C-a>", sticky.repeater(resize, "\1"), { desc = "Resize: taller" })
map("n", "<leader><C-s>", sticky.repeater(resize, "\19"), { desc = "Resize: shorter" })

-- Tabs, Firefox-style.
map("n", "<C-t>", "<cmd>tabnew<cr>", { desc = "New tab" })
map("n", "<C-n>", "<cmd>tabnext<cr>", { desc = "Next tab" })
map("n", "<C-b>", "<cmd>tabprevious<cr>", { desc = "Previous tab" })

-- Restore Vim's Y = yank the whole line (Neovim's default remaps Y to y$,
-- which yanks characterwise, so `p` pastes inline instead of on a new line).
map("n", "Y", "yy", { desc = "Yank whole line" })

-- Open the current file with the system default app (macOS `open`).
map("n", "<F10>", "<cmd>silent !open %<cr><cmd>redraw!<cr>", { desc = "Open file in system app" })
map("i", "<F10>", "<Esc><cmd>w<cr><cmd>silent !open %<cr><cmd>redraw!<cr>", { desc = "Open file in system app" })

-- Run the current file with bun.
map("n", "<F12>", "<cmd>!bun %<cr>", { desc = "Run file with bun" })
map("i", "<F12>", "<Esc><cmd>w<cr><cmd>!bun %<cr>", { desc = "Run file with bun" })

-- Restart Neovim in place to reload the whole config. Snapshots the open files
-- first and restores them on the next startup (plain :restart only reopens the
-- original file args). Warns on unsaved changes; use :restart! to force.
map("n", "<leader>r", function() require("config.session").save_and_restart() end,
  { desc = "Restart Neovim (reload config, keep files)" })

-- Diagnostics navigation (Cursor: f2 = next error, shift+f2 = previous).
map("n", "<F2>", function() vim.diagnostic.jump({ count = 1, float = true }) end, { desc = "Next diagnostic" })
map("n", "<S-F2>", function() vim.diagnostic.jump({ count = -1, float = true }) end, { desc = "Previous diagnostic" })

-- Jump-list navigation, bridged from Cursor's cmd+, / cmd+. (see config/ghostty/config).
map("n", "<D-,>", "<C-o>", { desc = "Jump back (cmd+,)" })
map("n", "<D-.>", "<C-i>", { desc = "Jump forward (cmd+.)" })

-- Save with cmd+s (bridged, see config/ghostty/config). Writes real file
-- buffers only, so it no-ops on the file tree / audio player instead of erroring.
-- Saves mid-typing (the text is already in the buffer), then drops to Normal
-- mode -- like reflexively hitting Esc after a save.
local function save()
  if vim.bo.buftype == "" and vim.api.nvim_buf_get_name(0) ~= "" then
    vim.cmd("write")
  end
  if vim.api.nvim_get_mode().mode ~= "n" then
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", false)
  end
end
map({ "n", "i", "v" }, "<D-s>", save, { desc = "Save file (cmd+s)" })
