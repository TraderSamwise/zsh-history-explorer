#!/bin/zsh
# history-explorer.plugin.zsh
# A zsh plugin to explore temporal context around historical commands

# Configuration (can be overridden in .zshrc)
: ${HISTEXPLORER_CONTEXT:=5}
: ${HISTEXPLORER_TIMESTAMPS:=1}
: ${HISTEXPLORER_KEYBIND:='^E'}

# Format timestamp for display
_histexplorer_format_timestamp() {
  local timestamp="$1"
  date -r "$timestamp" "+%H:%M:%S" 2>/dev/null || echo "??:??:??"
}

# Parse history and find context around a command
_histexplorer_find_context() {
  local search_cmd="$1"
  local context="${2:-$HISTEXPLORER_CONTEXT}"

  # Arrays to store parsed history
  local -a hist_timestamps
  local -a hist_commands
  local target_idx=0

  # Parse the history file
  local idx=0
  local timestamp command

  # Set LC_ALL to handle encoding issues
  local old_lc_all="$LC_ALL"
  export LC_ALL=C

  while IFS= read -r line; do
    # Skip malformed lines
    if [[ ! "$line" =~ ^: ]]; then
      continue
    fi

    # Parse the extended history format: : timestamp:duration;command
    if [[ "$line" =~ ^:\ *([0-9]+):[0-9]+\;(.*)$ ]]; then
      timestamp="${match[1]}"
      command="${match[2]}"
      ((idx++))

      hist_timestamps+=("$timestamp")
      hist_commands+=("$command")

      # Check if this is our target command
      if [[ "$command" == "$search_cmd" ]]; then
        target_idx=$idx
      fi
    fi
  done < ~/.zsh_history

  # Restore LC_ALL
  export LC_ALL="$old_lc_all"

  # If we didn't find exact match, use the last entry
  if [[ $target_idx -eq 0 ]]; then
    target_idx=$idx
  fi

  # Calculate range
  local start_idx=$((target_idx - context))
  local end_idx=$((target_idx + context))

  [[ $start_idx -lt 1 ]] && start_idx=1
  [[ $end_idx -gt $idx ]] && end_idx=$idx

  # Build output array
  local -a context_lines
  local offset line_text

  for i in {$start_idx..$end_idx}; do
    offset=$((i - target_idx))

    if [[ $HISTEXPLORER_TIMESTAMPS -eq 1 ]]; then
      local ts=$(_histexplorer_format_timestamp "${hist_timestamps[$i]}")
      printf -v line_text "  [%+3d]  %s  %s" "$offset" "$ts" "${hist_commands[$i]}"
    else
      printf -v line_text "  [%+3d]  %s" "$offset" "${hist_commands[$i]}"
    fi

    if [[ $i -eq $target_idx ]]; then
      line_text="$line_text  ← Current"
    fi

    context_lines+=("$line_text")
  done

  # Store for later use
  _histexplorer_context_commands=("${hist_commands[@]}")
  _histexplorer_target_idx=$target_idx
  _histexplorer_start_idx=$start_idx
  _histexplorer_end_idx=$end_idx

  # Print output
  printf "%s\n" "${context_lines[@]}"
}

# Main widget function
_history_explorer_widget() {
  # Save current state
  local original_buffer="$BUFFER"
  local original_cursor="$CURSOR"

  # Use the current buffer content, or get the last command
  local search_cmd="$BUFFER"
  if [[ -z "$search_cmd" ]]; then
    # Get last command from history
    search_cmd=$(fc -ln -1 2>/dev/null | sed 's/^[[:space:]]*//')
  fi

  if [[ -z "$search_cmd" ]]; then
    zle -M "No command in buffer"
    return 0
  fi

  # Clear screen and show header
  echo "\n"
  echo "═══ History Context Explorer ═══"
  echo "Showing commands around: $search_cmd"
  echo ""

  # Get and display context
  _histexplorer_find_context "$search_cmd"

  echo ""
  echo "Select command (enter offset like -2, +3, or 0) or press Esc/q to cancel:"

  # Read user input
  local selection
  read -r selection

  if [[ -z "$selection" ]] || [[ "$selection" == "q" ]] || [[ "$selection" == $'\e' ]]; then
    # Cancel - restore original
    BUFFER="$original_buffer"
    CURSOR="$original_cursor"
    zle reset-prompt
    return 0
  fi

  # Validate selection is a number
  if [[ ! "$selection" =~ ^[+-]?[0-9]+$ ]]; then
    echo "Invalid selection. Press Enter to continue..."
    read -k1
    BUFFER="$original_buffer"
    CURSOR="$original_cursor"
    zle reset-prompt
    return 0
  fi

  # Calculate the target index
  local selected_idx=$((_histexplorer_target_idx + selection))

  # Check bounds
  if [[ $selected_idx -lt 1 ]] || [[ $selected_idx -gt ${#_histexplorer_context_commands[@]} ]]; then
    echo "Selection out of range. Press Enter to continue..."
    read -k1
    BUFFER="$original_buffer"
    CURSOR="$original_cursor"
    zle reset-prompt
    return 0
  fi

  # Get the selected command
  local selected_command="${_histexplorer_context_commands[$selected_idx]}"

  if [[ -z "$selected_command" ]]; then
    echo "Could not find command at offset $selection. Press Enter to continue..."
    read -k1
    BUFFER="$original_buffer"
    CURSOR="$original_cursor"
    zle reset-prompt
    return 0
  fi

  # Put selected command in buffer
  BUFFER="$selected_command"
  CURSOR=$#BUFFER

  zle reset-prompt
}

# Register the widget
zle -N _history_explorer_widget

# Bind to key (default Ctrl+E)
bindkey "${HISTEXPLORER_KEYBIND}" _history_explorer_widget

# Show load message
[[ -n "$HISTEXPLORER_VERBOSE" ]] && echo "history-explorer loaded. Press ${HISTEXPLORER_KEYBIND} to explore history context."
