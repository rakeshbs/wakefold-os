if [ -t 0 ] && [ -z "${SSH_CONNECTION:-}" ] && [ "$(id -u)" = 0 ]; then
    if [ ! -f /etc/wakefold/network-setup-seen ]; then
        if wakefold-setup; then
            touch /etc/wakefold/network-setup-seen
        fi
    else
        printf 'Run wakefold-setup for Wi-Fi and Ethernet settings.\n'
    fi
fi
