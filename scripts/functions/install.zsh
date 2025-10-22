#!/usr/bin/env zsh
# ZSH Module Manager - Installation Functions
# Functions for installing/uninstalling framework from .zshrc

# Install to .zshrc
zmod_install_to_zshrc() {
    local zshrc="$HOME/.zshrc"
    local install_line="source \"$ZSH_MODULE_DIR/scripts/manager.zsh\" && zmod_init"

    if grep -q "zmod_init" "$zshrc" 2>/dev/null; then
        echo "✅ ZSH Module Framework already installed in .zshrc"
        return 0
    fi

    echo "📝 Installing ZSH Module Framework to .zshrc..."

    # Backup existing .zshrc
    if [[ -f "$zshrc" ]]; then
        local backup=$(zmod_backup_file "$zshrc")
        echo "  Backup created: $backup"
    fi

    # Add to .zshrc
    echo "" >> "$zshrc"
    echo "# ZSH Module Framework" >> "$zshrc"
    echo "$install_line" >> "$zshrc"

    echo "✅ ZSH Module Framework installed to .zshrc"
    echo "💡 Restart your shell or run 'source ~/.zshrc' to activate"
}

# Uninstall from .zshrc
zmod_uninstall_from_zshrc() {
    local zshrc="$HOME/.zshrc"

    if ! grep -q "zmod_init" "$zshrc" 2>/dev/null; then
        echo "⚠️  ZSH Module Framework not found in .zshrc"
        return 0
    fi

    echo "🗑️  Removing ZSH Module Framework from .zshrc..."

    # Backup existing .zshrc
    local backup=$(zmod_backup_file "$zshrc")
    echo "  Backup created: $backup"

    # Remove installation lines
    sed -i '/# ZSH Module Framework/d' "$zshrc"
    sed -i '/zmod_init/d' "$zshrc"

    echo "✅ ZSH Module Framework uninstalled from .zshrc"
    echo "💡 Restart your shell to deactivate"
}
