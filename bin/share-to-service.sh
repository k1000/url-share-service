#!/data/data/com.termux/files/usr/bin/bash
# Share handler: Termux:Share calls this script with the shared content.
# It sends the URL to the background service via the named pipe.

PIPE="$PREFIX/var/run/url-service.fifo"

# Read shared content from stdin (standard Termux:Share behavior)
url=$(cat)

# If stdin is empty, use the first argument (file path from Termux:Share)
if [[ -z "$url" && -n "$1" && -f "$1" ]]; then
    url=$(cat "$1" 2>/dev/null | head -1)
fi

# Fallback: use first argument directly
if [[ -z "$url" && -n "$1" ]]; then
    url="$1"
fi

# Send to the named pipe if the service is running
if [[ -p "$PIPE" ]]; then
    echo "$url" > "$PIPE"
else
    # Fallback: log to file if service isn't running
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] (service down) URL: $url" >> "$PREFIX/var/log/url-service.log"
fi
