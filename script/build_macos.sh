#!/bin/bash
# Compila o Betaflight para a ESP32-S3 Super Mini e grava na placa, no macOS.
#
# Requisitos: Command Line Tools (xcode-select --install) e Homebrew (https://brew.sh).
#
# Uso, na raiz do repositório:
#   bash script/build_macos.sh                                # detecta a porta
#   bash script/build_macos.sh --port /dev/cu.usbmodem1101
#   bash script/build_macos.sh --build-only                   # só compila
#
# Compatível com o bash 3.2 que vem no macOS.
set -euo pipefail

die() { echo "$*" >&2; exit 1; }

PORT=""
BUILD_ONLY=0
while [ $# -gt 0 ]; do
    case "$1" in
        --port) [ $# -ge 2 ] || die "Informe a porta depois de --port."; PORT="$2"; shift 2 ;;
        --build-only) BUILD_ONLY=1; shift ;;
        *) die "Opção desconhecida: $1 (use --port PORTA ou --build-only)" ;;
    esac
done

[ "$(uname)" = Darwin ] || die "Este script é para o macOS. No Linux, use script/build_wsl.sh."

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN="$REPO/build/betaflight_ESP32S3_SUPER_MINI.bin"
export BF_DIR="${BF_DIR:-$HOME/betaflight-esp32s3}"

# --- Compilação ---
bash "$REPO/script/build_wsl.sh"
[ "$BUILD_ONLY" = 0 ] || exit 0

# Python instalado junto com o ESP-IDF: já tem o esptool e o pyserial
PY=""
for p in "$BF_DIR"/tools/espressif/python_env/*/bin/python; do
    if [ -x "$p" ]; then PY="$p"; break; fi
done
[ -n "$PY" ] || die "Python do ESP-IDF não encontrado em $BF_DIR/tools/espressif."

# --- Porta serial: procura o USB da Espressif (VID 303A) ---
if [ -z "$PORT" ]; then
    PORT="$("$PY" -c '
from serial.tools import list_ports
print("\n".join(p.device for p in list_ports.comports() if p.vid == 0x303A))')"
    [ -n "$PORT" ] ||
        die "Placa não encontrada. Conecte-a (segure BOOT ao ligar, se preciso) ou informe --port."
    [ "$(echo "$PORT" | wc -l)" -eq 1 ] ||
        die "Mais de uma placa encontrada. Informe uma com --port:
$PORT"
fi

# --- Gravação ---
echo "Gravando $BIN em $PORT"
"$PY" -m esptool --chip esp32s3 --port "$PORT" write_flash 0x0 "$BIN" ||
    die "Falha ao gravar em $PORT. Feche o Betaflight Configurator e tente de novo segurando BOOT."

echo "Pronto. Se mudou valores padrão no config.h, rode 'defaults' no CLI."
