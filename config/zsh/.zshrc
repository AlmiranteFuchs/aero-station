# aero-station · .zshrc - leve, sem oh-my-zsh, com cara de y2k

# historia
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE

# completacao
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'

# plugins (instalados via pacman)
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh 2>/dev/null
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh 2>/dev/null

# prompt: usuario@host em azul aero, dir em verde, git branch se tiver
autoload -Uz vcs_info
precmd() { vcs_info }
zstyle ':vcs_info:git:*' formats ' %F{magenta}(%b)%f'
setopt PROMPT_SUBST
PROMPT='%F{cyan}%n@%m%f %F{green}%~%f${vcs_info_msg_0_}
%F{blue}>%f '

# atalhos de edicao
bindkey -e
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[3~' delete-char

# aliases
alias ll='ls -lah --color=auto'
alias la='ls -A --color=auto'
alias gs='git status'
alias gd='git diff'
alias gl='git log --oneline --graph -15'
alias dots='cd ~/aero-station'
alias wpaper='~/aero-station/scripts/wallpaper.sh'
alias cls='clear'
alias ..='cd ..'
alias ...='cd ../..'
alias tempo='~/.config/eww/scripts/weather.sh --getdata && cat ~/.cache/eww/weather 2>/dev/null'

# path
export PATH="$HOME/.local/bin:$PATH"
export EDITOR=nvim
export BROWSER=waterfox

# boas-vindas y2k: so em shell interativo de terminal (nao em scripts/scp)
if [[ -o interactive ]] && [[ -z "$FASTFETCH_SHOWN" ]] && command -v fastfetch >/dev/null; then
  export FASTFETCH_SHOWN=1
  fastfetch
fi
