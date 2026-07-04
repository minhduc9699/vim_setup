#!/usr/bin/env bash
set -euo pipefail

iface=$(route get default 2>/dev/null | awk '/interface:/{print $2; exit}')
[ -z "${iface:-}" ] && exit 0

read_bytes() {
  netstat -ibn | awk -v i="$iface" '$1 == i && $3 ~ /^<Link/ { print $7, $10; exit }'
}

read -r rx1 tx1 < <(read_bytes)
sleep 1
read -r rx2 tx2 < <(read_bytes)
[ -z "${rx2:-}" ] && exit 0

fmt() {
  awk -v b="$1" 'BEGIN {
    if (b < 1024)            printf "%dB/s",   b
    else if (b < 1048576)    printf "%.1fK/s", b / 1024
    else                     printf "%.1fM/s", b / 1048576
  }'
}

rx=$(fmt "$((rx2 - rx1))")
tx=$(fmt "$((tx2 - tx1))")

printf '#[fg=#9ece6a] ↓ %s #[fg=#7dcfff]↑ %s ' "$rx" "$tx"
