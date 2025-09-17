#!/usr/bin/env bash

set -euo pipefail
IFS=$'\n\t'

# ---------- Konfigurasi ----------
LOGFILE="/var/log/myscript.log"
API_URL="https://jsonplaceholder.typicode.com/posts"

# ---------- Logging ----------
log() {
    local level="$1"; shift
    local msg="$*"
    echo "$(date '+%Y-%m-%d %H:%M:%S') [$level] $msg" | tee -a "$LOGFILE"
}

# ---------- Error Handler ----------
error_exit() {
    log "ERROR" "$*"
    exit 1
}
trap 'error_exit "Terjadi error pada baris $LINENO"' ERR

# ---------- Help ----------
usage() {
    cat <<EOF
Usage: $0 [OPTIONS]

Options:
  -u, --user USERNAME    Tentukan username
  -p, --parallel N       Jalankan dalam N parallel jobs
  -h, --help             Tampilkan help ini
EOF
    exit 0
}

# ---------- Parse Arguments ----------
USERNAME="your_username"
PARALLEL=1

while [[ $# -gt 0 ]]; do
    case "$1" in
        -u|--user) USERNAME="$2"; shift 2;;
        -p|--parallel) PARALLEL="$2"; shift 2;;
        -h|--help) usage;;
        *) error_exit "Argumen tidak dikenal: $1";;
    esac
done

if [[ -z "$USERNAME" ]]; then
    error_exit "USERNAME wajib diisi. Gunakan -u <nama>"
fi

# ---------- Fungsi Utama ----------
fetch_data() {
    local id="$1"
    curl -s "${API_URL}/${id}" \
        | jq -r '.title' \
        || error_exit "Gagal ambil data untuk ID $id"
}

# ---------- Parallel Execution ----------
log "INFO" "Memulai fetch data untuk user $USERNAME dengan $PARALLEL job parallel..."
seq 1 10 | xargs -n1 -P"$PARALLEL" bash -c 'fetch_data "$@"' _

log "INFO" "Selesai."
