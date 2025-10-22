# Alias Module

Comprehensive alias management system for organizing and managing shell aliases.

## Features

- ✅ Add, remove, list, and search aliases
- 📂 Organize aliases into categories
- 💾 Persistent storage of custom aliases
- 📤 Import/export functionality
- 🔄 Easy reload without restarting shell
- 🔍 Search aliases by name or command
- 💡 Helpful default aliases included

## Quick Start

```bash
# Add a simple alias
alias-cmd add ll 'ls -lah'

# Add a categorized alias
alias-cmd add gst 'git status' git

# List all aliases
alias-cmd list

# Search for aliases
alias-cmd search git

# Remove an alias
alias-cmd remove ll
```

## Commands

### Core Commands

- `alias-cmd add <name> <command> [category]` - Add or update an alias
- `alias-cmd remove <name>` - Remove an alias
- `alias-cmd list [category]` - List all or filtered aliases
- `alias-cmd show <name>` - Show specific alias details
- `alias-cmd search <term>` - Search aliases by name or command

### Management Commands

- `alias-cmd edit` - Open alias configuration in editor
- `alias-cmd reload` - Reload aliases from config file
- `alias-cmd backup` - Create backup of aliases
- `alias-cmd categories` - List all categories

### Import/Export

- `alias-cmd import <file>` - Import aliases from file
- `alias-cmd export [file]` - Export aliases to file (default: ~/aliases-export.conf)

## Alias Shortcuts

The module provides convenient shortcuts:
- `alias-cmd` - Full command name
- `aliases` - Short version
- `al` - Shortest version

## Categories

Organize your aliases into logical groups:

- **custom** - General purpose aliases
- **git** - Git-related aliases
- **network** - Network utilities
- **system** - System management
- **dev** - Development tools
- **file** - File operations
- **docker** - Docker commands
- **kubernetes** - Kubernetes commands

You can create your own categories!

## Configuration File

Aliases are stored in `$ZSH_MODULE_DIR/config/aliases.conf`

Format: `category:name:command`

Example:
```
custom:ll:ls -lah
git:gst:git status
git:gp:git push
network:ports:lsof -i -P -n | grep LISTEN
dev:serve:python3 -m http.server 8000
```

## Default Aliases

The module includes many helpful default aliases in `defaults.zsh`:

### Navigation
- `..`, `...`, `....` - Quick parent directory navigation
- `-` - Go to previous directory

### File Operations
- `ll`, `la`, `lt` - Enhanced ls commands
- `mkdir` - Always create parent directories

### Safety
- `rm`, `cp`, `mv` - Interactive mode by default

### Network
- `myip` - Show public IP
- `localip` - Show local IP
- `ports` - Show open ports
- `listening` - Show listening ports

### Development
- `serve` - Quick Python HTTP server
- `json` - Format JSON
- Docker shortcuts: `d`, `dc`, `dps`, etc.
- Kubernetes shortcuts: `k`, `kgp`, `kgs`, etc.
- NPM/Yarn shortcuts

And many more!

## Examples

### Adding Git Aliases

```bash
alias-cmd add gst 'git status' git
alias-cmd add gp 'git push' git
alias-cmd add gpl 'git pull' git
alias-cmd add gc 'git commit' git
alias-cmd add gaa 'git add .' git
```

### Adding Development Aliases

```bash
alias-cmd add serve 'python3 -m http.server 8000' dev
alias-cmd add serve-php 'php -S localhost:8000' dev
alias-cmd add nr 'npm run' dev
alias-cmd add ports 'lsof -i -P -n | grep LISTEN' network
```

### Organizing by Projects

```bash
# Project-specific aliases
alias-cmd add proj1 'cd ~/projects/project1' projects
alias-cmd add proj2 'cd ~/projects/project2' projects
alias-cmd add work 'cd ~/work' projects
```

### Viewing and Searching

```bash
# List all aliases
alias-cmd list

# List only git aliases
alias-cmd list git

# Search for docker-related aliases
alias-cmd search docker

# Show details of a specific alias
alias-cmd show gst
```

### Backup and Export

```bash
# Create backup before making changes
alias-cmd backup

# Export to share with team
alias-cmd export ~/team-aliases.conf

# Import from a file
alias-cmd import ~/downloaded-aliases.conf
```

## Tips

1. **Categorize consistently** - Use meaningful category names for easy filtering
2. **Use short names** - Aliases should be quick to type
3. **Backup regularly** - Use `alias-cmd backup` before major changes
4. **Share with team** - Export and share useful aliases
5. **Review periodically** - Use `alias-cmd list` to see what you have

## Integration with Git Module

If you're using the git module, you might want to disable some git aliases in defaults to avoid conflicts, or categorize them differently.

## Troubleshooting

### Aliases not loading
```bash
# Reload aliases
alias-cmd reload

# Or restart shell
source ~/.zshrc
```

### Can't find alias command
```bash
# Make sure alias module is enabled
zmod enable alias
zmod reload
```

### Lost aliases
```bash
# Check if config file exists
cat $ZSH_MODULE_DIR/config/aliases.conf

# Restore from backup
cp $ZSH_MODULE_DIR/config/aliases.conf.backup.* $ZSH_MODULE_DIR/config/aliases.conf
```
