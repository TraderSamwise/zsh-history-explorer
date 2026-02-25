# Interactive Navigation Demo

## New Features in v2.0

### Visual Highlighting
The currently selected command is **highlighted** with reverse video (white text on black background, or vice versa depending on your terminal theme).

### Arrow Key Navigation
- **↑ (Up Arrow)**: Move to previous command in history
- **↓ (Down Arrow)**: Move to next command in history
- **Enter**: Load selected command into prompt (doesn't execute)
- **ESC or q**: Cancel and return to original command

### Automatic Scrolling
When you navigate beyond the visible window:
- Moving up past the top: Window scrolls up to show earlier commands
- Moving down past the bottom: Window scrolls down to show later commands
- The visible window size is `HISTEXPLORER_CONTEXT * 2 + 1` (default: 11 lines)

### Edge Case Handling
- **At beginning of history**: Up arrow stops at first command
- **At end of history**: Down arrow stops at last command
- **Position indicator**: Shows "Position: X / Total" at bottom

## Usage Example

```bash
# 1. Find a command
$ docker-compose up  # Press ↑ to find this

# 2. Press Ctrl+E
# You'll see:
═══ History Context Explorer ═══
Use ↑/↓ arrows to navigate, Enter to select, ESC to cancel

  [-5]  11:45:10  cd ~/projects/api
  [-4]  11:45:15  git pull
  [-3]  11:45:20  npm install
  [-2]  11:45:45  export DB_URL=...
  [-1]  11:46:00  ./scripts/build.sh
> [0]   11:46:30  docker-compose up         ← HIGHLIGHTED (reverse video)
  [+1]  11:47:05  curl localhost:8080/health
  [+2]  11:47:10  docker-compose logs app
  [+3]  11:47:25  git commit -m "fix"
  [+4]  11:47:30  git push

Position: 1247 / 2000

# 3. Press ↑ twice to select [-2]
# 4. Press Enter
# Result: "export DB_URL=..." appears in your prompt, ready to edit/run
```

## Visual Feedback

### Before (v1.0)
```
Select command (enter offset like -2, +3, or 0) or press Esc/q to cancel:
-2  # You type this
```

### After (v2.0)
```
  [-3]  11:45:20  npm install
> [-2]  11:45:45  export DB_URL=...         ← HIGHLIGHTED, just press Enter!
  [-1]  11:46:00  ./scripts/build.sh
```

## Benefits

1. **Faster**: No typing numbers, just arrow keys
2. **Clearer**: See exactly what you're selecting
3. **Explorable**: Navigate through entire history, not just visible window
4. **Visual**: Highlighted selection makes it obvious what you'll get

## Technical Details

- Uses ANSI escape codes for terminal control
- Implements scrolling window algorithm
- Handles escape sequences for arrow keys
- Edge-case protected (won't go out of bounds)
- Works with any terminal that supports ANSI escape codes

## Configuration

Same as before, but now affects window size:

```zsh
# Show more context (bigger scrolling window)
HISTEXPLORER_CONTEXT=10  # Shows 21 lines (10 before + 1 current + 10 after)

# Show less context (smaller, faster)
HISTEXPLORER_CONTEXT=3   # Shows 7 lines (3 before + 1 current + 3 after)
```

## Compatibility

Tested on:
- macOS Terminal
- iTerm2
- zsh 5.0+

Should work on any ANSI-compatible terminal.
