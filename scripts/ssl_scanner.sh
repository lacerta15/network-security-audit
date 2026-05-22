#!/usr/bin/env bash
# Scan SSL/TLS configuration
HOST="${1:?Usage: $0 <host> [port]}"
PORT="${2:-443}"
echo "=== SSL/TLS Scan: $HOST:$PORT ==="

# Certificate info
echo "--- Certificate ---"
echo | openssl s_client -connect "${HOST}:${PORT}" -servername "$HOST" 2>/dev/null |     openssl x509 -noout -text 2>/dev/null |     grep -E "Subject:|Issuer:|Not Before:|Not After:|DNS:|Subject Alternative"

# Protocol support
echo ""
echo "--- Protocol Support ---"
for proto in ssl3 tls1 tls1_1 tls1_2 tls1_3; do
    result=$(echo | openssl s_client -connect "${HOST}:${PORT}" -"$proto" 2>&1)
    if echo "$result" | grep -q "Cipher is"; then
        echo "  ✅ $proto: SUPPORTED"
    else
        echo "  ❌ $proto: NOT SUPPORTED"
    fi
done

# Weak ciphers check
echo ""
echo "--- Weak Ciphers (RC4, DES, NULL) ---"
for cipher in RC4-MD5 DES-CBC3-SHA NULL-MD5 EXP-RC4-MD5; do
    result=$(echo | openssl s_client -cipher "$cipher" -connect "${HOST}:${PORT}" 2>&1)
    echo "$result" | grep -q "Cipher is" && echo "  ⚠️ $cipher SUPPORTED (WEAK)" ||         echo "  ✅ $cipher: Not supported"
done
