#!/usr/bin/env zsh

# Server Module - Manage and connect to servers
# Configuration stored in config/server/ (git-ignored)

# Initialize server config directory
SERVER_CONFIG_DIR="${ZSH_MODULE_DIR}/config/server"

# Ensure server config directory exists
_server_init() {
  if [[ ! -d "$SERVER_CONFIG_DIR" ]]; then
    mkdir -p "$SERVER_CONFIG_DIR"
    zmod_debug "Created server config directory: $SERVER_CONFIG_DIR"
  fi
}

# Add a new server configuration
server_add() {
  _server_init

  local name ip port user description

  # Parse arguments
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --name|-n)
        name="$2"
        shift 2
        ;;
      --ip)
        ip="$2"
        shift 2
        ;;
      --port|-p)
        port="$2"
        shift 2
        ;;
      --user|-u)
        user="$2"
        shift 2
        ;;
      --desc|-d|--description)
        description="$2"
        shift 2
        ;;
      --help|-h)
        echo "Usage: server add [OPTIONS]"
        echo ""
        echo "Options:"
        echo "  --name, -n NAME          Server name/label (required)"
        echo "  --ip IP                  Server IP address (required)"
        echo "  --port, -p PORT          SSH port (default: 22)"
        echo "  --user, -u USER          SSH username (default: current user)"
        echo "  --desc, -d DESCRIPTION   Server description (optional)"
        echo ""
        echo "Example:"
        echo "  server add --name prod --ip 192.168.1.100 --port 22 --user admin --desc 'Production server'"
        return 0
        ;;
      *)
        echo "Unknown option: $1"
        echo "Use --help for usage information"
        return 1
        ;;
    esac
  done

  # Validate required fields
  if [[ -z "$name" ]]; then
    echo "Error: Server name is required (--name)"
    return 1
  fi

  if [[ -z "$ip" ]]; then
    echo "Error: Server IP is required (--ip)"
    return 1
  fi

  # Set defaults
  port="${port:-22}"
  user="${user:-$USER}"
  description="${description:-}"

  # Check if server already exists
  local config_file="${SERVER_CONFIG_DIR}/${name}.conf"
  if [[ -f "$config_file" ]]; then
    echo "Error: Server '$name' already exists"
    echo "Use 'server edit $name' to modify or 'server remove $name' to delete"
    return 1
  fi

  # Create config file
  cat > "$config_file" <<EOF
# Server configuration: $name
IP=$ip
PORT=$port
USER=$user
DESCRIPTION="$description"
CREATED="$(date +%Y-%m-%d\ %H:%M:%S)"
EOF

  echo "Server '$name' added successfully"
  echo "  IP: $ip"
  echo "  Port: $port"
  echo "  User: $user"
  [[ -n "$description" ]] && echo "  Description: $description"
  echo ""
  echo "Connect with: server connect $name"
}

# List all configured servers
server_list() {
  _server_init

  local servers=("${SERVER_CONFIG_DIR}"/*.conf(N))

  if [[ ${#servers[@]} -eq 0 ]]; then
    echo "No servers configured"
    echo "Add a server with: server add --name <name> --ip <ip>"
    return 0
  fi

  echo "Configured Servers:"
  echo ""
  printf "%-20s %-15s %-8s %-15s %-30s\n" "NAME" "IP" "PORT" "USER" "DESCRIPTION"
  printf "%-20s %-15s %-8s %-15s %-30s\n" "----" "--" "----" "----" "-----------"

  for config in "${servers[@]}"; do
    local name=$(basename "$config" .conf)
    source "$config"
    local desc="${DESCRIPTION:--}"
    printf "%-20s %-15s %-8s %-15s %-30s\n" "$name" "$IP" "$PORT" "$USER" "$desc"
  done
}

# Show detailed information about a server
server_show() {
  _server_init

  local name="$1"

  if [[ -z "$name" ]]; then
    echo "Error: Server name required"
    echo "Usage: server show <name>"
    return 1
  fi

  local config_file="${SERVER_CONFIG_DIR}/${name}.conf"

  if [[ ! -f "$config_file" ]]; then
    echo "Error: Server '$name' not found"
    echo "Use 'server list' to see all configured servers"
    return 1
  fi

  source "$config_file"

  echo "Server: $name"
  echo "  IP Address: $IP"
  echo "  Port: $PORT"
  echo "  User: $USER"
  [[ -n "$DESCRIPTION" ]] && echo "  Description: $DESCRIPTION"
  echo "  Created: ${CREATED:-Unknown}"
  echo ""
  if [[ "$PORT" == "22" ]]; then
    echo "SSH Command: ssh ${USER}@${IP}"
  else
    echo "SSH Command: ssh -p $PORT ${USER}@${IP}"
  fi
}

# Connect to a server
server_connect() {
  _server_init

  local name="$1"

  if [[ -z "$name" ]]; then
    echo "Error: Server name required"
    echo "Usage: server connect <name>"
    server_list
    return 1
  fi

  local config_file="${SERVER_CONFIG_DIR}/${name}.conf"

  if [[ ! -f "$config_file" ]]; then
    echo "Error: Server '$name' not found"
    echo "Use 'server list' to see all configured servers"
    return 1
  fi

  source "$config_file"

  echo "Connecting to $name ($IP)..."

  # Only specify port if it's not the default (22)
  if [[ "$PORT" == "22" ]]; then
    ssh "${USER}@${IP}"
  else
    ssh -p "$PORT" "${USER}@${IP}"
  fi
}

# Remove a server configuration
server_remove() {
  _server_init

  local name="$1"

  if [[ -z "$name" ]]; then
    echo "Error: Server name required"
    echo "Usage: server remove <name>"
    return 1
  fi

  local config_file="${SERVER_CONFIG_DIR}/${name}.conf"

  if [[ ! -f "$config_file" ]]; then
    echo "Error: Server '$name' not found"
    return 1
  fi

  # Show server details before removing
  source "$config_file"
  echo "Removing server: $name"
  echo "  IP: $IP"
  echo "  Port: $PORT"
  echo "  User: $USER"

  # Confirm removal
  read -q "REPLY?Are you sure? (y/n) "
  echo ""

  if [[ "$REPLY" == "y" ]]; then
    rm "$config_file"
    echo "Server '$name' removed"
  else
    echo "Cancelled"
  fi
}

# Edit a server configuration
server_edit() {
  _server_init

  local name="$1"

  if [[ -z "$name" ]]; then
    echo "Error: Server name required"
    echo "Usage: server edit <name>"
    return 1
  fi

  local config_file="${SERVER_CONFIG_DIR}/${name}.conf"

  if [[ ! -f "$config_file" ]]; then
    echo "Error: Server '$name' not found"
    return 1
  fi

  # Use default editor or vi
  ${EDITOR:-vi} "$config_file"
  echo "Server '$name' updated"
}

# Interactive server selection
server_select() {
  _server_init

  local servers=("${SERVER_CONFIG_DIR}"/*.conf(N))

  if [[ ${#servers[@]} -eq 0 ]]; then
    echo "No servers configured"
    echo ""
    echo "Add a server with: server add --name <name> --ip <ip>"
    return 1
  fi

  # Check if fzf is available
  if zmod_has_command fzf; then
    # Build server list for fzf
    local server_list=""
    for config in "${servers[@]}"; do
      local name=$(basename "$config" .conf)
      source "$config"
      local desc="${DESCRIPTION:--}"
      server_list+="${name}|${USER}@${IP}:${PORT}|${desc}\n"
    done

    # Use fzf for interactive selection
    local selected=$(echo -e "$server_list" | fzf \
      --prompt="Select server (ESC to cancel): " \
      --delimiter="|" \
      --with-nth=1,2,3 \
      --preview="
        name=\$(echo {} | cut -d'|' -f1)
        config_file=\"${SERVER_CONFIG_DIR}/\${name}.conf\"
        if [[ -f \"\$config_file\" ]]; then
          echo \"Server: \$name\"
          echo \"\"
          source \"\$config_file\"
          echo \"  IP Address: \$IP\"
          echo \"  Port: \$PORT\"
          echo \"  User: \$USER\"
          [[ -n \"\$DESCRIPTION\" ]] && echo \"  Description: \$DESCRIPTION\"
          echo \"  Created: \${CREATED:-Unknown}\"
          echo \"\"
          if [[ \"\$PORT\" == \"22\" ]]; then
            echo \"SSH Command: ssh \${USER}@\${IP}\"
          else
            echo \"SSH Command: ssh -p \$PORT \${USER}@\${IP}\"
          fi
        fi
      " \
      --preview-window="right:50%:wrap" \
      --bind="ctrl-c:abort,esc:abort" \
      --header="ENTER=Connect | ESC=Cancel" \
      --ansi)

    if [[ -n "$selected" ]]; then
      local server_name=$(echo "$selected" | cut -d'|' -f1)
      echo ""
      echo "Connecting to: $server_name"
      server_connect "$server_name"
    else
      echo "No server selected. Cancelled."
      return 0
    fi
  else
    # Fallback to simple menu if fzf is not available
    local -a server_names
    local index=1

    echo ""
    echo "Available Servers:"
    echo ""

    for config in "${servers[@]}"; do
      local name=$(basename "$config" .conf)
      source "$config"
      local desc="${DESCRIPTION:--}"

      printf "  %2d) %-20s (%s@%s:%s) - %s\n" "$index" "$name" "$USER" "$IP" "$PORT" "$desc"

      server_names+=("$name")
      index=$((index + 1))
    done

    echo ""
    echo "  0) Cancel"
    echo ""

    # Get user selection
    local selection
    read -r "selection?Select server (0-$((${#server_names[@]})): "

    # Validate selection
    if [[ "$selection" == "0" ]]; then
      echo "Cancelled"
      return 0
    fi

    if [[ ! "$selection" =~ ^[0-9]+$ ]] || [[ "$selection" -lt 1 ]] || [[ "$selection" -gt ${#server_names[@]} ]]; then
      echo "Error: Invalid selection"
      return 1
    fi

    # Connect to selected server
    local selected_server="${server_names[$selection]}"
    echo ""
    server_connect "$selected_server"
  fi
}

# Main server command dispatcher
server() {
  local subcommand="$1"
  [[ -n "$subcommand" ]] && shift

  case "$subcommand" in
    add)
      server_add "$@"
      ;;
    list|ls)
      server_list "$@"
      ;;
    show|info)
      server_show "$@"
      ;;
    connect|ssh)
      server_connect "$@"
      ;;
    remove|rm|delete)
      server_remove "$@"
      ;;
    edit)
      server_edit "$@"
      ;;
    "")
      # No arguments - show interactive selection
      server_select
      ;;
    help|--help|-h)
      cat <<EOF
Server Management Module

Usage: server [command] [options]

Commands:
  (no command)     Interactive server selection
  add              Add a new server configuration
  list, ls         List all configured servers
  show, info       Show detailed server information
  connect, ssh     Connect to a server via SSH
  remove, rm       Remove a server configuration
  edit             Edit a server configuration
  help             Show this help message

Examples:
  server                    # Interactive selection
  server add --name prod --ip 192.168.1.100 --port 22 --user admin
  server list
  server connect prod
  server show prod
  server remove prod

For command-specific help, use: server <command> --help
EOF
      ;;
    *)
      echo "Error: Unknown command '$subcommand'"
      echo "Use 'server help' for usage information"
      return 1
      ;;
  esac
}

# Completion function for server commands
_server_completions() {
  local -a commands servers
  commands=(
    'add:Add a new server'
    'list:List all servers'
    'show:Show server details'
    'connect:Connect to server'
    'remove:Remove a server'
    'edit:Edit server configuration'
    'help:Show help'
  )

  _arguments \
    '1: :->command' \
    '*: :->args'

  case $state in
    command)
      _describe 'command' commands
      ;;
    args)
      case $words[2] in
        connect|show|remove|edit|ssh|info|rm)
          # Get list of configured servers
          local server_files=("${SERVER_CONFIG_DIR}"/*.conf(N))
          servers=()
          for file in "${server_files[@]}"; do
            servers+=($(basename "$file" .conf))
          done
          _describe 'server' servers
          ;;
      esac
      ;;
  esac
}

# Register completion if completion system is loaded
if (( $+functions[compdef] )) && (( $+_comps )); then
  compdef _server_completions server 2>/dev/null || true
fi
