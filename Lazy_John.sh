#!/usr/bin/env bash
# ===============================================================================
#   LAZYJOHN XTREME APOCALYPSE EDITION v9.9.9-SILENT
#   By https://github.com/eDdGaR-hub ─ 2025
#   "Silencio absoluto... mientras los hashes gritan de terror"
# ===============================================================================

set -euo pipefail
IFS=$'\n\t'
shopt -s extglob nullglob globstar

# ============================= CONFIGURACIÓN =============================
VERSION="9.9.9-SILENT"
AUTHOR="eDdGaR-hub"
REPO="https://github.com/eDdGaR-hub/LazyJohn-Apocalypse"
SESSION="LazyJohn_Silent_$(date +%s%N)"
BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CACHE_DIR="$BASE_DIR/.cache"
LOG_DIR="$BASE_DIR/.logs"
POT_DIR="$BASE_DIR/.potfiles"
REPORT_DIR="$BASE_DIR/reports"

# Herramientas (auto-detect)
[[ -x "$BASE_DIR/john/run/john" ]] && JOHN="$BASE_DIR/john/run/john" || JOHN=$(which john 2>/dev/null || echo "")
HASHCAT=$(which hashcat 2>/dev/null || echo "")
PRINCE=$(which pp64.bin 2>/dev/null || which princeprocessor 2>/dev/null || echo "")

# Colores
R='\e[31m' G='\e[32m' Y='\e[33m' B='\e[34m' M='\e[35m' C='\e[36m' W='\e[97m' N='\e[0m' BOLD='\e[1m'

# Config externa opcional
[[ -f "$BASE_DIR/lazyjohn.conf" ]] && source "$BASE_DIR/lazyjohn.conf"

# ============================= HARDWARE DETECT =============================
detect_hardware() {
    local cpus=$(nproc)
    local ram_gb=$(free -m | awk '/^Mem:/{print int($2/1024)}')
    local gpus=$(lspci 2>/dev/null | grep -Ei "vga|3d" | wc -l)
    echo -e "${C}[+] Arsenal: ${W}${cpus} CPU cores | ${ram_gb} GB RAM | ${gpus} GPUs${N}"
}

# ============================= NOTIFICACIONES SILENCIOSAS =============================
notify() {
    local msg="$1"
    [[ -n "${TG_TOKEN:-}" && -n "${TG_CHAT:-}" ]] && curl -s -X POST "https://api.telegram.org/bot$TG_TOKEN/sendMessage" \
        -d chat_id="$TG_CHAT" -d text="LAZYJOHN SILENT
$msg" -d parse_mode="HTML" >/dev/null || true
    [[ -n "${DISCORD_WEBHOOK:-}" ]] && curl -s -H "Content-Type: application/json" -d "{\"content\":\"LAZYJOHN SILENT\n\`$msg\`\n||@everyone||\"}" "$DISCORD_WEBHOOK" >/dev/null || true
}

# ============================= MATRIX RAIN (opcional, desactivado por defecto) =============================
matrix_rain() { :; }  # Silencio total, ni siquiera el Matrix hace ruido ahora

# ============================= BANNER MINIMALISTA Y LETAL =============================
banner() {
    clear
    cat << "EOF"
    ╔══════════════════════════════════════════════════════════════════════════════╗
    ║                  LAZYJOHN XTREME APOCALYPSE v9.9.9-SILENT                 ║
    ║                          by https://github.com/eDdGaR-hub                   ║
    ║                    "No sound. Just broken hashes."                          ║
    ╚══════════════════════════════════════════════════════════════════════════════╝
EOF
    echo
}

# ============================= FASES DE ANIQUILACIÓN SILENCIOSA =============================
run_phase() {
    local n=$1 name=$2 cmd=$3
    echo -e "${M}[Fase $n/11]${W} $name${N}"
    notify "Fase $n iniciada → $name"
    eval "$cmd" 2>/dev/null || true
    local cracked=$(john "$TARGET" --show --format=all 2>/dev/null | wc -l)
    echo -e "${G}    → $cracked contraseñas recuperadas hasta ahora${N}"
}

attack() {
    local TARGET="$1"
    mkdir -p "$CACHE_DIR" "$LOG_DIR" "$REPORT_DIR" "$POT_DIR"

    run_phase 01 "Single Crack"                            "$JOHN '$TARGET' --single --fork=$(nproc)"
    run_phase 02 "Wordlist + All Rules"                    for wl in /usr/share/wordlists/* *.txt* *.gz 2>/dev/null; do [[ -f \$wl ]] && zcat -f \$wl 2>/dev/null | $JOHN '$TARGET' --stdin --rules=all --fork=$(nproc); done"
    run_phase 03 "PRINCE Processor"                        "[[ -n '$PRINCE' ]] && $PRINCE < /usr/share/wordlists/rockyou.txt 2>/dev/null | $JOHN '$TARGET' --stdin --fork=$(nproc)"
    run_phase 04 "Mask Attack Brutal"                      "for m in ?a?a?a?a?a?a?a?a ?l?l?l?l?l?l?d?d ?u?l?l?l?l?d?d?s ?d?d?d?d?d?d?d?d; do $JOHN '$TARGET' --mask=\$m --fork=$(nproc); done"
    run_phase 05 "Markov Ultra"                            "$JOHN '$TARGET' --markov --max-candidates=1500000000 --fork=$(nproc)"
    run_phase 06 "Hybrid Combinator"                       "$JOHN /usr/share/wordlists/rockyou.txt --rules --stdout 2>/dev/null | $JOHN '$TARGET' --stdin --rules"
    run_phase 07 "Hashcat GPU Assault (si existe)"         "[[ -n '$HASHCAT' ]] && $HASHCAT -m auto '$TARGET' -a 3 ?a?a?a?a?a?a?a?a -w 4 --force >/dev/null 2>&1 || true"
    run_phase 08 "Incremental Final"                       "$JOHN '$TARGET' --incremental --fork=$(nproc)"
    run_phase 09 "Restore & Resume"                        "$JOHN '$TARGET' --restore='$SESSION' 2>/dev/null || true"
    run_phase 10 "Potfile Merge Global"                    "cp ~/.john/john.pot '$POT_DIR/global_$(date +%F).pot' 2>/dev/null || true"
    run_phase 11 "Reporte Final"                           "john '$TARGET' --show --format=all > '$REPORT_DIR/FINAL_$(date +%F_%H%M%S).txt'"

    echo -e "${G}${BOLD}
    APOCALIPSIS SILENCIOSO COMPLETADO
    $(john "$TARGET" --show --format=all | wc -l) contraseñas destruidas.
    Reporte guardado en: $REPORT_DIR/FINAL_$(date +%F_%H%M%S).txt${N}"
    notify "Misión cumplida. $(john "$TARGET" --show 2>/dev/null | wc -l) hashes aniquilados."
}

# ============================= MAIN =============================
main() {
    banner
    detect_hardware

    [[ $# -eq 0 ]] && { echo -e "${R}Uso: $0 <archivo_de_hashes>${N}"; exit 1; }
    TARGET="$1"

    [[ ! -f "$TARGET" ]] && { echo -e "${R}Archivo no encontrado: $TARGET${N}"; exit 1; }

    notify "LazyJohn SILENT iniciado → $(basename "$TARGET")"
    attack "$TARGET"
}

main "$@"