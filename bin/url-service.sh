#!/data/data/com.termux/files/usr/bin/bash
# URL Service - listens on a named pipe for shared URLs and processes them
# This runs as a persistent background service via runit (termux-services)

PIPE="$PREFIX/var/run/url-service.fifo"
PIDFILE="$PREFIX/var/run/url-service.pid"
LOGFILE="$PREFIX/var/log/url-service.log"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" >> "$LOGFILE"
}

# Create the named pipe (FIFO) if it doesn't exist
if [[ ! -p "$PIPE" ]]; then
    mkdir -p "$(dirname "$PIPE")"
    rm -f "$PIPE"
    mkfifo "$PIPE"
    log "Created named pipe: $PIPE"
fi

log "URL Service started, waiting for shared URLs..."

while true; do
    if read -r url < "$PIPE"; then
        if [[ -n "$url" ]]; then
            log "Received URL: $url"

            # ==== CUSTOM PROCESSING ====
            # Forward the URL to api.enquire.app
            response=$(curl -s -w "\n%{http_code}" -X POST \
                "https://api.enquire.app" \
                -H "Content-Type: application/json" \
                -d "{\"url\": \"$url\"}" 2>>"$LOGFILE")

            http_code=$(echo "$response" | tail -1)
            body=$(echo "$response" | head -n -1)

            log "Forwarded to api.enquire.app → HTTP $http_code"

            # Optional: show a notification with the result
            # termux-notification --title "URL Shared" --content "HTTP $http_code"

            log "Processed: $url"
        fi
    else
        log "Pipe read failed, recreating..."
        rm -f "$PIPE"
        mkfifo "$PIPE"
    fi
done
