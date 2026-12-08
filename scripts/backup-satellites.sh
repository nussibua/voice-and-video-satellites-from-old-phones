#!/usr/bin/env bash
# Back up the settings of every Kiosk Satellite phone (so a replacement phone can be restored).
# Reads each phone's remote-API password from a file that stays OUTSIDE the repo.
# Usage: backup-satellites.sh   (run weekly from a systemd timer)
set -euo pipefail

DEST=/path/to/backups/satellites            # directory with mode 700
SECRETS=/path/to/secrets                    # one file per phone: <name>.pw (mode 600)
KEEP_DAYS=90
declare -A PHONES=( [living]=satellite-living.local [kid]=satellite-kid.local [studio]=satellite-studio.local )

umask 077
mkdir -p "$DEST"
stamp=$(date +%F)
for name in "${!PHONES[@]}"; do
  host=${PHONES[$name]}
  pw=$(<"$SECRETS/$name.pw")
  token=$(curl -sf -m 20 -X POST "http://$host:2324/api/login" \
          -H 'Content-Type: application/json' -d "{\"password\":\"$pw\"}" | jq -r .token)
  curl -sf -m 30 -H "Authorization: Bearer $token" "http://$host:2324/api/settings" \
       > "$DEST/${name}_latest.json"
  cp "$DEST/${name}_latest.json" "$DEST/${name}_$stamp.json"
done
find "$DEST" -name '*_20*.json' -mtime +"$KEEP_DAYS" -delete
# The backups contain the intercom key and other secrets: never commit or share them.
