#!/usr/bin/env zsh
# Alias Module - Default Helpful Aliases
# These are commonly useful aliases that can be enabled

# Navigation shortcuts
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias ~='cd ~'
alias -- -='cd -'

# Enhanced ls commands (if not already defined by system module)
if ! alias ll >/dev/null 2>&1; then
    alias ll='ls -lh'
fi
if ! alias la >/dev/null 2>&1; then
    alias la='ls -lAh'
fi
if ! alias lt >/dev/null 2>&1; then
    alias lt='ls -ltrh'
fi

# Safety aliases
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'
alias mkdir='mkdir -p'

# Disk usage
alias du='du -h'
alias df='df -h'

# Process management
alias ps='ps aux'
# Note: psg is provided as a function in the system module

# Quick editing
alias v='${EDITOR:-vim}'
alias vi='${EDITOR:-vim}'

# Clear screen
alias c='clear'
alias cls='clear'

# History
alias h='history'
alias hg='history | grep'

# Confirmation for dangerous operations
alias chown='chown --preserve-root'
alias chmod='chmod --preserve-root'
alias chgrp='chgrp --preserve-root'

# System info
alias meminfo='free -h'
alias cpuinfo='lscpu'

# Network helpers
# Note: myip is provided as a function in the system module
alias localip='hostname -I | cut -d" " -f1'
alias ports='netstat -tulanp'

# Quick shortcuts
alias now='date +"%Y-%m-%d %H:%M:%S"'
alias week='date +%V'
alias path='echo -e ${PATH//:/\\n}'

# Make grep colorful
alias grep='grep --color=auto'
alias egrep='egrep --color=auto'
alias fgrep='fgrep --color=auto'

# Reload shell
alias reload='exec zsh'

# Show open ports
alias listening='lsof -P -i -n | grep LISTEN'

# Quick server
# Note: serve is provided as a function in the dev module

# JSON formatting
alias json='python3 -m json.tool'

# URL encoding/decoding
alias urlencode='python3 -c "import sys, urllib.parse as ul; print(ul.quote_plus(sys.argv[1]))"'
alias urldecode='python3 -c "import sys, urllib.parse as ul; print(ul.unquote_plus(sys.argv[1]))"'

# Git shortcuts (if not using git module)
# Note: g is provided as a function in the git module
alias ga='git add'
alias gaa='git add .'
alias gc='git commit'
alias gcm='git commit -m'
alias gp='git push'
alias gpl='git pull'
alias gs='git status'
alias gd='git diff'
alias gl='git log --oneline --graph --decorate'
alias gb='git branch'
alias gco='git checkout'

# Docker shortcuts
alias d='docker'
alias dc='docker-compose'
alias dps='docker ps'
alias dpsa='docker ps -a'
alias di='docker images'
alias dex='docker exec -it'
alias dlog='docker logs -f'
alias dstop='docker stop $(docker ps -q)'
alias drm='docker rm $(docker ps -aq)'

# Kubernetes shortcuts
alias k='kubectl'
alias kgp='kubectl get pods'
alias kgs='kubectl get services'
alias kgd='kubectl get deployments'
alias klog='kubectl logs -f'
alias kex='kubectl exec -it'

# NPM/Yarn shortcuts
alias ni='npm install'
alias nid='npm install --save-dev'
alias nig='npm install -g'
alias nis='npm install --save'
alias nrs='npm run serve'
alias nrb='npm run build'
alias nrd='npm run dev'
alias nrt='npm run test'

alias yi='yarn install'
alias ya='yarn add'
alias yad='yarn add --dev'
alias yrs='yarn run serve'
alias yrb='yarn run build'
alias yrd='yarn run dev'
alias yrt='yarn run test'

# Quick notes
alias notes='${EDITOR:-vim} ~/notes.txt'

# Weather (requires curl)
alias weather='curl wttr.in'

# Create a quick backup
alias backup='rsync -av --progress'

# Show most used commands
alias topcmd='history | awk "{print \$2}" | sort | uniq -c | sort -rn | head -10'

# File count
alias count='find . -type f | wc -l'

# Disk usage sorted
alias ducks='du -cks * | sort -rn | head -11'

# Colorize diff
if command -v colordiff >/dev/null 2>&1; then
    alias diff='colordiff'
fi

# Better cat if bat is available
if command -v bat >/dev/null 2>&1; then
    alias cat='bat'
fi

# Better find if fd is available
if command -v fd >/dev/null 2>&1; then
    alias find='fd'
fi
