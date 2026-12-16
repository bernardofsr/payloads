#!/usr/bin/env bash

# CIVIS Intelligence
# Cross-platform System Reconnaissance
# macOS / Linux
# Version 1.0

set +e

CYAN='\033[0;36m'
GREEN='\033[0;32m'
RESET='\033[0m'

section() {
    echo
    echo -e "${GREEN}[+] $1${RESET}"
    echo "----------------------------------------"
}

echo
echo -e "${CYAN}========================================${RESET}"
echo -e "${CYAN}       SYSTEM RECONNAISSANCE${RESET}"
echo -e "${CYAN}========================================${RESET}"

OS="$(uname -s)"

# 1. System Information
section "SYSTEM INFORMATION"

echo "Hostname: $(hostname)"
echo "Operating System: $OS"
echo "Kernel: $(uname -r)"
echo "Architecture: $(uname -m)"
echo "Current Date: $(date)"

if [[ "$OS" == "Darwin" ]]; then
    echo "Manufacturer: Apple"
    sw_vers
    echo "Computer Model: $(sysctl -n hw.model 2>/dev/null)"
    echo "CPU: $(sysctl -n machdep.cpu.brand_string 2>/dev/null)"
    echo "Memory: $(sysctl -n hw.memsize 2>/dev/null | awk '{printf "%.2f GB\n", $1/1073741824}')"
else
    if [[ -f /etc/os-release ]]; then
        . /etc/os-release
        echo "Distribution: $PRETTY_NAME"
    fi

    echo "CPU:"
    lscpu 2>/dev/null | grep -E 'Model name|Architecture|CPU\(s\)' | head -5

    echo "Memory:"
    free -h 2>/dev/null
fi

# 2. Current User
section "USER INFORMATION"

whoami
id
groups

# 3. Domain Information
section "DOMAIN INFORMATION"

if [[ "$OS" == "Darwin" ]]; then
    dsconfigad -show 2>/dev/null || echo "No Active Directory binding detected or unavailable."
else
    echo "Hostname domain: $(hostname -d 2>/dev/null)"
    if command -v realm >/dev/null 2>&1; then
        realm list 2>/dev/null
    fi
fi

# 4. Network Information
section "NETWORK INFORMATION"

if [[ "$OS" == "Darwin" ]]; then
    ifconfig | grep -E '^[a-z]|inet '
    echo
    echo "Default Gateway:"
    route -n get default 2>/dev/null | grep gateway
else
    if command -v ip >/dev/null 2>&1; then
        ip -brief address
        echo
        echo "Default Gateway:"
        ip route | grep default
    else
        ifconfig 2>/dev/null
    fi
fi

# 5. DNS Configuration
section "DNS CONFIGURATION"

if [[ "$OS" == "Darwin" ]]; then
    scutil --dns 2>/dev/null | grep -E 'nameserver\[[0-9]+\]'
else
    if command -v resolvectl >/dev/null 2>&1; then
        resolvectl dns
    else
        grep -E 'nameserver|search' /etc/resolv.conf 2>/dev/null
    fi
fi

# 6. Running Processes
section "RUNNING PROCESSES"

if [[ "$OS" == "Darwin" ]]; then
    ps -Ao pid,comm,%cpu -r | head -16
else
    ps -Ao pid,comm,%cpu --sort=-%cpu 2>/dev/null | head -16
fi

# 7. Installed Security Products
section "SECURITY PRODUCTS"

for tool in mdatp falconctl sentinelctl sophosctl; do
    if command -v "$tool" >/dev/null 2>&1; then
        echo "[FOUND] $tool: $(command -v "$tool")"
    fi
done

# 8. Microsoft Defender Status
section "MICROSOFT DEFENDER STATUS"

if command -v mdatp >/dev/null 2>&1; then
    mdatp health 2>/dev/null
else
    echo "Microsoft Defender CLI (mdatp) not detected."
fi

# 9. Local Administrators
section "LOCAL ADMINISTRATORS"

if [[ "$OS" == "Darwin" ]]; then
    dscl . -read /Groups/admin GroupMembership 2>/dev/null
else
    getent group sudo 2>/dev/null
    getent group wheel 2>/dev/null
fi

# 10. Firewall
section "FIREWALL STATUS"

if [[ "$OS" == "Darwin" ]]; then
    /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate 2>/dev/null
else
    if command -v ufw >/dev/null 2>&1; then
        ufw status
    elif command -v firewall-cmd >/dev/null 2>&1; then
        firewall-cmd --state
    elif command -v nft >/dev/null 2>&1; then
        nft list ruleset 2>/dev/null | head -30
    elif command -v iptables >/dev/null 2>&1; then
        iptables -L -n 2>/dev/null | head -30
    else
        echo "No supported firewall management tool detected."
    fi
fi

echo
echo -e "${CYAN}========================================${RESET}"
echo -e "${CYAN} RECONNAISSANCE COMPLETED${RESET}"
echo -e "${CYAN}========================================${RESET}"
