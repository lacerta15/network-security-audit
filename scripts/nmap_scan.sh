#!/usr/bin/env bash
# Automated nmap scan with reporting
TARGET="${1:?Usage: $0 <target> [port_range]}"
PORTS="${2:-22,80,443,8080,8443,3306,5432,6379,9200,7180,10000}"
REPORT_DIR="${REPORT_DIR:-/tmp/nmap-reports}"
mkdir -p "$REPORT_DIR"
REPORT="${REPORT_DIR}/scan_$(echo $TARGET | tr '/' '-')_$(date +%Y%m%d)"

command -v nmap &>/dev/null || { echo "Install: yum install nmap"; exit 1; }

echo "Scanning $TARGET ports: $PORTS"
nmap -sV -sC -p "$PORTS" --open -oA "$REPORT" "$TARGET" 2>/dev/null

echo ""
echo "--- Open Ports Summary ---"
grep "^[0-9]" "${REPORT}.gnmap" | awk '{print "  "$2,$3}' | grep "open" | head -30
echo ""
echo "Reports: ${REPORT}.*"
