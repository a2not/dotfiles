pane=$1

[[ $(tmux display-message -p -t "$pane" '#{pane_mode}') == copy-mode ]] || exit 0

read_cursor() {
  local position
  position=$(tmux display-message -p -t "$pane" '#{copy_cursor_x} #{copy_cursor_y} #{scroll_position}')
  read -r cursor_x cursor_y scroll_position <<< "$position"
  cursor_line=$((cursor_y - scroll_position))
}

read_cursor
start_x=$cursor_x
start_line=$cursor_line

tmux send-keys -t "$pane" -X next-prompt
read_cursor
(( cursor_line != start_line )) || exit 0

if (( start_line == cursor_line - 1 )); then
  prompt_line=$cursor_line
  tmux send-keys -t "$pane" -X next-prompt
  read_cursor
  if (( cursor_line == prompt_line )); then
    tmux send-keys -t "$pane" -X cursor-up \; send-keys -t "$pane" -X start-of-line
    read_cursor
    if (( cursor_line < start_line )); then
      tmux send-keys -t "$pane" -N "$((start_line - cursor_line))" -X cursor-down
      read_cursor
    fi
    while (( cursor_x < start_x )); do
      tmux send-keys -t "$pane" -X cursor-right
      read_cursor
    done
    if (( cursor_x > start_x )); then
      tmux send-keys -t "$pane" -X cursor-left
    fi
    read_cursor
    if (( cursor_line != start_line || cursor_x != start_x )); then
      printf 'tmux-output-end: unable to restore cursor position\n' >&2
      exit 1
    fi
    exit 0
  fi
fi

tmux send-keys -t "$pane" -X cursor-up \; send-keys -t "$pane" -X end-of-line
