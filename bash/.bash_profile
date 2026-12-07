# .bash_profile
# $ Id: $

# .bash_profile is used for login shells (so is mutually exclusing of
# .bashrc)

SSH_ENV="$HOME/.ssh/environment"

function start_agent {
    echo "Initialising new SSH agent..."
    /usr/bin/ssh-agent | sed 's/^echo/#echo/' > "${SSH_ENV}"
    echo succeeded
    chmod 600 "${SSH_ENV}"
    . "${SSH_ENV}" > /dev/null
    /usr/bin/ssh-add;
}

# Source SSH settings, if applicable

if [ -f "${SSH_ENV}" ]; then
    . "${SSH_ENV}" > /dev/null
    # ssh-add exits 2 when it can't reach an agent. (The old ps -ef check
    # meant something else on FreeBSD, where -e shows environments.)
    ssh-add -l >/dev/null 2>&1
    [ $? -eq 2 ] && start_agent
else
    start_agent;
fi

# I want my bashrc
[ -r ~/.bashrc ] && source ~/.bashrc
