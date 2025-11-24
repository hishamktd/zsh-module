#!/usr/bin/env zsh
# Git Leaderboard - Show contribution statistics and rankings

gleaderboard() {
    if ! zmod_is_git_repo; then
        echo "Not a git repository"
        return 1
    fi

    local mode="${1:-commits}"
    local limit="${2:-10}"

    case "$mode" in
        commits|c)
            _gleaderboard_commits "$limit"
            ;;
        lines|l)
            _gleaderboard_lines "$limit"
            ;;
        files|f)
            _gleaderboard_files "$limit"
            ;;
        activity|a)
            _gleaderboard_activity "$limit"
            ;;
        all)
            _gleaderboard_commits "$limit"
            echo ""
            _gleaderboard_lines "$limit"
            echo ""
            _gleaderboard_files "$limit"
            ;;
        help|--help|-h)
            _gleaderboard_help
            ;;
        *)
            echo "Unknown mode: $mode"
            _gleaderboard_help
            return 1
            ;;
    esac
}

_gleaderboard_help() {
    cat <<EOF
Usage: gleaderboard [mode] [limit]

Modes:
  commits, c   - Rank by number of commits (default)
  lines, l     - Rank by lines added/removed
  files, f     - Rank by files touched
  activity, a  - Show recent activity (last 30 days)
  all          - Show all rankings

Options:
  limit        - Number of contributors to show (default: 10)

Examples:
  gleaderboard              # Top 10 by commits
  gleaderboard lines 5      # Top 5 by lines changed
  gleaderboard activity     # Recent activity
  gleaderboard all 3        # All rankings, top 3 each
EOF
}

_gleaderboard_commits() {
    local limit="${1:-10}"
    echo "=== Commits Leaderboard ==="
    echo ""

    local rank=1
    git shortlog -sn --all | head -n "$limit" | while read -r count author; do
        local medal=""
        case $rank in
            1) medal="[1st]" ;;
            2) medal="[2nd]" ;;
            3) medal="[3rd]" ;;
            *) medal="[$rank]" ;;
        esac
        printf "%-6s %-30s %6d commits\n" "$medal" "$author" "$count"
        ((rank++))
    done

    echo ""
    echo "Total commits: $(git rev-list --all --count)"
}

_gleaderboard_lines() {
    local limit="${1:-10}"
    echo "=== Lines Changed Leaderboard ==="
    echo ""

    # Get line stats per author
    local rank=1
    git log --all --format='%aN' --numstat | \
        awk '
        /^[0-9]/ { added[$NF] += $1; removed[$NF] += $2 }
        /^[^0-9]/ && NF > 0 { author = $0 }
        /^[0-9]/ { author_added[author] += $1; author_removed[author] += $2 }
        END {
            for (a in author_added) {
                total = author_added[a] + author_removed[a]
                print total, author_added[a], author_removed[a], a
            }
        }
        ' | sort -rn | head -n "$limit" | while read -r total added removed author; do
        local medal=""
        case $rank in
            1) medal="[1st]" ;;
            2) medal="[2nd]" ;;
            3) medal="[3rd]" ;;
            *) medal="[$rank]" ;;
        esac
        printf "%-6s %-30s +%-8d -%-8d (total: %d)\n" "$medal" "$author" "$added" "$removed" "$total"
        ((rank++))
    done
}

_gleaderboard_files() {
    local limit="${1:-10}"
    echo "=== Files Touched Leaderboard ==="
    echo ""

    local rank=1
    git log --all --format='%aN' --name-only | \
        awk '
        /^$/ { next }
        !/\// && !/\./ { author = $0; next }
        { files[author]++ }
        END {
            for (a in files) print files[a], a
        }
        ' | sort -rn | head -n "$limit" | while read -r count author; do
        local medal=""
        case $rank in
            1) medal="[1st]" ;;
            2) medal="[2nd]" ;;
            3) medal="[3rd]" ;;
            *) medal="[$rank]" ;;
        esac
        printf "%-6s %-30s %6d files\n" "$medal" "$author" "$count"
        ((rank++))
    done
}

_gleaderboard_activity() {
    local limit="${1:-10}"
    local days=30
    echo "=== Activity (Last $days Days) ==="
    echo ""

    local since_date=$(date -d "$days days ago" +%Y-%m-%d 2>/dev/null || date -v-${days}d +%Y-%m-%d 2>/dev/null)

    if [[ -z "$since_date" ]]; then
        # Fallback for systems without GNU date or BSD date
        since_date=$(git log -1 --format=%ci --before="$days days ago" 2>/dev/null | cut -d' ' -f1)
    fi

    local rank=1
    git shortlog -sn --all --since="$days days ago" | head -n "$limit" | while read -r count author; do
        local medal=""
        case $rank in
            1) medal="[1st]" ;;
            2) medal="[2nd]" ;;
            3) medal="[3rd]" ;;
            *) medal="[$rank]" ;;
        esac
        printf "%-6s %-30s %6d commits\n" "$medal" "$author" "$count"
        ((rank++))
    done

    local total=$(git rev-list --all --since="$days days ago" --count 2>/dev/null || echo "0")
    echo ""
    echo "Total commits in last $days days: $total"
}

# Aliases
alias glb='gleaderboard'
alias glbc='gleaderboard commits'
alias glbl='gleaderboard lines'
alias glbf='gleaderboard files'
alias glba='gleaderboard activity'
