# !/bin/bash
# Script Shell Basic

# Menampilkan tanggal dan waktu
echo "==============================="
tanggal_sekarang=$(date +"%Y-%m-%d")
echo "Tanggal & Waktu: $tanggal_sekarang"
echo "==============================="

if [ "$tanggal_sekarang" = $(date +"%Y-%m-%d") ]; then
    echo "Perintah date berhasil dijalankan."
else
    echo "Perintah date gagal dijalankan."
fi

# Menampilkan user yang login
echo "User yang sedang login: $USER"

# Mengecek direktori kerja sekarang
echo "Direktori saat ini: $(pwd)"

# Mengecek penggunaan disk
echo "==============================="
echo "Cek Disk Usage:"
df -h | grep '^/dev/'

# Input nama user
echo "==============================="
read -p "Siapa nama kamu? " name
echo "Halo $name, selamat belajar shell script! 🚀"
echo "Sekarang tanggal : $(date)"
echo $((1 - 2 + 1 + 5))