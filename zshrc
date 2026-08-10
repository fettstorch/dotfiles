# sources
source ~/.promptrc
[ -f /run/current-system/sw/share/zsh/site-functions/autojump.zsh ] && source /run/current-system/sw/share/zsh/site-functions/autojump.zsh

export EDITOR=nvim
export VISUAL=nvim

export CLICOLOR=1
export LSCOLORS=exfxcxdxbxegedabagacad

# aliases
alias lsl='ls -l'
alias vim=nvim
alias vi=nvim
alias nixr='sudo darwin-rebuild switch --flake ~/dotfiles#Julians-MacBook-Pro'
alias gs='git status -s'
alias ..='cd ..'
alias tre='tree -C --gitignore --dirsfirst'
alias cat='bat --paging=never'
alias yabair='launchctl stop org.nixos.yabai && launchctl start org.nixos.yabai'

eval "$(mise activate zsh)"

export CLOUDSDK_PYTHON="$(mise which python)"

# machine-local secrets (not tracked in git)
[ -f ~/.zshrc.local ] && source ~/.zshrc.local

# claude code - lives in .local/bin
export PATH="$HOME/.local/bin:$PATH"
