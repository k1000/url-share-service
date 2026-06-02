# URL Share Service

A **Termux:Share handler** that receives URLs shared from Android and forwards them to a custom API.

## Architecture

```
Android Share → Termux:Share → share-to-service.sh → POST https://api.enquire.app
```

No daemon, no named pipe — just a single script that runs when you share.

## Setup

### 1. Dependencies
```bash
pkg install curl
```

### 2. Deploy
```bash
cp bin/share-to-service.sh ~/bin/
chmod +x ~/bin/share-to-service.sh
```

### 3. Configure Termux:Share

Install **Termux:Share** from F-Droid, set its handler to:
```
/data/data/com.termux/files/home/bin/share-to-service.sh
```

### 4. Share a URL

From any Android app → **Share** → choose **Termux:Share** → URL is POSTed to your API.

## Customize

Edit the `curl` URL and payload in `~/bin/share-to-service.sh` to match your API.

## Logs

```bash
tail -f $PREFIX/var/log/url-share.log
```
