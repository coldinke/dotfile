# shortcuts
alias .. "cd .."
alias ll "ls -al"
command -q pyenv; and alias penv pyenv
alias lcurl "curl --noproxy localhost"

# modern tooling
# alias cat bat
command -q dust; and alias du dust
command -q duf; and alias df duf

# git
alias gl "git pull --prune"
alias glog "git log --graph --pretty=format:'%Cred%h%Creset %an: %s - %Creset %C(yellow)%d%Creset %Cgreen(%cr)%Creset' --abbrev-commit --date=relative"
alias gp "git push origin HEAD"
alias gd 'git diff --color | sed "s/^\([^-+ ]*\)[-+ ]/\\1/" | less -r'
alias gc 'git commit'
alias gca 'git commit -a'
alias gco 'git checkout'
alias gb 'git branch'

# Deprecated
## alias ls eza
## alias vim nvim
## alias cd z
