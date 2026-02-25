# History Explorer - Usage Examples

## Quick Start

1. **Find a command in your history**
   ```bash
   # Method 1: Use arrow keys
   $ ↑ ↑ ↑  # Navigate to "docker-compose up"

   # Method 2: Search incrementally
   $ docker  # Type and press ↑

   # Method 3: Use Ctrl+R
   $ # Press Ctrl+R and type "docker"
   ```

2. **Press Ctrl+E to explore context**
   ```
   ═══ History Context Explorer ═══
   Showing commands around: docker-compose up

     [-5]  11:45:10  cd ~/projects/api
     [-4]  11:45:15  git pull
     [-3]  11:45:20  npm install
     [-2]  11:45:45  export DB_URL=postgresql://...
     [-1]  11:46:00  ./scripts/build.sh
     [0]   11:46:30  docker-compose up         ← Current
     [+1]  11:47:05  curl localhost:8080/health
     [+2]  11:47:10  docker-compose logs app
     [+3]  11:47:25  git commit -m "fix"
     [+4]  11:47:30  git push
     [+5]  11:47:35  cd ../frontend

   Select command (enter offset like -2, +3, or 0) or press Esc/q to cancel:
   ```

3. **Select a command to run**
   ```
   -2  # Type the offset and press Enter

   $ export DB_URL=postgresql://...  # Command appears in your prompt
   ```

## Real-World Scenarios

### Scenario 1: Debugging API Setup

You remember running a curl command that worked, but forgot what environment variables you set first:

```bash
$ curl  # Press ↑ to find "curl localhost:8080/api/users"
$ # Press Ctrl+E

═══ History Context Explorer ═══
  [-3]  export API_KEY=abc123
  [-2]  export DB_URL=postgres://localhost/mydb
  [-1]  ./start-server.sh
  [0]   curl localhost:8080/api/users         ← Current
  [+1]  curl localhost:8080/api/posts

$ -3  # Select the API_KEY export
$ export API_KEY=abc123  # Now you have it!
```

### Scenario 2: Remembering Docker Workflow

You ran `docker-compose up` before, but need to remember the full workflow:

```bash
$ docker-compose  # Press ↑
$ # Press Ctrl+E

═══ History Context Explorer ═══
  [-4]  docker network create mynet
  [-3]  docker volume create mydata
  [-2]  cp .env.example .env
  [-1]  docker-compose build
  [0]   docker-compose up -d                  ← Current
  [+1]  docker-compose logs -f
  [+2]  docker-compose exec app bash

# Now you remember: need to create network and volume first!
$ -4
$ docker network create mynet
```

### Scenario 3: Git Workflow

You want to remember your commit workflow:

```bash
$ git push  # Press ↑
$ # Press Ctrl+E

═══ History Context Explorer ═══
  [-5]  git add src/
  [-4]  npm test
  [-3]  git commit -m "feat: add user auth"
  [-2]  git pull --rebase origin main
  [-1]  npm run build
  [0]   git push origin feature/auth          ← Current
  [+1]  gh pr create

# Aha! I need to run tests and build before pushing
```

## Advanced Usage

### Finding Similar Commands

If you don't have the exact command in your buffer, just type part of it:

```bash
$ npm  # Type just "npm"
$ # Press Ctrl+E
# Shows context around the most recent npm command
```

### Working with Long Commands

Long commands are shown in full:

```bash
$ docker run --name mycontainer -v /local:/container -p 8080:80 -e VAR=value myimage
$ # Press Ctrl+E
# You'll see the full command with all flags
```

### Canceling

Press `q` or `Esc` or just hit Enter with no input to cancel and return to your original command.

## Tips & Tricks

### 1. Use with Atuin
History Explorer works great with Atuin:
```bash
$ # Press Ctrl+A to search with Atuin
$ # Find your command
$ # Press Ctrl+E to see temporal context
```

### 2. Find Setup Scripts
When you find a command that requires setup, use negative offsets to see what was done first:
```bash
$ some-complex-command
$ # Press Ctrl+E, then select -5, -4, -3 to see setup steps
```

### 3. Find Debugging Commands
After running a command, use positive offsets to see what debugging commands you ran:
```bash
$ docker-compose up
$ # Press Ctrl+E, then select +1, +2 to see logs/exec commands
```

### 4. Reproduce Workflows
When you need to reproduce a multi-step workflow:
1. Find the final command
2. Press Ctrl+E
3. Note the sequence of negative offsets
4. Run them in order

## Configuration Examples

### Show More Context

Want to see 10 commands before/after instead of 5?

```zsh
# Add to ~/.zshrc before sourcing the plugin
HISTEXPLORER_CONTEXT=10
source ~/.zsh/plugins/history-explorer/history-explorer.plugin.zsh
```

### Hide Timestamps

Prefer a cleaner view without timestamps?

```zsh
HISTEXPLORER_TIMESTAMPS=0
source ~/.zsh/plugins/history-explorer/history-explorer.plugin.zsh
```

Output:
```
  [-3]  npm install
  [-2]  export DB_URL=...
  [-1]  ./scripts/build.sh
  [0]   docker-compose up         ← Current
```

### Use Different Keybinding

Ctrl+E conflicts with another tool?

```zsh
# Use Ctrl+X instead
HISTEXPLORER_KEYBIND='^X'
source ~/.zsh/plugins/history-explorer/history-explorer.plugin.zsh
```

## Troubleshooting

### "No command in buffer"

This happens when you press Ctrl+E without a command. Either:
- Navigate to a command with ↑/↓ first, or
- Type part of a command before pressing Ctrl+E

### Context shows wrong command

The plugin finds the most recent matching command. If you have duplicates, it will show context for the most recent one. Use more specific search terms or navigate to the exact command with ↑/↓ before pressing Ctrl+E.

### Timestamps show "??:??:??"

Your history file doesn't have timestamps. Enable extended history:

```zsh
# Add to ~/.zshrc
setopt EXTENDED_HISTORY
```

New commands will have timestamps, but old ones won't.
