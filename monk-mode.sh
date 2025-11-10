#!/bin/bash

# Config
HOSTS_FILE="/etc/hosts"
BACKUP_FILE="/etc/hosts.monk_backup"
MARKER_START="# MONK MODE START"
MARKER_END="# MONK MODE END"


BLOCKED_SITES=(
    "facebook.com"
    "www.facebook.com"
    "twitter.com"
    "www.twitter.com"
    "x.com"
    "www.x.com"
    "instagram.com"
    "www.instagram.com"
    "reddit.com"
    "www.reddit.com"
    # "youtube.com"
    # "www.youtube.com"
    "netflix.com"
    "www.netflix.com"
    "www.primevideo.com"

)


RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m'

# Check if running as root
check_root() {
    if [ "$EUID" -ne 0 ]; then
        echo -e "${RED}✗ Error: This script must be run as root${NC}"
        echo -e "${YELLOW}Try: sudo $0 $1${NC}"
        exit 1
    fi
}

# Check if monk mode active
is_active() {
    grep -q "$MARKER_START" "$HOSTS_FILE"
    return $?
}

# Start
start_monk_mode() {
    if is_active; then
        echo -e "${YELLOW}🧘 Monk mode is already active${NC}"
        exit 0
    fi

    echo -e "${BLUE}🧘 Entering monk mode${NC}"

    # Backup current hosts file
    cp "$HOSTS_FILE" "$BACKUP_FILE"

    # blocking rules
    echo "" >> "$HOSTS_FILE"
    echo "$MARKER_START" >> "$HOSTS_FILE"
    echo "# Activated on: $(date)" >> "$HOSTS_FILE"

    for site in "${BLOCKED_SITES[@]}"; do
        echo "127.0.0.1 $site" >> "$HOSTS_FILE"
        echo "::1 $site" >> "$HOSTS_FILE"  # IPv6 blocking
    done

    echo "$MARKER_END" >> "$HOSTS_FILE"

    # Flush DNS cache
    if command -v systemd-resolve &> /dev/null; then
        systemd-resolve --flush-caches 2>/dev/null
    elif command -v resolvectl &> /dev/null; then
        resolvectl flush-caches 2>/dev/null
    fi

    echo -e "${GREEN}✓ Monk mode activated${NC}"
    echo -e "${PURPLE}  ${#BLOCKED_SITES[@]} distracting websites blocked${NC}"
    echo ""
    echo -e "${YELLOW}  Exit with: sudo $0 stop${NC}"
}

# Stop
stop_monk_mode() {
    if ! is_active; then
        echo -e "${YELLOW}🧘 Monk mode is not active${NC}"
        exit 0
    fi

    echo -e "${BLUE}🧘 Exiting monk mode.${NC}"

    # Remove blocking rules between markers
    sed -i "/$MARKER_START/,/$MARKER_END/d" "$HOSTS_FILE"

    # Flush DNS cache
    if command -v systemd-resolve &> /dev/null; then
        systemd-resolve --flush-caches 2>/dev/null
    elif command -v resolvectl &> /dev/null; then
        resolvectl flush-caches 2>/dev/null
    fi

    echo -e "${GREEN}✓ Monk mode deactivated${NC}"
    echo -e "${GREEN}  All websites restored${NC}"
}

# current status
show_status() {
    if is_active; then
        echo -e "${PURPLE}🧘 Monk Mode: ${GREEN}ACTIVE${NC}"
        echo ""
        echo -e "${YELLOW}Blocked distractions:${NC}"
        for site in "${BLOCKED_SITES[@]}"; do
            echo "  🚫 $site"
        done
        echo ""
        echo -e "Activated: $(grep '# Activated on:' "$HOSTS_FILE" | sed 's/# Activated on: //')"
        echo ""
        echo -e "${GREEN}Stay Hard MF !${NC}"
    else
        echo -e "${PURPLE}🧘 Monk Mode: ${YELLOW}INACTIVE${NC}"
        echo ""
        echo "All websites are accessible"
        echo -e "${BLUE}Run 'sudo $0 start' to enter monk mode${NC}"
    fi
}

# Show usage information
show_help() {
    echo -e "${PURPLE}🧘 Monk Mode${NC} - Block distracting websites for deep focus"
    echo ""
    echo "Usage: sudo $0 {start|stop|status}"
    echo ""
    echo "Commands:"
    echo "  start   - Enter monk mode (block distracting websites)"
    echo "  stop    - Exit monk mode (restore access to all websites)"
    echo "  status  - Show current monk mode status"
    echo ""
    echo "Examples:"
    echo "  sudo $0 start     # Begin deep work session"
    echo "  sudo $0 stop      # End deep work session"
    echo "  sudo $0 status    # Check if monk mode is active"
    echo ""
    echo "Stay Hard ! "
    echo "By - Dev Sanghvi"
}

# Main script logic
main() {
    # Show help if no arguments provided
    if [ $# -eq 0 ]; then
        show_help
        exit 1
    fi

    # Status doesn't need root
    if [ "$1" != "status" ]; then
        check_root "$1"
    fi

    case "$1" in
        start)
            start_monk_mode
            ;;
        stop)
            stop_monk_mode
            ;;
        status)
            show_status
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            echo -e "${RED}✗ Unknown command: $1${NC}"
            echo ""
            show_help
            exit 1
            ;;
    esac
}

main "$@"