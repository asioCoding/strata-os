HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt HIST_IGNORE_DUPS SHARE_HISTORY AUTO_CD

alias ll='ls -lah --color=auto'
alias ls='ls --color=auto'
alias cat='cat'
alias sys='osctl doctor'
alias reload='osctl reload'
alias customize='osctl customize'
alias update='osctl update'
alias clean='osctl clean'

if [[ -f /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
  source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
fi
if [[ -f /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
  source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi
if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi
