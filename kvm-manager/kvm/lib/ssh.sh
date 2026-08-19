#!/usr/bin/env bash

ssh_command() {
    local vm=${1:-}
    local ssh_ips ip

    require_vm "$vm"
    require_command ssh
    ssh_ips=$(vm_ips "$vm" | sed 's/,/\n/g' | grep -v '127.0.0.1')

    if [ -z "$ssh_ips" ]; then
        echo -e "${BOLD}Error:${RESET} No valid IPs found for $vm." >&2
        return 1
    fi

    while IFS= read -r ip; do
        [ -z "$ip" ] && continue

        echo -e "Attempting SSH connection to: ${BOLD}$ip${RESET}" >&2

        if [[ -n "${SUDO_USER:-}" && "$SUDO_USER" != "root" ]]; then
                # < /dev/tty reconnects your keyboard to the SSH process
                sudo -u "$SUDO_USER" ssh -t -o ConnectTimeout=5 "$ip" < /dev/tty
        else
            ssh -t -o ConnectTimeout=5 "$ip" < /dev/tty
        fi && return 0

        warn "SSH connection to $ip failed."
    done <<< "$ssh_ips"

    return 1
}
