#!/usr/bin/env zsh
# Alias Module - Comprehensive alias management system

# Configuration
export ALIAS_CONFIG_FILE="$ZSH_MODULE_DIR/config/aliases.conf"

# Ensure config directory exists
mkdir -p "$(dirname "$ALIAS_CONFIG_FILE")"

# Main alias command dispatcher
alias-cmd() {
    local command="${1:-list}"
    shift

    case "$command" in
        "add"|"set")
            alias_add "$@"
            ;;
        "remove"|"rm"|"delete")
            alias_remove "$@"
            ;;
        "list"|"ls")
            alias_list "$@"
            ;;
        "show"|"get")
            alias_show "$@"
            ;;
        "search"|"find")
            alias_search "$@"
            ;;
        "edit")
            alias_edit
            ;;
        "reload")
            alias_reload
            ;;
        "import")
            alias_import "$@"
            ;;
        "export")
            alias_export "$@"
            ;;
        "backup")
            alias_backup
            ;;
        "categories"|"cat")
            alias_categories
            ;;
        "help"|"-h"|"--help")
            alias_help
            ;;
        *)
            echo "❌ Unknown command: $command"
            echo "Run 'alias-cmd help' for usage information"
            return 1
            ;;
    esac
}

# Shorter alias for convenience
alias aliases='alias-cmd'
alias al='alias-cmd'
