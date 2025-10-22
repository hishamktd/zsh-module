#!/usr/bin/env zsh
# ZSH Module Manager - Module Operations
# Functions for creating, removing, and updating modules

# Update framework
zmod_update() {
    echo "🔄 Updating ZSH Module Framework..."

    # Rebuild caches
    zmod_build_cache
    if [[ "$ZSH_MODULE_LAZY_LOAD" == "true" ]]; then
        zmod_build_lazy_registry
    fi

    # Build and reload will be handled by the rebuild cache calls above

    echo "✅ Framework updated"
    echo "🔄 Reloading shell configuration..."

    # Clear any conflicting aliases before reloading
    unalias ls ll la l st g f grep cd 2>/dev/null || true
    # Prevent alias to function conversion that causes parse errors
    unsetopt ALIASES_TO_FUNCTIONS 2>/dev/null || true

    # Reload modules directly instead of exec to avoid parse errors
    source "$ZSH_MODULE_CACHE"
    echo "✅ Modules reloaded"
}

# Create new module
zmod_create_module() {
    local module_name="$1"

    if [[ -z "$module_name" ]]; then
        echo "❌ Module name required"
        echo "Usage: zmod create module_name"
        return 1
    fi

    local module_dir="$ZSH_MODULE_DIR/modules/$module_name"

    if [[ -d "$module_dir" ]]; then
        echo "❌ Module '$module_name' already exists"
        return 1
    fi

    echo "📝 Creating module '$module_name'..."

    mkdir -p "$module_dir"

    # Create main module file
    cat > "$module_dir/$module_name.zsh" << EOF
#!/usr/bin/env zsh
# $module_name Module - Description

# Example function
${module_name}_hello() {
    echo "Hello from $module_name module!"
}

# Example alias
alias ${module_name}='${module_name}_hello'
EOF

    # Create lazy config
    cat > "$module_dir/lazy.conf" << EOF
# $module_name module lazy loading configuration
# Format: command_name[:function_name]

${module_name}_hello
${module_name}:${module_name}_hello
EOF

    echo "✅ Module '$module_name' created at $module_dir"
    echo "💡 Edit $module_dir/$module_name.zsh to add your functions"
    echo "💡 Run 'zmod enable $module_name' to enable the module"
}

# Remove module
zmod_remove_module() {
    local module_name="$1"

    if [[ -z "$module_name" ]]; then
        echo "❌ Module name required"
        echo "Usage: zmod remove module_name"
        return 1
    fi

    local module_dir="$ZSH_MODULE_DIR/modules/$module_name"

    if [[ ! -d "$module_dir" ]]; then
        echo "❌ Module '$module_name' does not exist"
        return 1
    fi

    echo "🗑️  Module contents:"
    ls -la "$module_dir"

    if zmod_confirm "Delete module '$module_name' permanently?"; then
        # Disable first
        zmod_disable "$module_name" 2>/dev/null

        # Remove directory
        rm -rf "$module_dir"
        echo "✅ Module '$module_name' removed"
    fi
}

# Show module info
zmod_info() {
    local module_name="$1"

    if [[ -z "$module_name" ]]; then
        echo "❌ Module name required"
        echo "Usage: zmod info module_name"
        return 1
    fi

    local module_dir="$ZSH_MODULE_DIR/modules/$module_name"

    if [[ ! -d "$module_dir" ]]; then
        echo "❌ Module '$module_name' does not exist"
        return 1
    fi

    echo "📋 Module Information: $module_name"
    echo "  Location: $module_dir"

    if zmod_is_enabled "$module_name"; then
        echo "  Status: ✅ Enabled"
    else
        echo "  Status: ❌ Disabled"
    fi

    echo "  Files:"
    for file in "$module_dir"/*; do
        if [[ -f "$file" ]]; then
            local size=$(du -h "$file" | cut -f1)
            echo "    $(basename "$file") ($size)"
        fi
    done

    # Show lazy commands if available
    if [[ -f "$module_dir/lazy.conf" ]]; then
        echo "  Lazy commands:"
        while IFS= read -r line || [[ -n "$line" ]]; do
            [[ "$line" =~ ^[[:space:]]*# ]] && continue
            [[ -z "${line// }" ]] && continue
            echo "    $line"
        done < "$module_dir/lazy.conf"
    fi
}

# Framework upgrade
zmod_upgrade() {
    echo "🚀 Upgrading ZSH Module Framework..."

    local current_dir=$(pwd)
    local version_file="$ZSH_MODULE_DIR/VERSION"
    local current_version="unknown"

    if [[ -f "$version_file" ]]; then
        current_version=$(cat "$version_file")
    fi

    echo "  Current version: $current_version"

    # In a real implementation, this would check for updates
    # For now, just rebuild everything
    echo "  Rebuilding framework..."

    cd "$ZSH_MODULE_DIR"

    # Rebuild caches
    source scripts/build.zsh
    build_eager_cache >/dev/null
    if [[ "$ZSH_MODULE_LAZY_LOAD" == "true" ]]; then
        build_lazy_cache >/dev/null
    fi

    # Update permissions
    chmod +x scripts/*.zsh 2>/dev/null

    cd "$current_dir"

    echo "✅ Framework upgraded successfully!"
    echo "💡 Restart your shell or run 'zmod reload' to apply changes"

    # Show what's new
    echo ""
    zmod_show_changelog
}
