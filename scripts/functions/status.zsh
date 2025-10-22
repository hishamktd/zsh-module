#!/usr/bin/env zsh
# ZSH Module Manager - Status Functions
# Functions for displaying framework and module status

# Show module status
zmod_status() {
    echo "📊 ZSH Module Framework Status:"
    echo "  Framework Dir: $ZSH_MODULE_DIR"
    echo "  Lazy Loading: $(zmod_config_get lazy_load)"
    echo "  Debug Mode: $(zmod_config_get debug)"

    echo ""
    echo "📦 Modules:"
    local total_modules=0
    local enabled_modules=0

    for module_dir in "$ZSH_MODULE_DIR/modules"/*; do
        if [[ -d "$module_dir" ]]; then
            total_modules=$((total_modules + 1))
            local module_name=$(basename "$module_dir")
            if zmod_is_enabled "$module_name"; then
                enabled_modules=$((enabled_modules + 1))
                echo "  ✅ $module_name"
            else
                echo "  ❌ $module_name"
            fi
        fi
    done

    echo ""
    echo "📈 Summary:"
    echo "  Total modules: $total_modules"
    echo "  Enabled modules: $enabled_modules"

    # Cache status
    if [[ "$ZSH_MODULE_LAZY_LOAD" == "true" ]]; then
        local lazy_cache="$ZSH_MODULE_DIR/dist/lazy-registry.zsh"
        if [[ -f "$lazy_cache" ]]; then
            echo "  Lazy cache: ✅ Built ($(date -r "$lazy_cache" '+%Y-%m-%d %H:%M'))"
        else
            echo "  Lazy cache: ❌ Not built"
        fi
    else
        local module_cache="$ZSH_MODULE_DIR/dist/modules.zsh"
        if [[ -f "$module_cache" ]]; then
            echo "  Module cache: ✅ Built ($(date -r "$module_cache" '+%Y-%m-%d %H:%M'))"
        else
            echo "  Module cache: ❌ Not built"
        fi
    fi
}
