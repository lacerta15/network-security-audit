#!/usr/bin/env bash
echo "=== IDS/IPS Status Check ==="
echo ""
echo "--- Fail2ban ---"
if systemctl is-active --quiet fail2ban 2>/dev/null; then
    echo "  ✅ fail2ban: RUNNING"
    fail2ban-client status 2>/dev/null | head -5
    fail2ban-client status sshd 2>/dev/null | head -8 || true
else
    echo "  ❌ fail2ban: NOT RUNNING"
    echo "  Install: yum install fail2ban && systemctl enable --now fail2ban"
fi

echo ""
echo "--- SELinux AVC Denials (last 24h) ---"
ausearch -m AVC -ts today 2>/dev/null | grep "avc:" | tail -10 ||     echo "  (no AVC denials or ausearch not available)"

echo ""
echo "--- Recent blocked IPs (firewall) ---"
journalctl -u firewalld --since "24 hours ago" 2>/dev/null |     grep "REJECT\|DROP" | grep -oE '[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}' |     sort | uniq -c | sort -rn | head -10 ||     echo "  (no blocked IPs in firewalld logs)"
