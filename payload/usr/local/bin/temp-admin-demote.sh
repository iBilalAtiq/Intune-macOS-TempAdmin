#!/bin/bash
LOG="/var/log/temp-admin.log"
log() { echo "$(date '+%Y-%m-%d %H:%M:%S') $1" >> "$LOG"; }

USER_FILE=/var/db/tempadmin/user
EXPIRY_FILE=/var/db/tempadmin/expiry

[ -f "$USER_FILE" ] && [ -f "$EXPIRY_FILE" ] || { log "No demotion job pending."; exit 0; }

USERNAME=$(cat "$USER_FILE")
EXPIRY=$(cat "$EXPIRY_FILE")
NOW=$(date +%s)
WAIT=$(( EXPIRY - NOW ))

if [ "$WAIT" -gt 0 ]; then
    log "Sleeping $WAIT seconds before demoting $USERNAME."
    sleep "$WAIT"
fi

/usr/sbin/dseditgroup -o edit -d "$USERNAME" -t user admin
log "Removed admin from $USERNAME."

# Cleanup
rm -f "$USER_FILE" "$EXPIRY_FILE"
launchctl bootout system/com.company.tempadmin.demote 2>/dev/null \
    || launchctl unload /Library/LaunchDaemons/com.company.tempadmin.demote.plist
exit 0
