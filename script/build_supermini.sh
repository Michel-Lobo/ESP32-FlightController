#!/bin/bash
# Compila o Betaflight para a ESP32-S3 Super Mini e grava na placa.
# Uso: ~/build_supermini.sh [porta]   (padrão: /dev/ttyACM0)
set -e

PORT="${1:-/dev/ttyACM0}"

cd ~/Projetos/betaflight
export PYTHONPATH=$PWD/tools/espressif/python_env/idf5.4_py3.13_env/lib/python3.13/site-packages

make CONFIG=ESP32S3_SUPER_MINI CONFIG_DIR=~/Projetos/config ESP_BOOTLOADER_FROM_SOURCE=no

# Binário mais recente (evita pegar builds de versões antigas)
BIN=$(ls -t obj/betaflight_*_ESP32S3_SUPER_MINI.bin | head -1)
echo "Gravando $BIN em $PORT"

python3 -m esptool --chip esp32s3 --port "$PORT" write_flash 0x0 "$BIN"

echo "Pronto. Se mudou valores padrão no config.h, rode 'defaults' no CLI."
