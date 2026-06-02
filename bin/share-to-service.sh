#!/data/data/com.termux/files/usr/bin/bash
# Termux:Share handler — forwards shared URL directly to api.enquire.app

url=$(cat)

# Fallback: read from file if passed as argument
if [[ -z "$url" && -n "$1" && -f "$1" ]]; then
    url=$(cat "$1" 2>/dev/null | head -1)
fi
if [[ -z "$url" && -n "$1" ]]; then
    url="$1"
fi

if [[ -z "$url" ]]; then
    echo "No URL received" >&2
    exit 1
fi

# POST to API
response=$(curl -s -w "\n%{http_code}" -X POST \
    "https://api.enquire.app" \
    -H "Content-Type: application/json" \
    -d "{\"url\": \"$url\"}")

http_code=$(echo "$response" | tail -1)
echo "Sent to api.enquire.app → HTTP $http_code" >> "$PREFIX/var/log/url-share.log"
