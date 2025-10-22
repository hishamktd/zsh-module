#!/usr/bin/env zsh
# ZSH Module Manager - CLI for managing modules

# Source core framework
if [[ -z "$ZSH_MODULE_DIR" ]]; then
    export ZSH_MODULE_DIR="$(dirname "$(dirname "$(readlink -f "${BASH_SOURCE[0]:-${(%):-%x}}")")")"
fi

source "$ZSH_MODULE_DIR/core/loader.zsh"
source "$ZSH_MODULE_DIR/core/config.zsh"
source "$ZSH_MODULE_DIR/core/utils.zsh"

# Source function modules
source "$ZSH_MODULE_DIR/scripts/functions/module-ops.zsh"
source "$ZSH_MODULE_DIR/scripts/functions/status.zsh"
source "$ZSH_MODULE_DIR/scripts/functions/install.zsh"
source "$ZSH_MODULE_DIR/scripts/functions/feedback.zsh"
source "$ZSH_MODULE_DIR/scripts/functions/help.zsh"
source "$ZSH_MODULE_DIR/scripts/functions/completion.zsh"

# Main zmod command
zmod() {
    local command="$1"
    shift
    
    case "$command" in
        "init")
            zmod_init
            ;;
        "enable")
            zmod_enable "$1"
            ;;
        "disable") 
            zmod_disable "$1"
            ;;
        "list"|"ls")
            zmod_list
            ;;
        "reload")
            zmod_reload
            ;;
        "build")
            zmod_build_cache
            if [[ "$ZSH_MODULE_LAZY_LOAD" == "true" ]]; then
                zmod_build_lazy_registry
            fi
            ;;
        "config")
            local config_cmd="$1"
            shift
            case "$config_cmd" in
                "set")
                    zmod_config_set "$1" "$2"
                    ;;
                "get")
                    zmod_config_get "$1"
                    ;;
                "show"|"")
                    zmod_config_show
                    ;;
                *)
                    echo "❌ Unknown config command: $config_cmd"
                    echo "Available: set, get, show"
                    return 1
                    ;;
            esac
            ;;
        "status")
            zmod_status
            ;;
        "update")
            zmod_update
            ;;
        "create")
            zmod_create_module "$1"
            ;;
        "remove")
            zmod_remove_module "$1"
            ;;
        "install")
            zmod_install_to_zshrc
            ;;
        "uninstall")
            zmod_uninstall_from_zshrc
            ;;
        "info")
            zmod_info "$1"
            ;;
        "help"|"--help"|"-h"|"")
            zmod_help
            ;;
        "version"|"--version"|"-v")
            zmod_version
            ;;
        "changelog"|"changes"|"whatsnew")
            zmod_show_changelog "$1"
            ;;
        "upgrade"|"update-framework")
            zmod_upgrade
            ;;
        "feedback")
            zmod_feedback "$@"
            ;;
        *)
            echo "❌ Unknown command: $command"
            echo "Run 'zmod help' for usage information"
            return 1
            ;;
    esac
}