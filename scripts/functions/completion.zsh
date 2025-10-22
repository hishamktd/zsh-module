#!/usr/bin/env zsh
# ZSH Module Manager - Completion Functions
# Auto-completion for zmod command

# Auto-completion for zmod command
_zmod_completion() {
    local commands=(
        'init:Initialize the framework'
        'enable:Enable a module'
        'disable:Disable a module'
        'list:List all available modules'
        'ls:List all available modules'
        'reload:Reload all enabled modules'
        'build:Rebuild module caches'
        'config:Manage configuration'
        'status:Show framework status'
        'update:Update framework'
        'create:Create a new module'
        'remove:Remove a module'
        'info:Show module information'
        'install:Install to .zshrc'
        'uninstall:Remove from .zshrc'
        'help:Show help message'
        'version:Show version'
        'feedback:Add feedback to Feedback.md'
    )

    if [[ $CURRENT -eq 2 ]]; then
        _describe 'zmod commands' commands
    elif [[ $words[2] == "enable" ]] || [[ $words[2] == "disable" ]] || [[ $words[2] == "info" ]]; then
        # Complete with available modules
        local modules=()
        for module_dir in "$ZSH_MODULE_DIR/modules"/*; do
            if [[ -d "$module_dir" ]]; then
                modules+=($(basename "$module_dir"))
            fi
        done
        _describe 'modules' modules
    fi
}

# Register completion if running interactively
if [[ $- == *i* ]]; then
    compdef _zmod_completion zmod
fi
