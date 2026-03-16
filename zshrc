# sources
source .promptrc
[ -f /run/current-system/sw/share/zsh/site-functions/autojump.zsh ] && source /run/current-system/sw/share/zsh/site-functions/autojump.zsh

# aliases
alias lsl='ls -l'
alias nixr='sudo darwin-rebuild switch --flake ~/dotfiles#Julians-MacBook-Pro'
alias gs='git status -s'

# claude code - lives in .local/bin
export PATH="$HOME/.local/bin:$PATH"

# bun completions
[ -s "/Users/julian/.bun/_bun" ] && source "/Users/julian/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
