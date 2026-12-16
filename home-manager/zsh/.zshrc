# Env
export TZ="Asia/Tokyo"
export PATH=$HOME/.local/bin:$PATH
export PATH=$HOME/go/bin:$PATH

# Lima BEGIN
# Make sure iptables and mount.fuse3 are available
PATH="$PATH:/usr/sbin:/sbin"
export PATH
# Lima END

# mise completion
eval "$(mise completion zsh)"

# Ctrl-R history search with fzf
source <(fzf --zsh)

# edit-command-line with vim
autoload -Uz edit-command-line; zle -N edit-command-line
bindkey "^X^E" edit-command-line

# OSC 133 semantic prompt markers. tmux uses them to locate prompt and
# command-output boundaries (previous-prompt -o, pane_command_status,
# pane-command-finished). Scoped to tmux: outside it the terminal's own shell
# integration already emits these.
if [[ -n $TMUX ]]; then
  autoload -Uz add-zsh-hook

  typeset -g _osc133_running=0

  _osc133_preexec() {
    _osc133_running=1
    printf '\033]133;C\033\\'
  }

  _osc133_precmd() {
    local ret=$?
    if (( _osc133_running )); then
      _osc133_running=0
      printf '\033]133;D;%s\033\\' "$ret"
    fi
    # ZLE clears the screen after precmd; emit A when the prompt is rendered.
    local prompt_mark=$'%{\033]133;A\033\\%}'
    if [[ $PROMPT != "$prompt_mark"* ]]; then
      PROMPT="$prompt_mark$PROMPT"
    fi
    # Hand the real status to later precmd hooks (starship renders it).
    return $ret
  }

  add-zsh-hook preexec _osc133_preexec
  add-zsh-hook precmd _osc133_precmd
fi
