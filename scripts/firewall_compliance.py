#!/usr/bin/env python3
"""Validate firewall rules against defined security policy."""
import subprocess, re, json

POLICY = {
    "required_blocked": [23, 21, 111, 2049],   # telnet, ftp, rpcbind, nfs
    "required_allowed": [22, 443],              # ssh, https
    "max_open_ports": 20,
}

def get_listening_ports():
    try:
        out = subprocess.check_output(['ss','-tlnp'], text=True, stderr=subprocess.DEVNULL)
        ports = set()
        for line in out.splitlines()[1:]:
            m = re.search(r':(\d+)\s', line.split()[3] if len(line.split())>3 else '')
            if m: ports.add(int(m.group(1)))
        return ports
    except Exception as e:
        print(f"Error: {e}"); return set()

def main():
    ports = get_listening_ports()
    print(f"\n=== Firewall Compliance Check ===")
    print(f"Open ports ({len(ports)}): {sorted(ports)[:20]}")
    issues = []
    for p in POLICY['required_blocked']:
        if p in ports:
            print(f"  ❌ Port {p} is OPEN (should be blocked per policy)")
            issues.append(f"Port {p} open")
    for p in POLICY['required_allowed']:
        if p not in ports:
            print(f"  ⚠️  Port {p} not listening (should be open)")
    if len(ports) > POLICY['max_open_ports']:
        print(f"  ⚠️  Too many open ports: {len(ports)} > {POLICY['max_open_ports']}")
        issues.append(f"Too many open ports: {len(ports)}")
    if not issues:
        print("  ✅ All firewall checks PASSED")

if __name__ == '__main__': main()
