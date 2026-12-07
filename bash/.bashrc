# .bashrc
#
# Read by interactive non-login shells, and sourced by .bash_profile for
# login shells. sshd also reads it for non-interactive commands (scp, rsync,
# `ssh host cmd`), so anything above the interactive check must be silent.

PATH=$PATH:~/usr/bin:~/go/bin:~/.local/bin

# Generated for envman. Do not edit.
[ -s "$HOME/.config/envman/load.sh" ] && source "$HOME/.config/envman/load.sh"

# Not interactive? Stop here. Printing anything would break scp/rsync/sftp.
case $- in
    *i*) ;;
    *) return ;;
esac

# Colors chart: https://linuxconfig.org/bash-prompt-basics
# XXX: Using escape sequences caused problems, so redditor
# /u/raghuvrao helped me out.
# Also referred me to terminfo(1) and bash / Prompting
# PS1="\h [\u:\e[00;36m\w\e[00m]\$ "  - broke things!
# The \[ \] around escapes tell bash they take no space on screen.
PS1='\h [\u:\[\e[00;36m\]\w\[\e[00m\]]\$ '
export SUDO_PS1='\h [\u:\[\e[00;36m\]\w\[\e[00m\]]\$ '

set -o vi

# OS specific settings
case "$OSTYPE" in
    freebsd*)
        LSflags="-FGIash"
        alias nif="sudo service netif restart"
        alias df="df -h"
        alias psa="ps -auxww"
        ;;
    openbsd*)
        LSflags="-Fash"
        alias psa="ps -auxww"
        ;;
    netbsd*)
        LSflags="-Fash"
        alias psa="ps -auxww"
        # Ifconfig isn't in PATH already??
        PATH=$PATH:/sbin
        ;;
    linux-gnu*)
        LSflags="-FGAh --color=auto"
        alias df="df -h"
        alias psa="ps -ef"
        ;;
esac

__have() { command -v "$1" >/dev/null 2>&1; }

export EDITOR=$(command -v nvim || command -v vim || command -v vi)
if [ -z "$EDITOR" ]; then
    echo "No suitable editor found."
fi
alias vi=$EDITOR

alias c="clear"
alias x="exit"
alias cdc="cd; clear"
alias feh="feh --output-dir ~/Downloads/Pictures/feh/ --scale-down "
alias t="task"
__have tty-clock && alias tty-clock="tty-clock -x -c -C 6 -t -B"

# ls customization
export LSCOLORS="gxfxcxdxbxegedabagacad"
alias ls="ls $LSflags"
alias ll="ls -l $LSflags"

export PAGER=$(command -v less || command -v more)
alias mroe="more"

man() {
    LESS_TERMCAP_md=$'\e[01;31m' \
    LESS_TERMCAP_me=$'\e[0m' \
    LESS_TERMCAP_se=$'\e[0m' \
    LESS_TERMCAP_so=$'\e[01;44;33m' \
    LESS_TERMCAP_ue=$'\e[0m' \
    LESS_TERMCAP_us=$'\e[01;32m' \
    command man "$@"
}

peek() { [ -z "${TMUX}" ] && tmux split-window -p 33 "$EDITOR" "$@" || "$EDITOR" "$@"; }
tman () { [ -z "${TMUX}" ] && tmux split-window -h -p 40 "man" "$@" || "man" "$@"; }

jagular() { [ -z "${TMUX}" ] && ssh jagular || tmux new-window -n jagular ssh jagular; tmux last-window || exit; }
tigger() { [ -z "${TMUX}" ] && ssh tigger || tmux new-window -n tigger ssh tigger; tmux last-window|| exit; }

# --- History ---
# ignoreboth: skip duplicates and lines starting with a space
HISTCONTROL=ignoreboth:erasedups
HISTSIZE=50000
HISTFILESIZE=100000
HISTTIMEFORMAT='%F %T  '       # `history` shows when each command ran
shopt -s histappend             # append to the history file, don't overwrite
shopt -s cmdhist                # keep multi-line commands as one entry
# Save each command as soon as it runs, so it survives a crash and other
# shells (tmux panes) can pick it up with `history -n`.
PROMPT_COMMAND="history -a${PROMPT_COMMAND:+; $PROMPT_COMMAND}"

# --- Shell options ---
shopt -s checkwinsize           # update LINES/COLUMNS after each command
shopt -s globstar               # ** matches across directories

# --- Completion ---
# bash-completion package, wherever this OS keeps it: FreeBSD ports, Linux,
# Homebrew.
for i in /usr/local/share/bash-completion/bash_completion.sh \
         /usr/share/bash-completion/bash_completion \
         /etc/bash_completion \
         /opt/homebrew/etc/profile.d/bash_completion.sh
do
    if [ -r "$i" ]; then
        source "$i"
        break
    fi
done

# My own completions and functions
for i in ~/.bash/*
do
    [ -f "$i" ] && source "$i"
done
unset i

# fzf: Ctrl-T (files), Ctrl-R (history), Alt-C (cd), and ** completion.
# fzf 0.48+ prints its own shell setup; older ones ship it as files.
if __have fzf; then
    if fzf_init=$(fzf --bash 2>/dev/null); then
        eval "$fzf_init"
    elif [ -f ~/.fzf.bash ]; then
        source ~/.fzf.bash
    else
        for i in /usr/local/share/examples/fzf/shell \
                 /usr/share/doc/fzf/examples \
                 /usr/share/fzf \
                 /usr/share/fzf/shell
        do
            [ -r "$i/key-bindings.bash" ] && source "$i/key-bindings.bash"
            [ -r "$i/completion.bash" ] && source "$i/completion.bash"
        done
        unset i
    fi
    unset fzf_init
fi

# zoxide: `z foo` jumps to the most-used directory matching foo
__have zoxide && eval "$(zoxide init bash)"

#eval $(thefuck --alias)

# This machine only (not in the repo)
[ -r ~/.bashrc.local ] && source ~/.bashrc.local
unset -f __have
