# shortcuts
alias .. "cd .."
command -q pyenv; and alias penv pyenv
alias lcurl "curl --noproxy localhost"

# modern CLI replacements (with graceful fallback on minimal machines)
if command -q bat
    alias cat "bat --paging=never --style=plain"
end

if command -q eza
    alias ls "eza --icons"
    alias ll "eza -la --icons --git"
    alias lt "eza --tree --level=2 --icons"
else
    alias ll "ls -al"
end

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
