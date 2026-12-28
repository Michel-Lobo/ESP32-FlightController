#!/bin/bash
# Compila o firmware no Linux, no WSL (chamado por build_supermini.ps1) e no
# macOS (chamado por build_macos.sh).
# Na primeira execução baixa o Betaflight, o ESP-IDF e a toolchain.
# Gera build/betaflight_ESP32S3_SUPER_MINI.bin na raiz deste repositório.
set -euo pipefail

BOARD=ESP32S3_SUPER_MINI
BF_COMMIT=45dba46b5ff66645f401e7860d514f13619dad05
# Pasta gerenciada por este script: não edite nela, as mudanças podem ser perdidas.
BF_DIR="${BF_DIR:-$HOME/betaflight-esp32s3}"

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PATCH="$REPO/script/betaflight-esp32s3.patch"

# --- Dependências ---
if [ "$(uname)" = Darwin ]; then
    xcode-select -p >/dev/null 2>&1 || {
        echo "Faltam as ferramentas da Apple. Rode: xcode-select --install" >&2; exit 1; }
    # /opt/homebrew no Apple Silicon, /usr/local no Intel
    BREW="$(command -v brew || true)"
    for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
        [ -n "$BREW" ] || [ ! -x "$b" ] || BREW="$b"
    done
    [ -n "$BREW" ] || { echo "Homebrew não encontrado. Instale em https://brew.sh" >&2; exit 1; }
    for pkg in make python@3.13; do
        "$BREW" list --versions "$pkg" >/dev/null 2>&1 || "$BREW" install "$pkg"
    done
    # O make da Apple (3.81) é antigo demais; estas pastas têm "make" e "python3" do Homebrew
    PATH="$("$BREW" --prefix make)/libexec/gnubin:$("$BREW" --prefix python@3.13)/libexec/bin:$PATH"
    export PATH
    sha256() { shasum -a 256; }
else
    # Tira do PATH os programas do Windows que o WSL adiciona
    export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
    sha256() { sha256sum; }
    missing=0
    for cmd in git make gcc python3 curl openssl; do
        command -v "$cmd" >/dev/null || missing=1
    done
    python3 -c 'import venv, ensurepip' 2>/dev/null || missing=1
    ldconfig -p | grep -q libusb-1.0 || missing=1
    if [ "$missing" = 1 ]; then
        command -v apt-get >/dev/null || {
            echo "Instale: git make gcc python3 (com venv) curl openssl libusb-1.0" >&2; exit 1; }
        echo "Instalando dependências (o sudo pode pedir a senha do WSL)"
        sudo apt-get update
        sudo apt-get install -y git make gcc python3 python3-venv curl openssl libusb-1.0-0
    fi
fi

# --- Código do Betaflight: commit fixo + correções do ESP32-S3 ---
mkdir -p "$BF_DIR"
cd "$BF_DIR"
stamp="$BF_COMMIT $(sha256 < "$PATCH")"
if [ "$(cat .git/supermini_stamp 2>/dev/null || true)" != "$stamp" ]; then
    echo "Preparando o Betaflight em $BF_DIR"
    [ -d .git ] || git init -q
    git fetch --depth 1 https://github.com/betaflight/betaflight.git "$BF_COMMIT"
    git checkout -q -f --detach "$BF_COMMIT"
    git apply "$PATCH"
    echo "$stamp" > .git/supermini_stamp
fi

# --- ESP-IDF e toolchain ---
if [ ! -e lib/modules/esp-idf/.git ]; then
    # O .gitmodules usa URL absoluta, então o "origin" não é necessário
    git submodule update --init --checkout --depth 1 -- lib/modules/esp-idf
fi
if [ ! -e tools/.supermini_ok ]; then
    make esp_tools_install
    touch tools/.supermini_ok
fi

# --- Configuração da placa (sempre a deste repositório) ---
cfg="$BF_DIR/obj/supermini-config"
mkdir -p "$cfg/configs/$BOARD"
for f in config.h config.mk; do
    tr -d '\r' < "$REPO/config/$f" > "$cfg/$f.new"
    # Só troca se mudou, para não recompilar tudo à toa
    if cmp -s "$cfg/$f.new" "$cfg/configs/$BOARD/$f"; then
        rm "$cfg/$f.new"
    else
        mv "$cfg/$f.new" "$cfg/configs/$BOARD/$f"
    fi
done

make CONFIG="$BOARD" CONFIG_DIR="$cfg" ESP_BOOTLOADER_FROM_SOURCE=no

BIN=$(ls -t obj/betaflight_*_"$BOARD".bin | head -1)
mkdir -p "$REPO/build"
echo '*' > "$REPO/build/.gitignore"
cp "$BIN" "$REPO/build/betaflight_$BOARD.bin"
echo "Firmware gerado: build/betaflight_$BOARD.bin"
