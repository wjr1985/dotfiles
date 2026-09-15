# Sourced by the Bash login profile installed by setup_steamos_fish.sh.
# Only hand interactive SSH terminals to fish. Keep remote commands and file
# transfers in Bash, and let users start a nested Bash without bouncing back.
if [[ $- == *i* && -n ${SSH_TTY:-} && -z ${BASH_EXECUTION_STRING:-} &&
      -z ${STEAMOS_SSH_FISH_STARTED:-} &&
      -x /home/linuxbrew/.linuxbrew/bin/fish ]]; then
    export STEAMOS_SSH_FISH_STARTED=1
    exec /home/linuxbrew/.linuxbrew/bin/fish --login
fi
