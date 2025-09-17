#!/usr/bin/env bash
# =================================================
# Script Auto Deploy Aplikasi
# Fitur: Git Pull, Install Dependency, Restart Service,
# Logging, Notifikasi Telegram
# =================================================

set -euo pipefail
IFS=$'\n\t'

# ---------- Konfigurasi ----------
APP_DIR="/var/www/myapp"
BRANCH="main"
SERVICE_NAME="myapp.service"
LOGFILE="/var/log/deploy.log"
TELEGRAM_BOT="123456:ABCDEF-TOKEN"
TELEGRAM_CHAT="-1001234567890"

# ---------- Logging ----------
log() {
    local level="$1"; shift
    local msg="$*"
    echo "$(date '+%Y-%m-%d %H:%M:%S') [$level] $msg" | tee -a "$LOGFILE"
}

notify() {
    local msg="$1"
    curl -s -X POST "https://api.telegram.org/bot${TELEGRAM_BOT}/sendMessage" \
         -d chat_id="${TELEGRAM_CHAT}" \
         -d text="$msg" >/dev/null
}

# ---------- Error Handler ----------
error_exit() {
    log "ERROR" "$*"
    notify "❌ Deploy gagal: $*"
    exit 1
}
trap 'error_exit "Error pada baris $LINENO"' ERR

# ---------- Deploy ----------
log "INFO" "Memulai deployment aplikasi di $APP_DIR"

cd "$APP_DIR"

log "INFO" "Checkout ke branch $BRANCH"
git fetch origin
git checkout "$BRANCH"
git pull origin "$BRANCH"

if [[ -f "package.json" ]]; then
    log "INFO" "Menjalankan npm install"
    npm install --production
elif [[ -f "composer.json" ]]; then
    log "INFO" "Menjalankan composer install"
    composer install --no-dev --optimize-autoloader
fi

log "INFO" "Restart service $SERVICE_NAME"
sudo systemctl restart "$SERVICE_NAME"

log "INFO" "Deployment selesai sukses!"
notify "✅ Deployment sukses untuk branch $BRANCH di server 🚀"
