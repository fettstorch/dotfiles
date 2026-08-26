-- Keep open files across :restart. Neovim's :restart only reopens the original
-- file *arguments*, so buffers opened during the session (via the tree, pickers)
-- are lost. We snapshot a session on <leader>r and restore it once on the next
-- startup (see the VimEnter handler in lua/config/autocmds.lua).

local M = {}

local file = vim.fn.stdpath("state") .. "/restart-session.vim"

-- Snapshot the current layout, then restart.
function M.save_and_restart()
  -- Plugin/special windows (the file tree) don't round-trip through a session,
  -- so close the tree first; the snapshot is just real file windows.
  pcall(vim.cmd, "silent! Neotree close")
  vim.o.sessionoptions = "buffers,curdir,folds,tabpages,winsize"
  pcall(vim.cmd, "mksession! " .. vim.fn.fnameescape(file))
  vim.cmd("restart")
end

-- True when a snapshot from a just-happened restart is waiting to be restored.
function M.pending()
  return vim.fn.filereadable(file) == 1
end

-- Restore the snapshot once, then delete it (so a manual launch later, or a
-- failed source, never re-restores a stale layout).
function M.restore()
  if not M.pending() then
    return
  end
  pcall(vim.cmd, "silent! source " .. vim.fn.fnameescape(file))
  vim.fn.delete(file)
end

return M
