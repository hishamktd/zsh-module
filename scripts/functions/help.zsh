#!/usr/bin/env zsh
# ZSH Module Manager - Help and Documentation Functions
# Functions for displaying help, version, and changelog

# Show help
zmod_help() {
    cat << 'EOF'
ZSH Module Framework - Modular shell configuration

USAGE:
    zmod <command> [args...]

COMMANDS:
    init                Initialize the framework
    enable <module>     Enable a module
    disable <module>    Disable a module
    list, ls           List all available modules
    reload             Reload all enabled modules
    build              Rebuild module caches

    config show        Show current configuration
    config get <key>   Get configuration value
    config set <key> <value>  Set configuration value

    status             Show framework status
    update             Update framework and rebuild caches
    create <name>      Create a new module
    remove <name>      Remove a module
    info <module>      Show module information

    install            Install framework to .zshrc
    uninstall          Remove framework from .zshrc

    help, -h           Show this help message
    version, -v        Show version information
    changelog, whatsnew [version]  Show changelog (all or specific version)
    upgrade            Upgrade framework and rebuild caches
    feedback "text"    Add feedback to Feedback.md file

CONFIGURATION KEYS:
    lazy_load          Enable/disable lazy loading (true/false)
    debug              Enable/disable debug output (true/false)
    auto_update        Enable/disable auto updates (true/false)

EXAMPLES:
    zmod list                    # List all modules
    zmod enable git              # Enable git module
    zmod config set lazy_load true  # Enable lazy loading
    zmod create mymodule         # Create new module
    zmod install                 # Install to .zshrc
    zmod feedback "need better docs"  # Add feedback

For more information, visit: https://github.com/your-repo/zsh-module
EOF
}

# Show version
zmod_version() {
    local version_file="$ZSH_MODULE_DIR/VERSION"
    local version="unknown"

    if [[ -f "$version_file" ]]; then
        version=$(cat "$version_file")
    fi

    echo "ZSH Module Framework v$version"
    echo "A modular shell configuration system"
    echo "Built for performance and extensibility"

    if [[ -f "$ZSH_MODULE_DIR/CHANGELOG.md" ]]; then
        echo ""
        echo "Recent changes:"
        grep -A 5 "^## \[$version\]" "$ZSH_MODULE_DIR/CHANGELOG.md" | tail -n +2
    fi
}

# Show changelog/what's new
zmod_show_changelog() {
    local version_filter="$1"
    local changelog="$ZSH_MODULE_DIR/CHANGELOG.md"

    if [[ ! -f "$changelog" ]]; then
        echo "❌ Changelog not found"
        return 1
    fi

    echo "📋 ZSH Module Framework - Changelog"
    echo ""

    if [[ -n "$version_filter" ]]; then
        # Show specific version
        local found=false
        while IFS= read -r line; do
            if [[ "$line" =~ ^##[[:space:]]\[$version_filter\] ]]; then
                found=true
                echo "$line"
                continue
            elif [[ "$found" == true ]] && [[ "$line" =~ ^##[[:space:]] ]]; then
                # Next version found, stop
                break
            elif [[ "$found" == true ]]; then
                echo "$line"
            fi
        done < "$changelog"

        if [[ "$found" == false ]]; then
            echo "❌ Version $version_filter not found in changelog"
            return 1
        fi
    else
        # Show recent changes (last 3 versions)
        local version_count=0
        local in_version=false

        while IFS= read -r line; do
            if [[ "$line" =~ ^##.*\[.*\] ]]; then
                if [[ $version_count -ge 3 ]]; then
                    break
                fi
                version_count=$((version_count + 1))
                in_version=true
                echo "$line"
            elif [[ "$in_version" == true ]]; then
                echo "$line"
            fi
        done < "$changelog"
    fi
}
