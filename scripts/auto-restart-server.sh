#!/bin/bash

################################################################################
# Script: auto-restart-server.sh
# Description: Tự động restart example-pki-server mỗi 5 giây
# Usage: sudo scripts/auto-restart-server.sh
# Stop: Ctrl+C
################################################################################

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

SERVICE_NAME="example-pki-server"
INTERVAL=5

log_info() {
    echo -e "${GREEN}[$(date '+%Y-%m-%d %H:%M:%S')]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[$(date '+%Y-%m-%d %H:%M:%S')]${NC} $1"
}

log_error() {
    echo -e "${RED}[$(date '+%Y-%m-%d %H:%M:%S')]${NC} $1"
}

# Trap Ctrl+C
cleanup() {
    echo ""
    log_warn "Stopping auto-restart loop..."
    exit 0
}

trap cleanup SIGINT SIGTERM

# Check if running as root
if [[ $EUID -ne 0 ]]; then
    log_error "This script must be run as root (use sudo)"
    exit 1
fi

# Check if service exists
if ! systemctl list-units --type=service --all | grep -q "$SERVICE_NAME"; then
    log_warn "Service $SERVICE_NAME not found in systemctl"
    log_warn "Will attempt restart anyway..."
fi

echo "=========================================="
echo "  Auto Restart Server"
echo "=========================================="
echo "Service: $SERVICE_NAME"
echo "Interval: ${INTERVAL}s"
echo "Press Ctrl+C to stop"
echo "=========================================="
echo ""

COUNT=0
while true; do
    ((COUNT++))
    
    if systemctl restart "$SERVICE_NAME" 2>/dev/null; then
        log_info "[$COUNT] Restarted $SERVICE_NAME"
    else
        log_error "[$COUNT] Failed to restart $SERVICE_NAME"
    fi

    sleep $INTERVAL
done
