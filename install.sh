#!/bin/bash

# Función para detectar sistema
detectar_sistema() {
    local sistema="desconocido"
    local gestor_paquetes=""
    
    # Detectar Void Linux primero (tiene su propio archivo)
    if [ -f /etc/os-release ]; then
        source /etc/os-release
        case $ID in
            debian|ubuntu|linuxmint|pop|kali|raspbian)
                sistema="debian"
                gestor_paquetes="apt"
                ;;
            fedora|centos|rhel|rocky|almalinux|amzn)
                sistema="rhel"
                if command -v dnf &> /dev/null; then
                    gestor_paquetes="dnf"
                else
                    gestor_paquetes="yum"
                fi
                ;;
            arch|manjaro)
                sistema="arch"
                gestor_paquetes="pacman"
                ;;
            opensuse*|suse)
                sistema="suse"
                gestor_paquetes="zypper"
                ;;
            void)
                sistema="void"
                gestor_paquetes="xbps"
                ;;
            *)
                sistema="desconocido"
                ;;
        esac
    fi
    
    # Detección adicional para Void Linux (por si acaso)
    if [ -f /etc/void-release ] && command -v xbps-install &> /dev/null; then
        sistema="void"
        gestor_paquetes="xbps"
    fi
    
    # Verificar si el gestor de paquetes existe
    if command -v "$gestor_paquetes" &> /dev/null; then
        echo "$sistema:$gestor_paquetes"
    else
        # Fallback: buscar gestores comunes
        if command -v apt &> /dev/null; then
            echo "debian:apt"
        elif command -v dnf &> /dev/null; then
            echo "rhel:dnf"
        elif command -v yum &> /dev/null; then
            echo "rhel:yum"
        elif command -v pacman &> /dev/null; then
            echo "arch:pacman"
        elif command -v zypper &> /dev/null; then
            echo "suse:zypper"
        elif command -v xbps-install &> /dev/null; then
            echo "void:xbps"
        else
            echo "desconocido:desconocido"
        fi
    fi
}

# Función para instalar paquetes
instalar_paquetes() {
    # Paquetes con nombres específicos para cada distribución
    case $gestor in
        apt)
            local paquetes=("polybar" "feh" "net-tools" "brightnessctl" "picom" "alacritty" "thunar" "yad" "wget" "unzip")
            sudo apt update
            sudo apt install -y "${paquetes[@]}"
            ;;
        dnf|yum)
            local paquetes=("polybar" "feh" "net-tools" "brightnessctl" "picom" "alacritty" "thunar" "yad" "wget" "unzip")
            sudo $gestor check-update
            sudo $gestor install -y "${paquetes[@]}"
            ;;
        pacman)
            local paquetes=("polybar" "feh" "net-tools" "brightnessctl" "picom" "alacritty" "thunar" "yad" "wget" "unzip")
            sudo pacman -Syu --noconfirm
            sudo pacman -S --noconfirm "${paquetes[@]}"
            ;;
        zypper)
            local paquetes=("polybar" "feh" "net-tools" "brightnessctl" "picom" "alacritty" "thunar" "yad" "wget" "unzip")
            sudo zypper refresh
            sudo zypper install -y "${paquetes[@]}"
            ;;
        xbps)
            # Void Linux - algunos paquetes pueden tener nombres diferentes
            local paquetes=("polybar" "feh" "net-tools" "brightnessctl" "picom" "alacritty" "thunar" "yad" "wget" "unzip")
            sudo xbps-install -Su
            sudo xbps-install -y "${paquetes[@]}"
            ;;
        *)
            echo "Gestor de paquetes no soportado: $gestor"
            exit 1
            ;;
    esac
}

# Función para descargar y instalar fuentes
instalar_fuentes() {
    local font_dir="/usr/share/fonts"
    
    # Crear directorios para fuentes
    sudo mkdir -p "$font_dir/GeistMono/"
    sudo mkdir -p "$font_dir/UbuntuMono/"
    
    # Descargar e instalar GeistMono
    echo "Instalando GeistMono..."
    sudo wget -P "$font_dir/GeistMono/" https://github.com/ryanoasis/nerd-fonts/releases/download/v3.4.0/GeistMono.zip
    sudo unzip -o "$font_dir/GeistMono/GeistMono.zip" -d "$font_dir/GeistMono/"
    sudo rm "$font_dir/GeistMono/GeistMono.zip"
    
    # Descargar e instalar UbuntuMono
    echo "Instalando UbuntuMono..."
    sudo wget -P "$font_dir/UbuntuMono/" https://github.com/ryanoasis/nerd-fonts/releases/download/v3.4.0/UbuntuMono.zip
    sudo unzip -o "$font_dir/UbuntuMono/UbuntuMono.zip" -d "$font_dir/UbuntuMono/"
    sudo rm "$font_dir/UbuntuMono/UbuntuMono.zip"
    
    # Actualizar caché de fuentes
    if command -v fc-cache &> /dev/null; then
        sudo fc-cache -fv
    fi
}

# Función para copiar configuraciones
copiar_configuraciones() {
    local user_home="$HOME"
    local config_dir="config"
    
    # Verificar que el directorio config existe
    if [ ! -d "$config_dir" ]; then
        echo "Error: No se encuentra el directorio 'config'"
        exit 1
    fi
    
    # Crear directorios de configuración si no existen
    mkdir -p "$user_home/.config/i3"
    mkdir -p "$user_home/.config/polybar"
    mkdir -p "$user_home/.config/picom"
    mkdir -p "$user_home/.config/scripts"
    mkdir -p "$user_home/.config/alacritty"
    
    # Copiar configuraciones
    echo "Copiando configuraciones..."
    cp -r "$config_dir/i3/"* "$user_home/.config/i3/"
    cp -r "$config_dir/polybar/"* "$user_home/.config/polybar/"
    cp -r "$config_dir/picom/"* "$user_home/.config/picom/"
    cp -r "$config_dir/scripts/"* "$user_home/.config/scripts/"
    cp -r "$config_dir/alacritty/"* "$user_home/.config/alacritty/"
    
    # Dar permisos de ejecución a los scripts
    local scripts=(
        "$user_home/.config/scripts/get_brightness.sh"
        "$user_home/.config/scripts/launch.sh"
        "$user_home/.config/scripts/popup_calendar.sh"
        "$user_home/.config/scripts/adjust_brightness.sh"
        "$user_home/.config/scripts/mute.sh"
    )
    
    for script in "${scripts[@]}"; do
        if [ -f "$script" ]; then
            chmod +x "$script"
            echo "Permisos de ejecución dados a: $script"
        else
            echo "Advertencia: No se encontró $script"
        fi
    done
}

# Función principal
main() {
    echo "=== Script de instalación de dotfiles ==="
    
    # Detectar sistema
    info_sistema=$(detectar_sistema)
    sistema=$(echo "$info_sistema" | cut -d: -f1)
    gestor=$(echo "$info_sistema" | cut -d: -f2)
    
    echo "Sistema detectado: $sistema"
    echo "Gestor de paquetes: $gestor"
    
    if [ "$sistema" = "desconocido" ] || [ "$gestor" = "desconocido" ]; then
        echo "Error: No se pudo detectar el sistema o gestor de paquetes"
        exit 1
    fi
    
    # Instalar paquetes
    echo "Instalando paquetes..."
    instalar_paquetes
    
    # Instalar fuentes
    echo "Instalando fuentes..."
    instalar_fuentes
    
    # Copiar configuraciones
    echo "Copiando configuraciones..."
    copiar_configuraciones
    
    echo "=== Instalación completada ==="
    echo "Reinicia i3 con: Win+Shift+R o reinicia tu sesión"
}

# Ejecutar función principal
main "$@"