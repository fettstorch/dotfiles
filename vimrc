"settings
set nu "show linenumbers
set ai "Auto indent
set si "Smart indent
set smarttab "indent cursor in insert mode to actual beginning of the line over tabs/white spaces
set tabstop=4
set shiftwidth=4
syntax on "activate syntax highlighting

"mappings
"switching splitview easily
nmap <C-J> <C-W><C-J>
nmap <C-K> <C-W><C-K>
nmap <C-L> <C-W><C-L>
nmap <C-H> <C-W><C-H>
"Tab creation like Firefox
nmap <C-t> :tabnew<CR>
"switching tabs easily
nmap <C-n> :tabn<CR>
nmap <C-b> :tabp<CR>
"open current file with system default app
nmap <F10> :silent !open %<CR>:redraw!<CR>
imap <F10> <Esc>:w<CR>:silent !open %<CR>:redraw!<CR>
"run current file with bun
nmap <F12> :!bun %<CR>
imap <F12> <Esc>:w<CR>:!bun %<CR>
