-- Editor-behavior autocmds (ported from Cursor settings).

local group = vim.api.nvim_create_augroup("autocmds", { clear = true })

-- Auto-save on focus loss (Cursor: files.autoSave = onFocusChange).
-- Only ever writes a genuine, user-editable text file. The extra guards matter:
-- display plugins (e.g. snacks.image) write content into a file-backed buffer
-- and set it `nomodifiable`; without the `modifiable`/`readonly`/filetype
-- checks, autosave would persist that and clobber the real file on disk.
local skip_filetypes = { image = true, ["image.nvim"] = true }
vim.api.nvim_create_autocmd({ "BufLeave", "FocusLost" }, {
  group = group,
  callback = function(ev)
    local buf = ev.buf
    local bo = vim.bo[buf]
    if
      bo.modified
      and bo.modifiable
      and not bo.readonly
      and bo.buftype == ""
      and not skip_filetypes[bo.filetype]
      and vim.api.nvim_buf_get_name(buf) ~= ""
    then
      vim.api.nvim_buf_call(buf, function()
        vim.cmd("silent! write")
      end)
    end
  end,
})

-- On startup: if a restart snapshot is waiting, restore it (and skip the tree
-- auto-open). Otherwise open AND focus the file tree when nvim starts with no
-- file argument, so you can navigate it immediately.
vim.api.nvim_create_autocmd("VimEnter", {
  group = group,
  callback = function()
    if require("config.session").pending() then
      vim.schedule(require("config.session").restore)
      return
    end
    -- argc() == 0 means no file/dir was passed. Skip when reading from stdin.
    if vim.fn.argc() == 0 and vim.o.buftype == "" then
      vim.cmd("Neotree focus")
    end
  end,
})
