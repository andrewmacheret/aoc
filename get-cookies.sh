#!/usr/bin/env -S bash -e
# Prints Firefox cookies for a domain as "name=value; name=value"

DOMAIN="$1"
PROFILE="$( ls -d "$HOME/Library/Application Support/Firefox/Profiles/"*.default-release | head -1 )"
TMP="$( mktemp -d )"
trap 'rm -rf "$TMP"' EXIT

# Copy (including -wal) since Firefox locks the db and may hold recent cookies in the WAL
cp "$PROFILE"/cookies.sqlite* "$TMP"/
sqlite3 "$TMP/cookies.sqlite" "SELECT group_concat(name || '=' || value, '; ') FROM moz_cookies WHERE host IN ('$DOMAIN', '.$DOMAIN')"
