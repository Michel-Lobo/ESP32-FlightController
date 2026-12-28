# Compilar e gravar o Betaflight na ESP32-S3 Super Mini

Este guia não depende de onde você guarda os arquivos. A configuração da placa já vem neste repositório, e o script de build baixa o código do Betaflight na versão certa.

**Primeira vez?** Antes de começar, [prepare o ambiente](SETUP.md).

- [Linux](#linux)
- [Windows](#windows)
- [macOS](#macos)
- [Depois de gravar](#depois-de-gravar)
- [Alterar a configuração da placa](#alterar-a-configuração-da-placa)
- [Usar outra cópia do Betaflight](#usar-outra-cópia-do-betaflight)
- [Problemas comuns](#problemas-comuns)

## Arquivos envolvidos

Os caminhos abaixo são relativos à raiz deste repositório.

| Arquivo | Para que serve |
|---|---|
| `config/config.h` | Configuração da placa: pinos, sensores e valores padrão |
| `config/config.mk` | Opções de build (flash de 4 MB) |
| `script/betaflight-esp32s3.patch` | Correções do Betaflight para o ESP32-S3 |
| `script/build_wsl.sh` | Baixa o que falta e compila (Linux, WSL e macOS) |
| `script/build_supermini.ps1` | Compila pelo WSL e grava na placa (Windows) |
| `script/build_macos.sh` | Compila e grava na placa (macOS) |
| `build/betaflight_ESP32S3_SUPER_MINI.bin` | Firmware pronto, criado pela compilação |

## Linux

### 1. Baixe este repositório

Na pasta de sua preferência:

```bash
git clone https://github.com/Michel-Lobo/ESP32-FlightController.git
cd ESP32-FlightController
```

Rode os próximos comandos nesta pasta e no mesmo terminal.

### 2. Escolha onde ficará o Betaflight

```bash
export BF_DIR="$HOME/betaflight-esp32s3"
```

Pode ser qualquer pasta **nova**, desde que o caminho não tenha espaços. O script cria a pasta.

> **Atenção:** não aponte `BF_DIR` para uma cópia do Betaflight em que você trabalha. O script descarta as alterações feitas nos arquivos dela. Nesse caso, veja [Usar outra cópia do Betaflight](#usar-outra-cópia-do-betaflight).

### 3. Compile

```bash
bash script/build_wsl.sh
```

Apesar do nome, o script também funciona no Linux comum. A primeira execução precisa de internet e demora mais, porque baixa o Betaflight, o ESP-IDF e a toolchain. As próximas reaproveitam tudo.

No Ubuntu e no Debian, o script instala as dependências que faltarem e pode pedir a senha do `sudo`. Em outras distribuições, ele lista o que você precisa instalar.

### 4. Grave na placa

Conecte a placa pela USB, feche o Betaflight Configurator e descubra a porta:

```bash
ls /dev/ttyACM*
```

Grave, trocando `/dev/ttyACM0` se a sua porta for outra:

```bash
PORT=/dev/ttyACM0
"$BF_DIR"/tools/espressif/python_env/*/bin/python -m esptool \
  --chip esp32s3 --port "$PORT" \
  write_flash 0x0 build/betaflight_ESP32S3_SUPER_MINI.bin
```

Para conferir se a placa está com esse firmware, repita o comando trocando `write_flash` por `verify_flash`. Isso não apaga nada, mas reinicia a placa.

## Windows

Com o [ambiente preparado](SETUP.md#windows), abra o PowerShell na raiz deste repositório, conecte a placa e rode:

```powershell
powershell -ExecutionPolicy Bypass -File script\build_supermini.ps1
```

O script compila, encontra a porta da placa e grava. Outras opções:

```powershell
# Informar a porta
powershell -ExecutionPolicy Bypass -File script\build_supermini.ps1 -Port COM5

# Só compilar
powershell -ExecutionPolicy Bypass -File script\build_supermini.ps1 -BuildOnly
```

## macOS

Com o [ambiente preparado](SETUP.md#macos), baixe este repositório na pasta de sua preferência:

```bash
git clone https://github.com/Michel-Lobo/ESP32-FlightController.git
cd ESP32-FlightController
```

Conecte a placa, feche o Betaflight Configurator e rode:

```bash
bash script/build_macos.sh
```

O script compila, encontra a porta da placa e grava. A primeira execução precisa de internet e demora mais. Outras opções:

```bash
# Informar a porta
bash script/build_macos.sh --port /dev/cu.usbmodem1101

# Só compilar
bash script/build_macos.sh --build-only
```

O Betaflight fica em `~/betaflight-esp32s3`. Para usar outra pasta, defina `BF_DIR` antes, com os mesmos cuidados do [passo 2 do Linux](#2-escolha-onde-ficará-o-betaflight).

## Depois de gravar

A gravação mantém as configurações salvas na placa. Por isso, se você mudou **valores padrão** no `config.h`, eles só passam a valer depois deste comando no CLI do Betaflight Configurator:

```
defaults
```

> **Atenção:** `defaults` apaga todas as configurações salvas. Para guardá-las, rode antes `diff all` e copie o resultado.

## Alterar a configuração da placa

Edite `config/config.h` ou `config/config.mk` **neste repositório**, compile e grave de novo. Não edite as cópias dentro da pasta do Betaflight: o script as substitui a cada compilação.

## Usar outra cópia do Betaflight

Siga estes passos se você já tem os fontes ou quer modificá-los. Rode tudo no mesmo terminal, começando na raiz deste repositório e trocando o caminho de `BF_DIR` pelo da sua cópia:

```bash
export REPO="$PWD"
export BF_DIR="/caminho/para/betaflight"
```

No macOS, coloque também o `make` e o Python do Homebrew no `PATH` deste terminal:

```bash
export PATH="$(brew --prefix make)/libexec/gnubin:$(brew --prefix python@3.13)/libexec/bin:$PATH"
```

**1. Aplique as correções do ESP32-S3** (uma única vez):

```bash
cd "$BF_DIR"
git apply --check "$REPO/script/betaflight-esp32s3.patch" &&
  git apply "$REPO/script/betaflight-esp32s3.patch"
```

O patch foi feito para o commit `45dba46b5ff66645f401e7860d514f13619dad05`. Em outras versões, ele pode não ser aceito.

**2. Instale o ESP-IDF e a toolchain** (uma única vez):

```bash
git submodule update --init --checkout --depth 1 -- lib/modules/esp-idf
make esp_tools_install
```

**3. Copie a configuração da placa e compile:**

```bash
CFG="$BF_DIR/obj/supermini-config"
mkdir -p "$CFG/configs/ESP32S3_SUPER_MINI"
cp "$REPO/config/config.h" "$REPO/config/config.mk" "$CFG/configs/ESP32S3_SUPER_MINI/"

make CONFIG=ESP32S3_SUPER_MINI CONFIG_DIR="$CFG" ESP_BOOTLOADER_FROM_SOURCE=no
```

- `CONFIG_DIR` é a pasta que contém `configs/`, não a pasta do `config.h`.
- `ESP_BOOTLOADER_FROM_SOURCE=no` usa o bootloader que já vem compilado no Betaflight.

**4. Leve o firmware para este repositório** e grave como no [passo 4 do Linux](#4-grave-na-placa) (no macOS, a porta é `/dev/cu.usbmodem...`):

```bash
mkdir -p "$REPO/build"
cp "$(ls -t obj/betaflight_*_ESP32S3_SUPER_MINI.bin | head -1)" \
  "$REPO/build/betaflight_ESP32S3_SUPER_MINI.bin"
cd "$REPO"
```

## Problemas comuns

| Sintoma | O que fazer |
|---|---|
| A porta não aparece | Veja [A placa não aparece](SETUP.md#a-placa-não-aparece). |
| `Permission denied` na porta (Linux) | Siga [Libere o acesso à porta USB](SETUP.md#2-libere-o-acesso-à-porta-usb). |
| Porta ocupada ou falha ao gravar | Feche o Betaflight Configurator e tente de novo segurando BOOT ao conectar. |
| `CONFIG_DIR ... path contains whitespace` | Use em `BF_DIR` um caminho sem espaços. |
| `Faltam as ferramentas da Apple` ou `Homebrew não encontrado` (macOS) | Siga [Preparar o ambiente no macOS](SETUP.md#macos). |
| `No module named esptool` (Linux) | O Python do sistema pode ter mudado de versão desde a instalação. Na pasta do Betaflight, apague o ambiente antigo com `rm -rf tools/espressif/python_env` e rode `make esp_tools_install`. |
| "write timeout" em um terminal serial | Envie `#` sozinho primeiro e digite os comandos devagar, sem colar a linha inteira. |
