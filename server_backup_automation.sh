#!/usr/bin/env bash
# ================================================
# Script Backup Server Otomatis
# Fitur: Compress, Rsync, Logging, Notifikasi
# ================================================
# how to run?
# chmod +x backup.sh
# ./backup.sh
# crontab -e (add line below to run every day at 2am)
# 0 2 * * * /path/to/backup.sh

set -euo pipefail
IFS=$'\n\t'

# ---------- Konfigurasi ----------
BACKUP_SRC="/var/www /etc /home"
BACKUP_DIR="/backup"
REMOTE_USER="backupuser"
REMOTE_HOST="123.123.1.23"
REMOTE_DIR="/remote-backup"
LOGFILE="/var/log/backup.log"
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
    notify "❌ Backup gagal: $*"
    exit 1
}
trap 'error_exit "Error pada baris $LINENO"' ERR

# ---------- Backup ----------
DATE=$(date +%Y-%m-%d_%H-%M-%S)
ARCHIVE="${BACKUP_DIR}/backup-${DATE}.tar.gz"

log "INFO" "Membuat arsip backup: $ARCHIVE"
tar -czf "$ARCHIVE" $BACKUP_SRC

log "INFO" "Transfer backup ke remote server ${REMOTE_HOST}"
rsync -avz "$ARCHIVE" "${REMOTE_USER}@${REMOTE_HOST}:${REMOTE_DIR}/"

log "INFO" "Backup selesai sukses!"
notify "✅ Backup sukses: $ARCHIVE dikirim ke ${REMOTE_HOST}"
