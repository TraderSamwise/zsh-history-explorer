#!/bin/zsh
# history-explorer.plugin.zsh
# A zsh plugin to explore temporal context around historical commands

# Configuration (can be overridden in .zshrc)
: ${HISTEXPLORER_CONTEXT:=5}
: ${HISTEXPLORER_TIMESTAMPS:=1}
: ${HISTEXPLORER_KEYBIND:='^E'}

# Terminal escape codes
_HISTEXPLORER_BOLD="\033[1m"
_HISTEXPLORER_REVERSE="\033[7m"
_HISTEXPLORER_RESET="\033[0m"
_HISTEXPLORER_CLEAR_LINE="\033[2K"
_HISTEXPLORER_CURSOR_UP="\033[1A"

# Format timestamp for display
_histexplorer_format_timestamp() {
  local timestamp="$1"
  date -r "$timestamp" "+%H:%M:%S" 2>/dev/null || echo "??:??:??"
}

# Parse entire history into arrays
_histexplorer_load_history() {
  # Clear any previous state
  _histexplorer_all_timestamps=()
  _histexplorer_all_commands=()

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

      _histexplorer_all_timestamps+=("$timestamp")
      _histexplorer_all_commands+=("$command")
    fi
  done < ~/.zsh_history

  # Restore LC_ALL
  export LC_ALL="$old_lc_all"

  _histexplorer_total_count=$idx
}

# Find the index of a command in history
_histexplorer_find_command() {
  local search_cmd="$1"
  local target_idx=0

  # Search backwards (most recent first)
  for i in {$_histexplorer_total_count..1}; do
    if [[ "${_histexplorer_all_commands[$i]}" == "$search_cmd" ]]; then
      target_idx=$i
      break
    fi
  done

  # If not found, use last entry
  if [[ $target_idx -eq 0 ]]; then
    target_idx=$_histexplorer_total_count
  fi

  echo $target_idx
}

# Render the visible window with highlighting
_histexplorer_render_ui() {
  local current_idx="$1"
  local window_start="$2"
  local window_size="$3"

  # Clear previous output
  echo -en "${_HISTEXPLORER_CLEAR_LINE}\r"

  # Calculate window end
  local window_end=$((window_start + window_size - 1))
  [[ $window_end -gt $_histexplorer_total_count ]] && window_end=$_histexplorer_total_count

  # Render header
  echo "═══ History Context Explorer ═══"
  echo "Use ↑/↓ arrows to navigate, Enter to select, ESC to cancel"
  echo ""

  # Render visible lines
  for i in {$window_start..$window_end}; do
    local offset=$((i - _histexplorer_original_idx))
    local ts=""
    local line_text=""

    if [[ $HISTEXPLORER_TIMESTAMPS -eq 1 ]]; then
      ts=$(_histexplorer_format_timestamp "${_histexplorer_all_timestamps[$i]}")
      printf -v line_text "  [%+3d]  %s  %s" "$offset" "$ts" "${_histexplorer_all_commands[$i]}"
    else
      printf -v line_text "  [%+3d]  %s" "$offset" "${_histexplorer_all_commands[$i]}"
    fi

    # Highlight current line
    if [[ $i -eq $current_idx ]]; then
      echo -en "${_HISTEXPLORER_REVERSE}${_HISTEXPLORER_BOLD}${line_text}${_HISTEXPLORER_RESET}\n"
    else
      echo "$line_text"
    fi
  done

  echo ""
  echo "Position: $current_idx / $_histexplorer_total_count"
}

# Interactive selection loop
_histexplorer_interactive_select() {
  local initial_idx="$1"
  local current_idx=$initial_idx
  local window_size=$((HISTEXPLORER_CONTEXT * 2 + 1))

  # Calculate initial window start (center on current)
  local window_start=$((current_idx - HISTEXPLORER_CONTEXT))
  [[ $window_start -lt 1 ]] && window_start=1

  # Store original position
  _histexplorer_original_idx=$initial_idx

  # Initial render
  _histexplorer_render_ui "$current_idx" "$window_start" "$window_size"

  # Interactive loop
  local key
  local selected_command=""

  while true; do
    # Read a single key
    read -k1 key

    # Handle escape sequences (arrow keys)
    if [[ "$key" == $'\e' ]]; then
      # Might be escape key alone or start of escape sequence
      read -t 0.01 -k1 key2
      if [[ $? -eq 0 && "$key2" == "[" ]]; then
        # It's an escape sequence
        read -k1 key3
        if [[ "$key3" == "A" ]]; then
          # Up arrow
          if [[ $current_idx -gt 1 ]]; then
            ((current_idx--))

            # Scroll window up if cursor reaches top
            if [[ $current_idx -lt $window_start ]]; then
              ((window_start--))
            fi
          fi
        elif [[ "$key3" == "B" ]]; then
          # Down arrow
          if [[ $current_idx -lt $_histexplorer_total_count ]]; then
            ((current_idx++))

            # Scroll window down if cursor reaches bottom
            local window_end=$((window_start + window_size - 1))
            if [[ $current_idx -gt $window_end ]]; then
              ((window_start++))
            fi
          fi
        fi

        # Clear screen and re-render
        local lines_to_clear=$((window_size + 5))
        for ((i=0; i<$lines_to_clear; i++)); do
          echo -en "${_HISTEXPLORER_CURSOR_UP}${_HISTEXPLORER_CLEAR_LINE}"
        done
        echo -en "\r"

        _histexplorer_render_ui "$current_idx" "$window_start" "$window_size"
      else
        # Just ESC key - cancel
        return 1
      fi
    elif [[ "$key" == $'\n' ]]; then
      # Enter key - select current
      selected_command="${_histexplorer_all_commands[$current_idx]}"
      echo "$selected_command"
      return 0
    elif [[ "$key" == "q" ]]; then
      # q key - cancel
      return 1
    fi
  done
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

  # Load all history
  _histexplorer_load_history

  if [[ $_histexplorer_total_count -eq 0 ]]; then
    zle -M "No history found"
    return 0
  fi

  # Find the command
  local target_idx=$(_histexplorer_find_command "$search_cmd")

  # Clear screen and enter interactive mode
  echo "\n"

  # Run interactive selection
  local selected_command
  selected_command=$(_histexplorer_interactive_select "$target_idx")
  local exit_code=$?

  if [[ $exit_code -eq 0 && -n "$selected_command" ]]; then
    # User selected a command
    BUFFER="$selected_command"
    CURSOR=$#BUFFER
  else
    # User cancelled
    BUFFER="$original_buffer"
    CURSOR="$original_cursor"
  fi

  zle reset-prompt
}

# Register the widget
zle -N _history_explorer_widget

# Bind to key (default Ctrl+E)
bindkey "${HISTEXPLORER_KEYBIND}" _history_explorer_widget

# Show load message
[[ -n "$HISTEXPLORER_VERBOSE" ]] && echo "history-explorer loaded. Press ${HISTEXPLORER_KEYBIND} to explore history context."
