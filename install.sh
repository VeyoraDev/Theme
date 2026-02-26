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

# Function untuk pilih warna
select_color() {
    echo
    echo "Pilih warna theme:"
    echo "[1] Biru"
    echo "[2] Hijau"
    echo "[3] Merah"
    echo "[4] Kuning"
    echo "[5] Purple"
    echo "[6] Pink"
    echo "[7] Orange"
    echo "[8] Galaxy"
    echo
    read -p "Pilih warna [1-8]: " COLOR_CHOICE
}

# Install theme dengan warna
install_theme() {
    local color=$1
    
    echo -e "${YELLOW}[INFO] Mula instalasi Yoractyl Theme...${NC}"
    
    # Backup dulu
    backup_panel
    
    # Install deps
    install_deps
    install_node
    
    cd "$PANEL_DIR"
    php artisan down
    
    # Download theme files dari Reviactyl
    loading_animation "Muat turun Yoractyl theme"
    curl -L -k -o panel.tar.gz https://github.com/reviactyl/panel/releases/latest/download/panel.tar.gz > /dev/null 2>&1
    
    loading_animation "Extract theme"
    tar -xzvf panel.tar.gz > /dev/null 2>&1
    
    # Rename semua reviactyl kepada yoractyl
    echo -e "${YELLOW}[INFO] Menukar Reviactyl kepada Yoractyl...${NC}"
    
    # Ganti dalam semua file
    find "$PANEL_DIR" -type f -name "*.php" -o -name "*.js" -o -name "*.css" -o -name "*.json" 2>/dev/null | while read file; do
        sed -i 's/Reviactyl/Yoractyl/g' "$file" 2>/dev/null
        sed -i 's/reviactyl/yoractyl/g' "$file" 2>/dev/null
        sed -i 's/REVIACTYL/YORACTYL/g' "$file" 2>/dev/null
    done
    
    # Ganti dalam nama folder/files
    find "$PANEL_DIR" -name "*reviactyl*" 2>/dev/null | while read file; do
        newname=$(echo "$file" | sed 's/reviactyl/yoractyl/g')
        mv "$file" "$newname" 2>/dev/null
    done
    
    # Apply warna
    echo -e "${YELLOW}[INFO] Mengaplikasi warna pilihan...${NC}"
    
    case $color in
        1) # Biru
            find "$PANEL_DIR" -type f -name "*.css" -o -name "*.js" 2>/dev/null | while read file; do
                sed -i 's/#327fa8/#2196F3/g' "$file" 2>/dev/null
                sed -i 's/#42a5f5/#1976D2/g' "$file" 2>/dev/null
            done
            ;;
        2) # Hijau
            find "$PANEL_DIR" -type f -name "*.css" -o -name "*.js" 2>/dev/null | while read file; do
                sed -i 's/#327fa8/#4CAF50/g' "$file" 2>/dev/null
                sed -i 's/#42a5f5/#2E7D32/g' "$file" 2>/dev/null
            done
            ;;
        3) # Merah
            find "$PANEL_DIR" -type f -name "*.css" -o -name "*.js" 2>/dev/null | while read file; do
                sed -i 's/#327fa8/#F44336/g' "$file" 2>/dev/null
                sed -i 's/#42a5f5/#B71C1C/g' "$file" 2>/dev/null
            done
            ;;
        4) # Kuning
            find "$PANEL_DIR" -type f -name "*.css" -o -name "*.js" 2>/dev/null | while read file; do
                sed -i 's/#327fa8/#FFC107/g' "$file" 2>/dev/null
                sed -i 's/#42a5f5/#FFA000/g' "$file" 2>/dev/null
            done
            ;;
        5) # Purple
            find "$PANEL_DIR" -type f -name "*.css" -o -name "*.js" 2>/dev/null | while read file; do
                sed -i 's/#327fa8/#9C27B0/g' "$file" 2>/dev/null
                sed -i 's/#42a5f5/#6A1B9A/g' "$file" 2>/dev/null
            done
            ;;
        6) # Pink
            find "$PANEL_DIR" -type f -name "*.css" -o -name "*.js" 2>/dev/null | while read file; do
                sed -i 's/#327fa8/#E91E63/g' "$file" 2>/dev/null
                sed -i 's/#42a5f5/#AD1457/g' "$file" 2>/dev/null
            done
            ;;
        7) # Orange
            find "$PANEL_DIR" -type f -name "*.css" -o -name "*.js" 2>/dev/null | while read file; do
                sed -i 's/#327fa8/#FF9800/g' "$file" 2>/dev/null
                sed -i 's/#42a5f5/#F57C00/g' "$file" 2>/dev/null
            done
            ;;
        8) # Galaxy
            find "$PANEL_DIR" -type f -name "*.css" -o -name "*.js" 2>/dev/null | while read file; do
                sed -i 's/#327fa8/#3F51B5/g' "$file" 2>/dev/null
                sed -i 's/#42a5f5/#9C27B0/g' "$file" 2>/dev/null
                sed -i 's/#4fc3f7/#FF9800/g' "$file" 2>/dev/null
            done
            ;;
    esac
    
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
    echo "Theme: Yoractyl"
    case $color in
        1) echo "Warna: Biru" ;;
        2) echo "Warna: Hijau" ;;
        3) echo "Warna: Merah" ;;
        4) echo "Warna: Kuning" ;;
        5) echo "Warna: Purple" ;;
        6) echo "Warna: Pink" ;;
        7) echo "Warna: Orange" ;;
        8) echo "Warna: Galaxy" ;;
    esac
    echo "Backup: $BACKUP_DIR"
    echo "============================================================="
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
            select_color
            install_theme $COLOR_CHOICE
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
