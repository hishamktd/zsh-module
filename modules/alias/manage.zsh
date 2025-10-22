#!/usr/bin/env zsh
# Alias Module - Management Functions

# Add or update an alias
alias_add() {
    local name="$1"
    local command="$2"
    local category="${3:-custom}"

    if [[ -z "$name" ]] || [[ -z "$command" ]]; then
        echo "❌ Usage: alias-cmd add <name> <command> [category]"
        echo ""
        echo "Examples:"
        echo "  alias-cmd add ll 'ls -lah'"
        echo "  alias-cmd add gst 'git status' git"
        echo "  alias-cmd add ports 'lsof -i -P -n | grep LISTEN' network"
        return 1
    fi

    # Check if alias already exists
    if alias "$name" >/dev/null 2>&1; then
        echo "⚠️  Alias '$name' already exists"
        echo "Current definition: $(alias "$name")"
        echo -n "Overwrite? [y/N]: "
        read -r response
        if [[ ! "$response" =~ ^[Yy]$ ]]; then
            echo "Cancelled"
            return 0
        fi
    fi

    # Create config file if it doesn't exist
    if [[ ! -f "$ALIAS_CONFIG_FILE" ]]; then
        cat > "$ALIAS_CONFIG_FILE" << 'EOF'
# Custom Aliases Configuration
# Format: category:name:command
# Lines starting with # are comments

EOF
    fi

    # Remove existing entry if present
    if grep -q "^[^#]*:$name:" "$ALIAS_CONFIG_FILE" 2>/dev/null; then
        local temp_file=$(mktemp)
        grep -v "^[^#]*:$name:" "$ALIAS_CONFIG_FILE" > "$temp_file"
        mv "$temp_file" "$ALIAS_CONFIG_FILE"
    fi

    # Add new alias to config
    echo "$category:$name:$command" >> "$ALIAS_CONFIG_FILE"

    # Set the alias immediately
    alias "$name"="$command"

    echo "✅ Alias '$name' added successfully"
    echo "   Category: $category"
    echo "   Command: $command"
    echo ""
    echo "💡 Run 'alias-cmd reload' or restart shell to persist"
}

# Remove an alias
alias_remove() {
    local name="$1"

    if [[ -z "$name" ]]; then
        echo "❌ Usage: alias-cmd remove <name>"
        return 1
    fi

    # Check if alias exists
    if ! alias "$name" >/dev/null 2>&1; then
        echo "❌ Alias '$name' not found"
        return 1
    fi

    # Remove from config file
    if [[ -f "$ALIAS_CONFIG_FILE" ]]; then
        local temp_file=$(mktemp)
        grep -v "^[^#]*:$name:" "$ALIAS_CONFIG_FILE" > "$temp_file"
        mv "$temp_file" "$ALIAS_CONFIG_FILE"
    fi

    # Unset the alias
    unalias "$name" 2>/dev/null

    echo "✅ Alias '$name' removed"
}

# List all aliases
alias_list() {
    local filter="$1"

    echo "📋 Available Aliases:"
    echo ""

    if [[ -f "$ALIAS_CONFIG_FILE" ]]; then
        echo "🔧 Custom Aliases:"
        local current_category=""
        while IFS=: read -r category name command; do
            # Skip comments and empty lines
            [[ "$category" =~ ^[[:space:]]*# ]] && continue
            [[ -z "$category" ]] && continue

            # Apply filter if provided
            if [[ -n "$filter" ]] && [[ "$category" != "$filter" ]]; then
                continue
            fi

            # Print category header if changed
            if [[ "$category" != "$current_category" ]]; then
                echo ""
                echo "  [$category]"
                current_category="$category"
            fi

            echo "    $name = $command"
        done < "$ALIAS_CONFIG_FILE"
        echo ""
    fi

    echo "💡 Usage:"
    echo "  alias-cmd list [category]  - List all or filtered aliases"
    echo "  alias-cmd show <name>      - Show specific alias"
    echo "  alias-cmd search <term>    - Search aliases by name or command"
}

# Show a specific alias
alias_show() {
    local name="$1"

    if [[ -z "$name" ]]; then
        echo "❌ Usage: alias-cmd show <name>"
        return 1
    fi

    if ! alias "$name" >/dev/null 2>&1; then
        echo "❌ Alias '$name' not found"
        return 1
    fi

    echo "📌 Alias: $name"
    echo "   $(alias "$name")"

    # Check if it's a custom alias
    if [[ -f "$ALIAS_CONFIG_FILE" ]]; then
        local info=$(grep "^[^#]*:$name:" "$ALIAS_CONFIG_FILE")
        if [[ -n "$info" ]]; then
            local category=$(echo "$info" | cut -d: -f1)
            echo "   Category: $category"
            echo "   Source: Custom (editable)"
        else
            echo "   Source: System (read-only)"
        fi
    fi
}

# Search aliases
alias_search() {
    local term="$1"

    if [[ -z "$term" ]]; then
        echo "❌ Usage: alias-cmd search <term>"
        return 1
    fi

    echo "🔍 Searching for: $term"
    echo ""

    local found=0

    # Search in custom aliases
    if [[ -f "$ALIAS_CONFIG_FILE" ]]; then
        while IFS=: read -r category name command; do
            # Skip comments and empty lines
            [[ "$category" =~ ^[[:space:]]*# ]] && continue
            [[ -z "$category" ]] && continue

            # Search in name or command
            if [[ "$name" =~ "$term" ]] || [[ "$command" =~ "$term" ]]; then
                echo "  [$category] $name = $command"
                ((found++))
            fi
        done < "$ALIAS_CONFIG_FILE"
    fi

    # Search in all current aliases
    echo ""
    echo "System aliases matching '$term':"
    alias | grep -i "$term" | head -10

    if [[ $found -eq 0 ]]; then
        echo "No custom aliases found matching '$term'"
    else
        echo ""
        echo "Found $found custom alias(es)"
    fi
}

# Edit aliases configuration
alias_edit() {
    if [[ ! -f "$ALIAS_CONFIG_FILE" ]]; then
        touch "$ALIAS_CONFIG_FILE"
        cat > "$ALIAS_CONFIG_FILE" << 'EOF'
# Custom Aliases Configuration
# Format: category:name:command
# Lines starting with # are comments

# Examples:
# custom:ll:ls -lah
# git:gst:git status
# network:ports:lsof -i -P -n | grep LISTEN

EOF
    fi

    local editor="${EDITOR:-vim}"
    $editor "$ALIAS_CONFIG_FILE"

    echo "💡 Run 'alias-cmd reload' to apply changes"
}

# Reload aliases from config
alias_reload() {
    if [[ ! -f "$ALIAS_CONFIG_FILE" ]]; then
        echo "⚠️  No custom aliases configured"
        return 0
    fi

    echo "🔄 Reloading aliases..."

    local count=0
    while IFS=: read -r category name command; do
        # Skip comments and empty lines
        [[ "$category" =~ ^[[:space:]]*# ]] && continue
        [[ -z "$category" ]] && continue

        alias "$name"="$command"
        ((count++))
    done < "$ALIAS_CONFIG_FILE"

    echo "✅ Loaded $count custom alias(es)"
}

# Import aliases from a file
alias_import() {
    local file="$1"

    if [[ -z "$file" ]] || [[ ! -f "$file" ]]; then
        echo "❌ Usage: alias-cmd import <file>"
        echo "File must exist and contain aliases in format: category:name:command"
        return 1
    fi

    echo "📥 Importing aliases from: $file"

    local count=0
    while IFS=: read -r category name command; do
        # Skip comments and empty lines
        [[ "$category" =~ ^[[:space:]]*# ]] && continue
        [[ -z "$category" ]] && continue

        # Add to config if not exists
        if ! grep -q "^[^#]*:$name:" "$ALIAS_CONFIG_FILE" 2>/dev/null; then
            echo "$category:$name:$command" >> "$ALIAS_CONFIG_FILE"
            alias "$name"="$command"
            ((count++))
        else
            echo "  ⚠️  Skipping '$name' (already exists)"
        fi
    done < "$file"

    echo "✅ Imported $count alias(es)"
}

# Export aliases to a file
alias_export() {
    local file="${1:-$HOME/aliases-export.conf}"

    if [[ ! -f "$ALIAS_CONFIG_FILE" ]]; then
        echo "⚠️  No custom aliases to export"
        return 0
    fi

    cp "$ALIAS_CONFIG_FILE" "$file"
    echo "✅ Aliases exported to: $file"
}

# Backup aliases
alias_backup() {
    if [[ ! -f "$ALIAS_CONFIG_FILE" ]]; then
        echo "⚠️  No custom aliases to backup"
        return 0
    fi

    local timestamp=$(date +%Y%m%d_%H%M%S)
    local backup_file="$ALIAS_CONFIG_FILE.backup.$timestamp"

    cp "$ALIAS_CONFIG_FILE" "$backup_file"
    echo "✅ Backup created: $backup_file"
}

# List categories
alias_categories() {
    if [[ ! -f "$ALIAS_CONFIG_FILE" ]]; then
        echo "⚠️  No custom aliases configured"
        return 0
    fi

    echo "📂 Alias Categories:"
    echo ""

    local -A categories
    while IFS=: read -r category name command; do
        # Skip comments and empty lines
        [[ "$category" =~ ^[[:space:]]*# ]] && continue
        [[ -z "$category" ]] && continue

        ((categories[$category]++))
    done < "$ALIAS_CONFIG_FILE"

    for category in ${(k)categories}; do
        echo "  $category (${categories[$category]} aliases)"
    done
}

# Show help
alias_help() {
    cat << 'EOF'
Alias Module - Comprehensive Alias Management

USAGE:
    alias-cmd <command> [args...]
    aliases <command> [args...]     # Short alias
    al <command> [args...]          # Shorter alias

COMMANDS:
    add <name> <command> [category]  Add or update an alias
    remove <name>                    Remove an alias
    list [category]                  List all or filtered aliases
    show <name>                      Show specific alias details
    search <term>                    Search aliases by name or command
    edit                            Edit aliases configuration file
    reload                          Reload aliases from config
    import <file>                    Import aliases from file
    export [file]                    Export aliases to file
    backup                          Create backup of aliases
    categories                      List all categories
    help                            Show this help message

EXAMPLES:
    # Add simple alias
    alias-cmd add ll 'ls -lah'

    # Add categorized alias
    alias-cmd add gst 'git status' git
    alias-cmd add ports 'lsof -i -P -n | grep LISTEN' network

    # List all aliases
    alias-cmd list

    # List git category only
    alias-cmd list git

    # Search for aliases
    alias-cmd search git

    # Remove an alias
    alias-cmd remove ll

    # Edit configuration
    alias-cmd edit

    # Backup before changes
    alias-cmd backup

    # Export to share with others
    alias-cmd export ~/my-aliases.conf

CONFIGURATION:
    Aliases are stored in: $ZSH_MODULE_DIR/config/aliases.conf
    Format: category:name:command

CATEGORIES:
    You can organize aliases into categories like:
    - custom    : General purpose aliases
    - git       : Git-related aliases
    - network   : Network utilities
    - system    : System management
    - dev       : Development tools
    - file      : File operations
    (or create your own categories!)

EOF
}

# Load custom aliases on module initialization
if [[ -f "$ALIAS_CONFIG_FILE" ]]; then
    while IFS=: read -r category name command; do
        # Skip comments and empty lines
        [[ "$category" =~ ^[[:space:]]*# ]] && continue
        [[ -z "$category" ]] && continue

        alias "$name"="$command"
    done < "$ALIAS_CONFIG_FILE"
fi
