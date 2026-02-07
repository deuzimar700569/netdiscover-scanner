#!/bin/bash

# ============================================
# Script Avançado de Varredura ARP com Netdiscover
# Kali Linux - Detecção Completa de Dispositivos
# ============================================

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
ORANGE='\033[0;33m'
WHITE='\033[1;37m'
NC='\033[0m' # No Color

# Variáveis globais
declare -a INTERFACES_ARRAY
SELECTED_INTERFACE=""
SCAN_RESULTS_FILE="/tmp/netdiscover_scan_$(date +%s).txt"
DEVICE_DB="device_signatures.csv"

# Função para mostrar banner
show_banner() {
    clear
    echo -e "${PURPLE}"
    echo "############################################################"
    echo "#                                                          #"
    echo "#  ███╗   ██╗███████╗████████╗██████╗ ██╗███████╗         #"
    echo "#  ████╗  ██║██╔════╝╚══██╔══╝██╔══██╗██║██╔════╝         #"
    echo "#  ██╔██╗ ██║█████╗     ██║   ██████╔╝██║███████╗         #"
    echo "#  ██║╚██╗██║██╔══╝     ██║   ██╔═══╝ ██║╚════██║         #"
    echo "#  ██║ ╚████║███████╗   ██║   ██║     ██║███████║         #"
    echo "#  ╚═╝  ╚═══╝╚══════╝   ╚═╝   ╚═╝     ╚═╝╚══════╝         #"
    echo "#                                                          #"
    echo "#               NETDISCOVER SCANNER - KALI LINUX           #"
    echo "#                                                          #"
    echo "############################################################"
    echo -e "${NC}"
    echo -e "${CYAN}      Detecção Avançada de Dispositivos na Rede      ${NC}"
    echo -e "${CYAN}  Celulares • TVs Smart • Câmeras WiFi • IoT • Mais  ${NC}"
    echo ""
}

# Função para inicializar banco de dados
init_device_db() {
    if [ ! -f "$DEVICE_DB" ]; then
        echo -e "${YELLOW}[*] Criando banco de dados de dispositivos...${NC}"
        
        # Criar banco de dados básico
        cat > "$DEVICE_DB" << 'EOF'
MAC_PREFIX,VENDOR,DEVICE_TYPE,COMMON_NAME
00:0C:29,VMware,Virtualization,VMware Virtual Machine
00:50:56,VMware,Virtualization,VMware ESXi/vSphere
00:1C:42,Parallels,Virtualization,Parallels Desktop
08:00:27,Oracle,Virtualization,VirtualBox
00:16:3E,Xen,Virtualization,Xen Virtual Machine
00:14:38,Dell,Computer,Dell Computer
00:18:F3,Dell,Computer,Dell Laptop
00:1D:09,Dell,Server,Dell Server
00:21:9B,HP,Computer,HP Computer
00:23:24,HP,Printer,HP Printer
00:26:AB,Apple,Computer,Apple Mac
00:25:00,Apple,Mobile,Apple iPhone
00:0A:95,Apple,Computer,Apple Mac
00:1B:63,Cisco,Router,Linksys Router
00:24:B2,Cisco,Network,Cisco Device
00:13:10,NETGEAR,Router,NETGEAR Router
00:1B:2F,NETGEAR,Network,NETGEAR Switch
00:1E:68,Samsung,Mobile,Samsung Phone
00:26:37,Samsung,TV,Samsung Smart TV
00:19:C6,Raspberry Pi,IoT,Raspberry Pi
B8:27:EB,Raspberry Pi,IoT,Raspberry Pi
DC:A6:32,Raspberry Pi,IoT,Raspberry Pi 4
00:23:4D,TP-LINK,Router,TP-LINK Router
00:1E:40,Sony,Games,PlayStation
00:1D:D9,Microsoft,Games,Xbox
00:1F:9F,Microsoft,Computer,Microsoft Surface
00:50:F2,Microsoft,Network,Microsoft Hyper-V
00:1A:11,Google,Network,Google WiFi
00:26:BB,Google,Media,Chromecast
A4:77:33,Google,Media,Google Home
00:1E:06,Amazon,Media,Amazon Fire TV
00:1C:C3,Apple,Mobile,iPad
00:1F:5B,Apple,Mobile,iPod
00:17:F2,Apple,Computer,iMac
00:18:01,D-Link,Router,D-Link Router
00:1C:FA,ASUS,Computer,ASUS Laptop
00:1A:92,Huawei,Mobile,Huawei Phone
00:1C:DF,Lenovo,Computer,Lenovo Laptop
00:1C:25,Lenovo,Computer,Lenovo Desktop
00:21:5A,LG,TV,LG Smart TV
00:1C:62,LG,Mobile,LG Phone
00:1F:6B,Sony,Mobile,Sony Xperia
00:1E:45,Sony,TV,Sony Bravia TV
00:13:D4,Nokia,Mobile,Nokia Phone
00:1D:3B,ZTE,Mobile,ZTE Phone
00:1A:79,Xiaomi,Mobile,Xiaomi Phone
00:9A:CD,Xiaomi,Mobile,Xiaomi Redmi
00:1E:EC,Xiaomi,TV,Xiaomi Mi Box
00:1B:AF,Xiaomi,IoT,Xiaomi Smart Home
00:1D:89,OnePlus,Mobile,OnePlus Phone
00:1C:0B,Vivo,Mobile,Vivo Phone
00:1D:8A,Oppo,Mobile,Oppo Phone
00:1E:A5,Realme,Mobile,Realme Phone
00:1B:69,Sharp,TV,Sharp Smart TV
00:1E:9B,Panasonic,TV,Panasonic Smart TV
00:1B:EB,Philips,TV,Philips Smart TV
00:1C:F5,Philips,IoT,Philips Hue
00:1C:9D,Acer,Computer,Acer Laptop
00:1B:24,MSI,Computer,MSI Laptop
00:18:DD,Ubiquiti,Network,Ubiquiti Access Point
00:1B:92,Synology,Nas,Synology DiskStation
00:1C:65,QNAP,Nas,QNAP Turbo NAS
00:1B:46,WD,Storage,WD My Cloud
00:1E:CB,Apple,Mobile,Apple Watch
00:1F:E2,Apple,TV,Apple TV
00:1D:0B,Samsung,Tablet,Galaxy Tab
00:1C:3A,Samsung,Computer,Samsung Laptop
00:1D:9A,Google,Mobile,Google Nexus
00:1D:2E,Amazon,Tablet,Fire Tablet
00:1C:9A,Amazon,IoT,Echo Dot
00:1D:6B,Microsoft,Mobile,Surface Duo
00:1C:F2,Microsoft,Games,Xbox One
00:1D:3D,Sony,Tablet,Sony Tablet
00:1C:47,Roku,Media,Roku Ultra
00:1D:8C,Philips,IoT,Philips Hue Bridge
00:1F:6C,TP-Link,IoT,TP-Link Kasa
00:1E:C5,D-Link,Camera,D-Link Camera
00:1F:30,Hikvision,Camera,Hikvision Camera
00:1C:51,Hikvision,Security,Hikvision NVR
00:1E:1A,Dahua,Camera,Dahua Camera
00:1D:33,Axis,Camera,Axis Camera
00:1C:B0,Bosch,Camera,Bosch Camera
00:1F:17,Nest,IoT,Nest Thermostat
00:1C:34,Nest,Camera,Nest Camera
00:1A:E5,Ring,Camera,Ring Doorbell
00:1C:73,Arlo,Camera,Arlo Camera
00:1B:87,Eufy,Camera,Eufy Camera
00:0A:95,Arlo,Camera,Arlo Pro 4
00:0E:D9,Ring,Camera,Ring Stick Up Cam
00:12:1D,Nest,Camera,Nest Cam Indoor
00:15:40,Eufy,Camera,EufyCam 2C
00:19:84,Wyze,Camera,Wyze Cam v3
00:1C:B7,Blink,Camera,Blink Mini
00:1F:EA,Tapo,Camera,Tapo C200
00:23:2E,Hikvision,Camera,Hikvision DS-2CD
00:26:51,Dahua,Camera,Dahua IPC-HDW
00:29:84,Reolink,Camera,Reolink Argus 3
00:2C:B7,Amcrest,Camera,Amcrest IP4M
00:2E:D9,Lorex,Camera,Lorex 4K NVR Kit
00:30:FB,Swann,Camera,Swann Security
00:34:3F,YI,Camera,YI Home Camera
00:38:73,Nooie,Camera,Nooie Cam 360
00:3C:B7,Wansview,Camera,Wansview Q5
00:3F:EA,Merkury,Camera,Merkury Smart Cam
00:0B:45,Samsung,TV,Samsung QLED TV
00:11:AB,LG,TV,LG OLED TV
00:15:EF,Sony,TV,Sony Bravia TV
00:18:1C,Panasonic,TV,Panasonic Smart TV
00:1B:4F,Philips,TV,Philips OLED TV
00:1E:72,TCL,TV,TCL QLED TV
00:21:A5,Hisense,TV,Hisense ULED TV
00:24:D8,Xiaomi,TV,Xiaomi TV
00:27:0B,Sharp,TV,Sharp Aquos TV
00:2A:3E,Toshiba,TV,Toshiba Smart TV
00:2D:61,Vizio,TV,Vizio Smart TV
00:31:A5,Element,TV,Element Roku TV
EOF
        echo -e "${GREEN}[+] Banco de dados criado: $DEVICE_DB${NC}"
    fi
}

# Função para identificar fabricante
identify_vendor() {
    local mac_prefix=$(echo "$1" | cut -d: -f1-3 | tr '[:lower:]' '[:upper:]')
    
    # Verificar no banco de dados
    local vendor_info=$(grep -i "^$mac_prefix," "$DEVICE_DB" 2>/dev/null | head -1)
    
    if [ -n "$vendor_info" ]; then
        echo "$vendor_info"
    else
        echo "$mac_prefix,Desconhecido,Desconhecido,Dispositivo Desconhecido"
    fi
}

# Função para detectar OS via TTL
detect_os() {
    local ip="$1"
    local ttl=""
    
    if ping -c 1 -W 1 "$ip" &> /dev/null; then
        ttl=$(ping -c 1 -W 1 "$ip" 2>/dev/null | grep -o "ttl=[0-9]*" | cut -d= -f2)
    fi
    
    if [ -n "$ttl" ]; then
        if [ $ttl -le 64 ]; then
            echo "Linux/Unix/Android"
        elif [ $ttl -le 128 ]; then
            echo "Windows"
        else
            echo "Dispositivo de Rede"
        fi
    else
        echo "Sem resposta"
    fi
}

# Função para scan de portas rápido
scan_ports() {
    local ip="$1"
    local ports="21 22 23 25 53 80 110 135 139 143 443 445 554 8080 8443 3389 5900 62078 8008 8060"
    local open_ports=""
    
    for port in $ports; do
        timeout 0.5 bash -c "echo > /dev/tcp/$ip/$port" 2>/dev/null && open_ports+="$port, "
    done
    
    if [ -n "$open_ports" ]; then
        echo "${open_ports%, }"
    else
        echo "Nenhuma"
    fi
}

# Função para analisar dispositivo
analyze_device() {
    local ip="$1"
    local mac="$2"
    local vendor_info="$3"
    
    clear
    echo -e "${PURPLE}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}           ANÁLISE DO DISPOSITIVO${NC}"
    echo -e "${PURPLE}═══════════════════════════════════════════════════════════════${NC}"
    echo ""
    
    local vendor=$(echo "$vendor_info" | cut -d',' -f2)
    local device_type=$(echo "$vendor_info" | cut -d',' -f3)
    local device_name=$(echo "$vendor_info" | cut -d',' -f4)
    
    echo -e "${YELLOW}[*] Informações Básicas:${NC}"
    echo -e "  ${CYAN}• IP:${NC} $ip"
    echo -e "  ${CYAN}• MAC:${NC} $mac"
    echo -e "  ${CYAN}• Fabricante:${NC} $vendor"
    echo -e "  ${CYAN}• Tipo:${NC} $device_type"
    echo -e "  ${CYAN}• Nome:${NC} $device_name"
    
    echo ""
    echo -e "${YELLOW}[*] Detecção de Sistema:${NC}"
    local os_detected=$(detect_os "$ip")
    echo -e "  ${CYAN}• Sistema Detectado:${NC} $os_detected"
    
    echo ""
    echo -e "${YELLOW}[*] Verificação de Portas:${NC}"
    local open_ports=$(scan_ports "$ip")
    echo -e "  ${CYAN}• Portas Abertas:${NC} $open_ports"
    
    echo ""
    echo -e "${YELLOW}[*] Status:${NC}"
    if ping -c 1 -W 1 "$ip" &> /dev/null; then
        echo -e "  ${GREEN}• Online${NC}"
    else
        echo -e "  ${RED}• Offline${NC}"
    fi
    
    echo ""
    echo -e "${PURPLE}═══════════════════════════════════════════════════════════════${NC}"
}

# Função para detectar interfaces
detect_interfaces() {
    INTERFACES_ARRAY=()
    
    echo -e "${YELLOW}[*] Interfaces disponíveis:${NC}"
    echo ""
    
    local index=1
    while IFS= read -r line; do
        local iface=$(echo "$line" | awk -F': ' '{print $2}')
        if [[ ! "$iface" =~ ^lo$ ]] && [[ -n "$iface" ]]; then
            INTERFACES_ARRAY+=("$iface")
            
            if ip link show "$iface" | grep -q "state UP"; then
                local status="${GREEN}✓ ATIVA${NC}"
                local ip_info=$(ip -o -4 addr show dev "$iface" 2>/dev/null | awk '{print $4}' | head -1)
                if [ -n "$ip_info" ]; then
                    ip_info=" - IP: $ip_info"
                fi
            else
                local status="${RED}✗ INATIVA${NC}"
                local ip_info=""
            fi
            
            printf "${YELLOW}%2d.${NC} ${CYAN}%-10s${NC} %-20s %s\n" "$index" "$iface" "$status" "$ip_info"
            ((index++))
        fi
    done < <(ip -o link show | grep -v "lo:")
    
    echo ""
}

# Função para selecionar interface
select_interface() {
    clear
    echo -e "${PURPLE}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}            SELEÇÃO DE INTERFACE${NC}"
    echo -e "${PURPLE}═══════════════════════════════════════════════════════════════${NC}"
    echo ""
    
    detect_interfaces
    
    if [ ${#INTERFACES_ARRAY[@]} -eq 0 ]; then
        echo -e "${RED}[!] Nenhuma interface encontrada${NC}"
        return 1
    fi
    
    echo -e "${CYAN}Digite o número da interface:${NC}"
    read -p "> " choice
    
    if [[ "$choice" =~ ^[0-9]+$ ]] && [ "$choice" -ge 1 ] && [ "$choice" -le ${#INTERFACES_ARRAY[@]} ]; then
        SELECTED_INTERFACE="${INTERFACES_ARRAY[$((choice-1))]}"
        echo -e "${GREEN}[+] Interface selecionada: $SELECTED_INTERFACE${NC}"
        
        # Ativar interface se necessário
        if ! ip link show "$SELECTED_INTERFACE" | grep -q "state UP"; then
            echo -e "${YELLOW}[!] Interface inativa. Ativando...${NC}"
            sudo ip link set "$SELECTED_INTERFACE" up
        fi
        
        return 0
    else
        echo -e "${RED}[!] Seleção inválida${NC}"
        return 1
    fi
}

# Função para scan avançado
advanced_scan() {
    clear
    echo -e "${PURPLE}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}            SCAN AVANÇADO${NC}"
    echo -e "${PURPLE}═══════════════════════════════════════════════════════════════${NC}"
    echo ""
    
    if [ -z "$SELECTED_INTERFACE" ]; then
        echo -e "${YELLOW}[!] Nenhuma interface selecionada${NC}"
        if ! select_interface; then
            echo -e "${RED}[!] Scan cancelado${NC}"
            pause_screen
            return
        fi
    fi
    
    # Obter rede
    local network_range=""
    local interface_ip=$(ip -o -4 addr show dev $SELECTED_INTERFACE 2>/dev/null | awk '{print $4}' | cut -d'/' -f1)
    
    if [ -n "$interface_ip" ]; then
        local network_base=$(echo $interface_ip | cut -d'.' -f1-3)
        network_range="$network_base.0/24"
        echo -e "${CYAN}[*] Rede detectada: $network_range${NC}"
    else
        read -p "Digite o range da rede (ex: 192.168.1.0/24): " network_range
        if [ -z "$network_range" ]; then
            network_range="192.168.1.0/24"
        fi
    fi
    
    echo ""
    echo -e "${YELLOW}[*] Executando scan...${NC}"
    echo ""
    
    # Executar netdiscover
    sudo netdiscover -i $SELECTED_INTERFACE -r $network_range -P > "$SCAN_RESULTS_FILE" 2>&1
    
    # Processar resultados
    process_results
}

# Função para processar resultados
process_results() {
    declare -A DEVICES
    local device_count=0
    
    # Extrair dispositivos
    while IFS= read -r line; do
        if [[ "$line" =~ ([0-9]+\.[0-9]+\.[0-9]+\.[0-9]+).*([0-9A-Fa-f:]{17}) ]]; then
            local ip="${BASH_REMATCH[1]}"
            local mac="${BASH_REMATCH[2]}"
            
            if [ -n "$ip" ] && [ -n "$mac" ]; then
                DEVICES["$ip"]="$mac"
                ((device_count++))
            fi
        fi
    done < "$SCAN_RESULTS_FILE"
    
    if [ $device_count -eq 0 ]; then
        echo -e "${RED}[!] Nenhum dispositivo encontrado${NC}"
        pause_screen
        return
    fi
    
    echo -e "${GREEN}[+] Encontrados $device_count dispositivos${NC}"
    echo ""
    
    # Mostrar lista
    local index=1
    for ip in "${!DEVICES[@]}"; do
        local mac="${DEVICES[$ip]}"
        local vendor_info=$(identify_vendor "$mac")
        local vendor=$(echo "$vendor_info" | cut -d',' -f2)
        local name=$(echo "$vendor_info" | cut -d',' -f4)
        
        printf "${YELLOW}%2d.${NC} ${GREEN}%-15s${NC} - ${CYAN}%-20s${NC} (${WHITE}%s${NC})\n" "$index" "$ip" "$name" "$vendor"
        ((index++))
    done
    
    echo ""
    echo -e "${WHITE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    
    # Menu de opções
    echo -e "${CYAN}Opções:${NC}"
    echo "1. Analisar dispositivo"
    echo "2. Exportar resultados"
    echo "3. Novo scan"
    echo "4. Voltar"
    echo ""
    
    read -p "Escolha: " choice
    
    case $choice in
        1)
            read -p "Digite o número do dispositivo: " dev_num
            if [[ "$dev_num" =~ ^[0-9]+$ ]] && [ "$dev_num" -ge 1 ] && [ "$dev_num" -le $device_count ]; then
                local ip=$(echo "${!DEVICES[@]}" | tr ' ' '\n' | sed -n "${dev_num}p")
                local mac="${DEVICES[$ip]}"
                local vendor_info=$(identify_vendor "$mac")
                
                analyze_device "$ip" "$mac" "$vendor_info"
                pause_screen
            else
                echo -e "${RED}[!] Número inválido${NC}"
                sleep 1
            fi
            process_results
            ;;
        2)
            export_results
            ;;
        3)
            advanced_scan
            ;;
        4)
            return
            ;;
        *)
            echo -e "${RED}[!] Opção inválida${NC}"
            sleep 1
            process_results
            ;;
    esac
}

# Função para exportar resultados
export_results() {
    clear
    echo -e "${PURPLE}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}            EXPORTAR RESULTADOS${NC}"
    echo -e "${PURPLE}═══════════════════════════════════════════════════════════════${NC}"
    echo ""
    
    local timestamp=$(date +%Y%m%d_%H%M%S)
    local csv_file="scan_$timestamp.csv"
    
    echo -e "${YELLOW}[*] Exportando para: $csv_file${NC}"
    
    # Cabeçalho CSV
    echo "IP Address,MAC Address,Vendor,Device Type,Device Name,Status" > "$csv_file"
    
    # Processar resultados
    while IFS= read -r line; do
        if [[ "$line" =~ ([0-9]+\.[0-9]+\.[0-9]+\.[0-9]+).*([0-9A-Fa-f:]{17}) ]]; then
            local ip="${BASH_REMATCH[1]}"
            local mac="${BASH_REMATCH[2]}"
            
            if [ -n "$ip" ] && [ -n "$mac" ]; then
                local vendor_info=$(identify_vendor "$mac")
                local vendor=$(echo "$vendor_info" | cut -d',' -f2)
                local device_type=$(echo "$vendor_info" | cut -d',' -f3)
                local device_name=$(echo "$vendor_info" | cut -d',' -f4)
                
                # Verificar status
                local status="Offline"
                if ping -c 1 -W 1 "$ip" &> /dev/null; then
                    status="Online"
                fi
                
                echo "\"$ip\",\"$mac\",\"$vendor\",\"$device_type\",\"$device_name\",\"$status\"" >> "$csv_file"
            fi
        fi
    done < "$SCAN_RESULTS_FILE"
    
    echo -e "${GREEN}[+] Exportação concluída${NC}"
    echo -e "${CYAN}[*] Arquivo: $csv_file${NC}"
    
    pause_screen
}

# Função para scan rápido
quick_scan() {
    clear
    echo -e "${PURPLE}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}            SCAN RÁPIDO${NC}"
    echo -e "${PURPLE}═══════════════════════════════════════════════════════════════${NC}"
    echo ""
    
    if [ -z "$SELECTED_INTERFACE" ]; then
        if ! select_interface; then
            echo -e "${RED}[!] Scan cancelado${NC}"
            pause_screen
            return
        fi
    fi
    
    echo -e "${CYAN}[*] Executando scan rápido em $SELECTED_INTERFACE...${NC}"
    echo ""
    
    sudo netdiscover -i $SELECTED_INTERFACE -P
    
    pause_screen
}

# Função para monitoramento
realtime_monitor() {
    clear
    echo -e "${PURPLE}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}            MONITORAMENTO EM TEMPO REAL${NC}"
    echo -e "${PURPLE}═══════════════════════════════════════════════════════════════${NC}"
    echo ""
    
    if [ -z "$SELECTED_INTERFACE" ]; then
        if ! select_interface; then
            echo -e "${RED}[!] Monitoramento cancelado${NC}"
            pause_screen
            return
        fi
    fi
    
    echo -e "${CYAN}[*] Monitorando $SELECTED_INTERFACE...${NC}"
    echo -e "${YELLOW}[*] Pressione Ctrl+C para parar${NC}"
    echo ""
    
    sudo netdiscover -i $SELECTED_INTERFACE -p
    
    pause_screen
}

# Função para analisar dispositivo específico
analyze_specific() {
    clear
    echo -e "${PURPLE}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}            ANÁLISE DE DISPOSITIVO${NC}"
    echo -e "${PURPLE}═══════════════════════════════════════════════════════════════${NC}"
    echo ""
    
    read -p "Digite o endereço IP: " ip_address
    
    if [ -z "$ip_address" ]; then
        echo -e "${RED}[!] IP não informado${NC}"
        pause_screen
        return
    fi
    
    # Tentar obter MAC via ARP
    local mac_address=$(arp -n "$ip_address" 2>/dev/null | grep -o -E '([0-9A-Fa-f]{2}[:-]){5}([0-9A-Fa-f]{2})' | head -1)
    
    if [ -z "$mac_address" ]; then
        echo -e "${YELLOW}[*] Tentando descobrir MAC...${NC}"
        ping -c 1 -W 1 "$ip_address" &> /dev/null
        sleep 1
        mac_address=$(arp -n "$ip_address" 2>/dev/null | grep -o -E '([0-9A-Fa-f]{2}[:-]){5}([0-9A-Fa-f]{2})' | head -1)
        
        if [ -z "$mac_address" ]; then
            mac_address="00:00:00:00:00:00"
            echo -e "${YELLOW}[!] MAC não encontrado${NC}"
        fi
    fi
    
    local vendor_info=$(identify_vendor "$mac_address")
    analyze_device "$ip_address" "$mac_address" "$vendor_info"
    
    pause_screen
}

# Função para gerenciar banco de dados
manage_db() {
    clear
    echo -e "${PURPLE}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}            GERENCIAR BANCO DE DADOS${NC}"
    echo -e "${PURPLE}═══════════════════════════════════════════════════════════════${NC}"
    echo ""
    
    if [ ! -f "$DEVICE_DB" ]; then
        echo -e "${RED}[!] Banco de dados não encontrado${NC}"
        pause_screen
        return
    fi
    
    echo -e "${CYAN}[*] Banco de dados: $DEVICE_DB${NC}"
    echo -e "${CYAN}[*] Registros: $(wc -l < "$DEVICE_DB")${NC}"
    echo ""
    
    echo "1. Visualizar banco"
    echo "2. Adicionar dispositivo"
    echo "3. Buscar dispositivo"
    echo "4. Voltar"
    echo ""
    
    read -p "Escolha: " choice
    
    case $choice in
        1)
            echo ""
            echo "════════════════════════════════════════════════════════════════"
            column -t -s',' "$DEVICE_DB" 2>/dev/null || cat "$DEVICE_DB"
            echo "════════════════════════════════════════════════════════════════"
            pause_screen
            manage_db
            ;;
        2)
            echo ""
            echo -e "${YELLOW}[*] Adicionar novo dispositivo:${NC}"
            read -p "Prefixo MAC (ex: 00:11:22): " mac_prefix
            read -p "Fabricante: " vendor
            read -p "Tipo: " device_type
            read -p "Nome: " device_name
            
            if [ -n "$mac_prefix" ] && [ -n "$vendor" ]; then
                echo "$mac_prefix,$vendor,$device_type,$device_name" >> "$DEVICE_DB"
                echo -e "${GREEN}[+] Dispositivo adicionado${NC}"
            else
                echo -e "${RED}[!] Campos obrigatórios não preenchidos${NC}"
            fi
            pause_screen
            manage_db
            ;;
        3)
            echo ""
            echo -e "${YELLOW}[*] Buscar dispositivo:${NC}"
            read -p "Digite termo de busca: " search_term
            echo ""
            echo "════════════════════════════════════════════════════════════════"
            grep -i "$search_term" "$DEVICE_DB" 2>/dev/null | column -t -s','
            echo "════════════════════════════════════════════════════════════════"
            pause_screen
            manage_db
            ;;
        4)
            return
            ;;
        *)
            echo -e "${RED}[!] Opção inválida${NC}"
            sleep 1
            manage_db
            ;;
    esac
}

# Função para informações do sistema
system_info() {
    clear
    echo -e "${PURPLE}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}            INFORMAÇÕES DO SISTEMA${NC}"
    echo -e "${PURPLE}═══════════════════════════════════════════════════════════════${NC}"
    echo ""
    
    echo -e "${YELLOW}[*] Informações Gerais:${NC}"
    echo -e "  ${CYAN}• Hostname:${NC} $(hostname)"
    echo -e "  ${CYAN}• Usuário:${NC} $(whoami)"
    echo -e "  ${CYAN}• Sistema:${NC} $(uname -s) $(uname -r)"
    echo ""
    
    echo -e "${YELLOW}[*] Interfaces de Rede:${NC}"
    ip -o link show | while read line; do
        iface=$(echo $line | awk '{print $2}' | sed 's/://')
        if [[ "$iface" != "lo" ]]; then
            state=$(echo $line | grep -o "state [A-Z]*" | cut -d' ' -f2)
            mac=$(echo $line | grep -o "link/ether [^ ]*" | cut -d' ' -f2)
            
            if [ "$state" = "UP" ]; then
                echo -e "  ${GREEN}• $iface:${NC} $state - $mac"
            else
                echo -e "  ${RED}• $iface:${NC} $state - $mac"
            fi
        fi
    done
    
    echo ""
    echo -e "${YELLOW}[*] Dependências:${NC}"
    if command -v netdiscover &> /dev/null; then
        echo -e "  ${GREEN}✓ Netdiscover:${NC} Instalado"
    else
        echo -e "  ${RED}✗ Netdiscover:${NC} Não instalado"
    fi
    
    if [ -f "$DEVICE_DB" ]; then
        echo -e "  ${GREEN}✓ Banco de dados:${NC} $DEVICE_DB"
    else
        echo -e "  ${RED}✗ Banco de dados:${NC} Não encontrado"
    fi
    
    echo ""
    pause_screen
}

# Função para pausa
pause_screen() {
    echo ""
    echo -e "${YELLOW}═══════════════════════════════════════════════════════════════${NC}"
    read -p "Pressione Enter para continuar..."
}

# Menu principal
main_menu() {
    while true; do
        show_banner
        
        # Mostrar interface atual
        echo -e "${PURPLE}═══════════════════════════════════════════════════════════════${NC}"
        if [ -n "$SELECTED_INTERFACE" ]; then
            echo -e "${GREEN}📡 Interface: $SELECTED_INTERFACE${NC}"
            
            # Mostrar IP
            local ip_info=$(ip -o -4 addr show dev $SELECTED_INTERFACE 2>/dev/null | awk '{print $4}' | head -1)
            if [ -n "$ip_info" ]; then
                echo -e "${CYAN}   IP: $ip_info${NC}"
            fi
        else
            echo -e "${YELLOW}⚠️  Nenhuma interface selecionada${NC}"
        fi
        echo -e "${PURPLE}═══════════════════════════════════════════════════════════════${NC}"
        echo ""
        
        # Menu
        echo -e "${GREEN}MENU PRINCIPAL${NC}"
        echo ""
        echo "1. Scan Avançado"
        echo "2. Scan Rápido"
        echo "3. Monitoramento em Tempo Real"
        echo "4. Selecionar Interface"
        echo "5. Analisar Dispositivo Específico"
        echo "6. Gerenciar Banco de Dados"
        echo "7. Informações do Sistema"
        echo "8. Exportar Resultados"
        echo "9. Sair"
        echo ""
        
        read -p "Escolha: " choice
        
        case $choice in
            1)
                advanced_scan
                ;;
            2)
                quick_scan
                ;;
            3)
                realtime_monitor
                ;;
            4)
                select_interface
                pause_screen
                ;;
            5)
                analyze_specific
                ;;
            6)
                manage_db
                ;;
            7)
                system_info
                ;;
            8)
                if [ -f "$SCAN_RESULTS_FILE" ] && [ -s "$SCAN_RESULTS_FILE" ]; then
                    export_results
                else
                    echo -e "${YELLOW}[!] Execute um scan primeiro${NC}"
                    sleep 1
                fi
                ;;
            9)
                echo ""
                echo -e "${CYAN}[*] Saindo...${NC}"
                exit 0
                ;;
            *)
                echo -e "${RED}[!] Opção inválida${NC}"
                sleep 1
                ;;
        esac
    done
}

# Inicialização
init() {
    clear
    show_banner
    
    echo -e "${YELLOW}[*] Inicializando...${NC}"
    
    # Verificar se é root
    if [ "$EUID" -ne 0 ]; then 
        echo -e "${YELLOW}[!] Execute com sudo para melhor desempenho${NC}"
    fi
    
    # Inicializar banco de dados
    init_device_db
    
    # Tentar detectar interface automaticamente
    local default_iface=$(ip route | grep default | awk '{print $5}' | head -1)
    if [ -n "$default_iface" ]; then
        SELECTED_INTERFACE="$default_iface"
        echo -e "${GREEN}[+] Interface detectada: $SELECTED_INTERFACE${NC}"
    fi
    
    echo -e "${GREEN}[+] Pronto para usar!${NC}"
    sleep 1
}

# Iniciar programa
init
main_menu
