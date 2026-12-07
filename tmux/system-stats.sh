#!/usr/bin/env bash
set -euo pipefail

cpu_load=$(sysctl -n vm.loadavg 2>/dev/null | awk '{ print $2 }')

page_size=$(vm_stat 2>/dev/null | awk '/page size of/ { gsub(/[^0-9]/, "", $8); print $8; exit }')
mem_total=$(sysctl -n hw.memsize 2>/dev/null)
free_pages=$(vm_stat 2>/dev/null | awk '
  /Pages free:/ { gsub(/\./, "", $3); free=$3 }
  /Pages speculative:/ { gsub(/\./, "", $3); speculative=$3 }
  END { print free + speculative }
')

if [ -z "${cpu_load:-}" ] || [ -z "${page_size:-}" ] || [ -z "${mem_total:-}" ] || [ -z "${free_pages:-}" ]; then
  exit 0
fi

ram_used_pct=$(awk -v total="$mem_total" -v free_pages="$free_pages" -v page_size="$page_size" 'BEGIN {
  used = total - (free_pages * page_size)
  if (used < 0) used = 0
  printf "%.0f%%", used / total * 100
}')

printf '#[fg=#7aa2f7] CPU %s #[fg=#bb9af7]RAM %s ' "$cpu_load" "$ram_used_pct"
