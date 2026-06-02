# URL Share Service

A **Termux background service** that receives URLs shared from Android via **Termux:Share** and forwards them to a custom API.

## Architecture

```
Android Share
     ↓  (tap "Termux:Share")
Termux:Share app
     ↓  (calls handler script)
share-to-service.sh  ──→  [named pipe]  ──→  url-service (runit daemon)
                                                    ↓
                                           POST https://api.enquire.app
```

## Files

| File | Purpose |
|---|---|
| `bin/url-service.sh` | Background daemon — listens on a named pipe, POSTs URLs to the API |
| `bin/share-to-service.sh` | Termux:Share handler — writes shared content into the named pipe |
| `service/run` | runit `run` script for the persistent service |
| `service/log/run` | runit log service script |

## Setup

### 1. Install dependencies
```bash
pkg install curl termux-services
```

### 2. Deploy

```bash
# Copy scripts
cp bin/url-service.sh ~/bin/
cp bin/share-to-service.sh ~/bin/
chmod +x ~/bin/url-service.sh ~/bin/share-to-service.sh

# Install runit service
cp -r service $PREFIX/var/service/url-service
sv-enable url-service
```

### 3. Configure Termux:Share

Install **Termux:Share** from F-Droid, then set its handler to:

```
/data/data/com.termux/files/home/bin/share-to-service.sh
```

### 4. Customize the API endpoint

Edit `~/bin/url-service.sh` and change the curl URL to your API:

```bash
curl -X POST "https://api.enquire.app/api/share" \
```

Restart after changes:
```bash
sv restart url-service
```

### 5. Share a URL

From any Android app → **Share** → choose **Termux:Share** → URL flows to your API.

## Logs

```bash
tail -f $PREFIX/var/log/url-service.log
```

## Service management

```bash
sv status url-service
sv restart url-service
sv down url-service
sv disable url-service
```
