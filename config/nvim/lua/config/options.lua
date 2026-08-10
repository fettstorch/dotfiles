-- Editor options. Faithful port of the previous vimrc, one setting per line.

local opt = vim.opt

opt.number = true -- show the absolute number on the current line (set nu)
opt.relativenumber = true -- show line deltas on every other line, so `Nk`/`Nj` jumps are obvious

-- Indentation, matching the previous vim setup.
opt.autoindent = true -- copy indent from the current line on a new line (set ai)
opt.smartindent = true -- add indent after `{`, keywords, etc. (set si)
opt.smarttab = true -- <Tab> at line start inserts shiftwidth, not tabstop (set smarttab)
opt.tabstop = 4 -- a literal tab renders as 4 columns
opt.shiftwidth = 4 -- >> and autoindent use 4 columns

-- Give every floating window (hover, diagnostics, completion docs, ...) a
-- rounded border by default. Requires Neovim 0.11+.
opt.winborder = "rounded"

-- How long (ms) of idle before CursorHold fires. Drives LSP symbol highlighting;
-- the 4000ms default feels laggy, 250ms is snappy.
opt.updatetime = 250

-- syntax highlighting is on by default in Neovim, so `syntax on` is unneeded.
