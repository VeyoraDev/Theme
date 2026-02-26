#!/bin/bash

# ===============================================
#            YORACTYL PROJECT
#     Pterodactyl Theme Installer
#        Developed by VeyoraDev
#        Telegram: @vdnox
# ===============================================

# Warna untuk output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
ORANGE='\033[0;33m'
PINK='\033[1;35m'
WHITE='\033[1;37m'
NC='\033[0m'

# Konfigurasi
PANEL_DIR="/var/www/pterodactyl"
BACKUP_DIR="/var/www/pterodactyl_backup_$(date +%F_%H-%M)"

# Function loading animation
loading_animation() {
    local text="$1"
    local steps=10
    local step_duration=0.1
    
    printf "    ${YELLOW}${text} [${NC}"
    for ((i=0; i<steps; i++)); do
        printf "${GREEN}▰${NC}"
        sleep $step_duration
    done
    printf "${YELLOW}] Done!${NC}\n"
}

# Banner
show_banner() {
    clear
    echo "============================================================="
    echo "                     YORACTYL PROJECT"
    echo "               Developed by VeyoraDev"
    echo "               Telegram: @vdnox"
    echo "============================================================="
    echo
}

# Cek root
check_root() {
    if [ "$EUID" -ne 0 ]; then
        echo -e "${RED}[ERROR] Harap jalankan script ini sebagai root (sudo su)${NC}"
        exit 1
    fi
}

# Cek Pterodactyl
check_pterodactyl() {
    if [ ! -d "$PANEL_DIR" ]; then
        echo -e "${RED}[ERROR] Pterodactyl Panel tidak ditemui di $PANEL_DIR${NC}"
        echo -e "${YELLOW}Pastikan Pterodactyl sudah dipasang terlebih dahulu.${NC}"
        exit 1
    fi
}

# Backup function
backup_panel() {
    echo -e "${YELLOW}[INFO] Membuat Backup Panel...${NC}"
    
    mkdir -p "$BACKUP_DIR"
    
    rsync -av --exclude 'storage' --exclude 'node_modules' --exclude '.git' \
          --exclude 'vendor' --exclude 'bootstrap/cache' \
          "$PANEL_DIR/" "$BACKUP_DIR/" > /dev/null 2>&1
    
    if [ -f "$PANEL_DIR/.env" ]; then
        cp "$PANEL_DIR/.env" "$BACKUP_DIR/.env.backup"
    fi
    
    echo -e "${GREEN}[✓] Backup berjaya disimpan di: $BACKUP_DIR${NC}"
}

# Restore function
restore_panel() {
    echo -e "${YELLOW}[INFO] Mencari backup terbaru...${NC}"
    
    LATEST_BACKUP=$(ls -td /var/www/pterodactyl_backup_* 2>/dev/null | head -n1)
    
    if [ -z "$LATEST_BACKUP" ]; then
        echo -e "${RED}[ERROR] Tiada backup dijumpai!${NC}"
        return 1
    fi
    
    echo -e "${GREEN}[✓] Backup dijumpai: $LATEST_BACKUP${NC}"
    
    cd "$PANEL_DIR"
    php artisan down
    
    rsync -av "$LATEST_BACKUP/" "$PANEL_DIR/" > /dev/null 2>&1
    
    if [ -f "$LATEST_BACKUP/.env.backup" ]; then
        cp "$LATEST_BACKUP/.env.backup" "$PANEL_DIR/.env"
    fi
    
    loading_animation "Memulihkan database"
    composer install --no-dev --optimize-autoloader > /dev/null 2>&1
    php artisan migrate --force > /dev/null 2>&1
    
    loading_animation "Membersihkan cache"
    php artisan view:clear > /dev/null 2>&1
    php artisan config:clear > /dev/null 2>&1
    php artisan cache:clear > /dev/null 2>&1
    
    fix_permissions
    php artisan up
    
    echo -e "${GREEN}[✓] Panel berjaya dipulihkan!${NC}"
}

# Uninstall theme
uninstall_theme() {
    echo -e "${YELLOW}[INFO] Mula uninstall theme...${NC}"
    
    cd "$PANEL_DIR"
    php artisan down
    
    loading_animation "Mengembalikan ke original"
    
    LATEST_BACKUP=$(ls -td /var/www/pterodactyl_backup_* 2>/dev/null | head -n1)
    
    if [ ! -z "$LATEST_BACKUP" ]; then
        rsync -av "$LATEST_BACKUP/" "$PANEL_DIR/" > /dev/null 2>&1
        if [ -f "$LATEST_BACKUP/.env.backup" ]; then
            cp "$LATEST_BACKUP/.env.backup" "$PANEL_DIR/.env"
        fi
    fi
    
    composer install --no-dev --optimize-autoloader > /dev/null 2>&1
    php artisan migrate --force > /dev/null 2>&1
    php artisan view:clear > /dev/null 2>&1
    php artisan config:clear > /dev/null 2>&1
    php artisan cache:clear > /dev/null 2>&1
    
    fix_permissions
    php artisan up
    
    echo -e "${GREEN}[✓] Theme berjaya diuninstall!${NC}"
}

# Fix permissions
fix_permissions() {
    chown -R www-data:www-data "$PANEL_DIR"
    chmod -R 755 "$PANEL_DIR/storage" "$PANEL_DIR/bootstrap/cache"
}

# Install dependencies
install_deps() {
    echo -e "${YELLOW}[INFO] Menginstall dependencies...${NC}"
    apt update -y > /dev/null 2>&1
    apt install -y zip unzip curl tar rsync git > /dev/null 2>&1
}

# Install NodeJS & Yarn
install_node() {
    echo -e "${YELLOW}[INFO] Menyediakan NodeJS & Yarn...${NC}"
    
    curl -fsSL https://deb.nodesource.com/setup_20.x | bash - > /dev/null 2>&1
    apt install -y nodejs > /dev/null 2>&1
    npm i -g yarn > /dev/null 2>&1
}

# Function untuk HAPUSKAN SEMUA reviactyl - termasuk LOGO
hapuskan_reviactyl() {
    echo -e "${YELLOW}[INFO] Menghapuskan semua jejak Reviactyl...${NC}"
    
    # 1. TUKAR DALAM SEMUA FILE TEKS
    loading_animation "Scan semua file"
    
    find "$PANEL_DIR" -type f \( \
        -name "*.php" -o \
        -name "*.js" -o \
        -name "*.css" -o \
        -name "*.json" -o \
        -name "*.blade.php" -o \
        -name "*.html" -o \
        -name "*.txt" -o \
        -name "*.md" \) 2>/dev/null | while read file; do
        
        sed -i 's/Reviactyl/Yoractyl/g' "$file" 2>/dev/null
        sed -i 's/reviactyl/yoractyl/g' "$file" 2>/dev/null
        sed -i 's/REVIACTYL/YORACTYL/g' "$file" 2>/dev/null
    done
    
    # 2. TUKAR DALAM FILE-FILE UTAMA
    loading_animation "Tukar dalam layout"
    
    find "$PANEL_DIR/resources/views" -type f -name "*.blade.php" 2>/dev/null | while read file; do
        sed -i 's/Reviactyl/Yoractyl/g' "$file" 2>/dev/null
        sed -i 's/reviactyl/yoractyl/g' "$file" 2>/dev/null
    done
    
    # 3. TUKAR DALAM PUBLIC ASSETS
    loading_animation "Tukar dalam assets"
    
    find "$PANEL_DIR/public" -type f \( -name "*.js" -o -name "*.css" \) 2>/dev/null | while read file; do
        sed -i 's/Reviactyl/Yoractyl/g' "$file" 2>/dev/null
        sed -i 's/reviactyl/yoractyl/g' "$file" 2>/dev/null
    done
    
    # 4. HAPUS DAN GANTI LOGO REVIACTYL - INI YANG PENTING!
    loading_animation "Ganti logo Reviactyl"
    
    # Cari semua fail gambar logo
    find "$PANEL_DIR/public" -type f \( -name "*logo*" -o -name "*favicon*" -o -name "*brand*" \) \
        \( -name "*.png" -o -name "*.svg" -o -name "*.jpg" -o -name "*.jpeg" -o -name "*.ico" \) 2>/dev/null | while read logo_file; do
        
        # Backup dulu
        mkdir -p "$BACKUP_DIR/logos"
        cp "$logo_file" "$BACKUP_DIR/logos/" 2>/dev/null
        
        # Hapus file logo lama
        rm -f "$logo_file" 2>/dev/null
    done
    
    # Buat folder untuk logo baru
    mkdir -p "$PANEL_DIR/public/assets/yoractyl"
    mkdir -p "$PANEL_DIR/public/images/yoractyl"
    mkdir -p "$PANEL_DIR/public/img/yoractyl"
    
    # Buat logo text-based sebagai gantian
    cat > "$PANEL_DIR/public/css/custom/yoractyl-logo.css" << 'EOF'
/* YORACTYL CUSTOM LOGO */
.navbar-brand img, 
.logo-img,
img[src*="logo"],
img[alt*="Logo"],
img[src*="favicon"] {
    display: none !important;
}

.navbar-brand, .logo {
    background: transparent !important;
    position: relative !important;
    padding-left: 10px !important;
}

.navbar-brand:before, 
.logo:before,
.navbar-brand a:before {
    content: "Yoractyl" !important;
    display: inline-block !important;
    font-size: 1.5rem !important;
    font-weight: bold !important;
    color: #ffffff !important;
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%) !important;
    -webkit-background-clip: text !important;
    -webkit-text-fill-color: transparent !important;
    padding: 5px 10px !important;
}

/* Favicon ganti dengan text kecil */
link[rel*="icon"] {
    display: none !important;
}
EOF

    # Inject CSS logo
    if [ -f "$PANEL_DIR/resources/views/layouts/admin.blade.php" ]; then
        if ! grep -q "yoractyl-logo.css" "$PANEL_DIR/resources/views/layouts/admin.blade.php"; then
            sed -i '/<\/head>/i <link rel="stylesheet" href="/css/custom/yoractyl-logo.css">' "$PANEL_DIR/resources/views/layouts/admin.blade.php" 2>/dev/null
        fi
    fi
    
    # 5. BUAT FAVICON BARU (BASE64)
    mkdir -p "$PANEL_DIR/public/favicon"
    
    # Buat favicon.ico ringkas
    echo "<!-- Yoractyl Favicon -->
<link rel=\"icon\" href=\"data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 100'><text y='.9em' font-size='90' fill='%23667eea'>Y</text></svg>\">
<link rel=\"shortcut icon\" href=\"data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 100'><text y='.9em' font-size='90' fill='%23667eea'>Y</text></svg>\">" > "$PANEL_DIR/resources/views/vendor/yoractyl/favicon.blade.php"
    
    # 6. TUKAR NAMA FILE DAN FOLDER
    loading_animation "Tukar nama folder/file"
    
    find "$PANEL_DIR" -depth -name "*reviactyl*" 2>/dev/null | while read file; do
        newname=$(echo "$file" | sed 's/reviactyl/yoractyl/g' | sed 's/Reviactyl/Yoractyl/g')
        if [ "$file" != "$newname" ]; then
            mv "$file" "$newname" 2>/dev/null
        fi
    done
    
    # 7. CLEAR CACHE
    php artisan view:clear > /dev/null 2>&1
    php artisan config:clear > /dev/null 2>&1
    php artisan cache:clear > /dev/null 2>&1
    
    loading_animation "Reviactyl habis dihapus"
    echo -e "${GREEN}[✓] SEMUA Reviactyl (termasuk logo) telah ditukar kepada Yoractyl${NC}"
}

# Install theme
install_theme() {
    echo -e "${YELLOW}[INFO] Mula instalasi Yoractyl Theme...${NC}"
    
    # Backup dulu
    backup_panel
    
    # Install deps
    install_deps
    install_node
    
    cd "$PANEL_DIR"
    php artisan down
    
    # Download theme files dari Reviactyl
    loading_animation "Muat turun theme"
    curl -L -k -o panel.tar.gz https://github.com/reviactyl/panel/releases/latest/download/panel.tar.gz > /dev/null 2>&1
    
    loading_animation "Extract theme"
    tar -xzvf panel.tar.gz > /dev/null 2>&1
    
    # PANGGIL FUNCTION HAPUSKAN REVIACTYL - TERMASUK LOGO
    hapuskan_reviactyl
    
    loading_animation "Memasang dependencies PHP"
    composer install --no-dev --optimize-autoloader > /dev/null 2>&1
    
    loading_animation "Migrate database"
    php artisan migrate --seed --force > /dev/null 2>&1
    
    loading_animation "Membersihkan cache"
    php artisan view:clear > /dev/null 2>&1
    php artisan config:clear > /dev/null 2>&1
    
    fix_permissions
    php artisan up
    
    rm -f panel.tar.gz
    
    echo
    echo "============================================================="
    echo "            INSTALASI YORACTYL BERJAYA!"
    echo "============================================================="
    echo "✓ Semua text Reviactyl → Yoractyl"
    echo "✓ Logo Reviactyl dihapus & diganti"
    echo "✓ Favicon baru (huruf Y)"
    echo "Backup: $BACKUP_DIR"
    echo "============================================================="
    echo
    echo -e "${GREEN}✓ TAKDE LOGO REVIACTYL LAGI!${NC}"
    echo -e "${YELLOW}⚠ Sila refresh browser (Ctrl+F5) untuk melihat perubahan${NC}"
}

# Main menu
show_menu() {
    show_banner
    echo "============================================================="
    echo "                     YORACTYL PROJECT"
    echo "============================================================="
    echo
    echo "Pilih option:"
    echo "[1] Install Theme"
    echo "[2] Uninstall Theme"
    echo "[3] Restore Theme"
    echo "[4] Exit"
    echo
    read -p "Select [1-4]: " choice
    
    case $choice in
        1)
            install_theme
            ;;
        2)
            uninstall_theme
            ;;
        3)
            restore_panel
            ;;
        4)
            echo -e "${GREEN}Terima kasih menggunakan Yoractyl Project!${NC}"
            exit 0
            ;;
        *)
            echo -e "${RED}Pilihan tidak valid!${NC}"
            sleep 2
            show_menu
            ;;
    esac
    
    echo
    read -p "Tekan Enter untuk kembali ke menu utama..."
    show_menu
}

# Run script
check_root
check_pterodactyl
show_menu
