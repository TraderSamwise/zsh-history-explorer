# Zsh History Explorer

A lightweight zsh plugin that lets you explore the temporal context around any command in your shell history. See what you ran before and after a command to remember the full workflow.

## Problem It Solves

Ever found a command in your history and thought "What did I run right before this?" or "What was the next step?"

**Before:** You find `docker-compose up` in your history but forgot what setup commands you ran first.

**After:** Press `Ctrl+E` and see:
```
  [-3]  11:45:20  npm install
  [-2]  11:45:45  export DB_URL=...
  [-1]  11:46:00  ./scripts/build.sh
  [0]   11:46:30  docker-compose up         ← Current
  [+1]  11:47:05  curl localhost:8080/health
  [+2]  11:47:10  docker-compose logs app
```

## Features

- 🕐 **Temporal Context**: See commands before and after any history entry
- ⌨️  **Interactive Navigation**: Use arrow keys to navigate, Enter to select
- 🎯 **Visual Highlighting**: Current selection is highlighted
- 📜 **Scrolling Window**: Navigate beyond visible history with automatic scrolling
- 📅 **Timestamps**: Shows when each command was run
- 🚀 **Zero Dependencies**: Pure zsh, no external tools needed
- 🔧 **Works with Everything**: Compatible with Atuin, fzf, and standard history search

## Requirements

- zsh 5.0 or later
- `EXTENDED_HISTORY` option enabled (for timestamps)

## Installation

### Manual Installation

1. Create the plugin directory:
```bash
mkdir -p ~/.zsh/plugins/history-explorer
```

2. Download the plugin:
```bash
curl -o ~/.zsh/plugins/history-explorer/history-explorer.plugin.zsh \
  https://raw.githubusercontent.com/TraderSamwise/zsh-history-explorer/master/history-explorer.plugin.zsh
```

3. Add to your `~/.zshrc`:
```zsh
# Load history explorer
source ~/.zsh/plugins/history-explorer/history-explorer.plugin.zsh
```

4. Ensure extended history is enabled in `~/.zshrc`:
```zsh
setopt EXTENDED_HISTORY
```

5. Reload your shell:
```bash
source ~/.zshrc
```

### Quick Install (Recommended)

```bash
curl -fsSL https://raw.githubusercontent.com/TraderSamwise/zsh-history-explorer/master/install.sh | bash
```

### Oh-My-Zsh Installation

```bash
git clone https://github.com/TraderSamwise/zsh-history-explorer \
  ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/history-explorer
```

Add to your `~/.zshrc` plugins:
```zsh
plugins=(... history-explorer)
```

## Usage

### Basic Workflow

1. **Find a command** using your normal history search:
   - Press `↑` to cycle through history, or
   - Press `Ctrl+R` for incremental search, or
   - Use Atuin (`Ctrl+A`) if installed

2. **Press `Ctrl+E`** to open the interactive explorer

3. **Navigate with arrow keys**:
   - `↑` / `↓` to move through history
   - Highlighted line shows your current selection
   - Window automatically scrolls when you reach the edges

4. **Select a command**: Press `Enter` to load it into your prompt

5. **Cancel**: Press `ESC` or `q` to exit without selecting

### Example Session

```bash
$ docker  # Type and press ↑ to search
docker-compose up  # Found it!

# Press Ctrl+E - Interactive explorer opens
═══ History Context Explorer ═══
Use ↑/↓ arrows to navigate, Enter to select, ESC to cancel

  [-5]  11:45:10  cd ~/projects/api
  [-4]  11:45:15  git pull
  [-3]  11:45:20  npm install
  [-2]  11:45:45  export DB_URL=postgresql://...
  [-1]  11:46:00  ./scripts/build.sh
  [0]   11:46:30  docker-compose up         ← HIGHLIGHTED
  [+1]  11:47:05  curl localhost:8080/health
  [+2]  11:47:10  docker-compose logs app
  [+3]  11:47:25  git commit -m "fix"
  [+4]  11:47:30  git push

Position: 1247 / 2000

# Press ↑ twice to select export command, then Enter
  [+5]  11:47:35  cd ../frontend

Select command (enter offset like -2, +3, or 0) or press Esc/q to cancel:
-2  # Run the export command

$ export DB_URL=postgresql://...  # Command appears in prompt
```

## Configuration

Add these variables to your `~/.zshrc` before sourcing the plugin:

```zsh
# Number of commands to show before and after (default: 5)
HISTEXPLORER_CONTEXT=5

# Show timestamps (1) or hide them (0) (default: 1)
HISTEXPLORER_TIMESTAMPS=1

# Keybinding (default: '^E' for Ctrl+E)
HISTEXPLORER_KEYBIND='^E'

# Show load message when plugin loads (default: off)
HISTEXPLORER_VERBOSE=1
```

### Custom Keybinding Examples

```zsh
# Use Ctrl+X instead
HISTEXPLORER_KEYBIND='^X'

# Use Alt+E (Meta+E)
HISTEXPLORER_KEYBIND='^[e'

# Use Ctrl+Space
HISTEXPLORER_KEYBIND='^@'
```

## Comparison with Other Tools

| Feature | history-explorer | Atuin | fzf |
|---------|-----------------|-------|-----|
| Temporal context | ✅ | ❌ | ❌ |
| Search history | ❌ (use with it) | ✅ | ✅ |
| Zero dependencies | ✅ | ❌ | ❌ |
| Timestamps | ✅ | ✅ | ❌ |
| Works offline | ✅ | ✅ | ✅ |

**Use together**: This plugin complements tools like Atuin and fzf. Use them to search, then use history-explorer to see context.

## Troubleshooting

### Timestamps not showing

Your zsh history needs to be configured with timestamps:

```zsh
# Add to ~/.zshrc
setopt EXTENDED_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_FIND_NO_DUPS
```

### Ctrl+E doesn't work

Check if the keybinding is already taken:

```bash
# See what Ctrl+E is bound to
bindkey | grep '\^E'
```

Change the keybinding in your `~/.zshrc`:

```zsh
HISTEXPLORER_KEYBIND='^X'  # Use Ctrl+X instead
source ~/.zsh/plugins/history-explorer/history-explorer.plugin.zsh
```

### History file not found

The plugin expects history at `~/.zsh_history`. Check your configuration:

```bash
echo $HISTFILE
```

If it's different, create a symlink:

```bash
ln -s $HISTFILE ~/.zsh_history
```

## How It Works

1. Reads your zsh history file (`~/.zsh_history`)
2. Parses the extended history format: `: timestamp:duration;command`
3. Finds the current command's position in history
4. Displays N commands before and after (default: 5)
5. Lets you select and run any command from the context

## License

MIT License - see LICENSE file for details

## Contributing

Contributions welcome! Please open an issue or PR on GitHub.

## Author

Built with ❤️ for the zsh community
