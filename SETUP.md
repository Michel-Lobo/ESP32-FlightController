# Preparar o ambiente

Siga este guia uma única vez, antes de [compilar e gravar o firmware](BUILD.md). Escolha o seu sistema:

- [Linux](#linux)
- [Windows](#windows)
- [macOS](#macos)

## O que você precisa

- Placa ESP32-S3 Super Mini;
- Cabo USB-C **de dados** (alguns cabos só carregam e não funcionam);
- Internet, para baixar as ferramentas;
- Cerca de 10 GB livres em disco;
- [Betaflight Configurator](https://app.betaflight.com), que abre direto no Chrome ou no Edge, para configurar a placa depois da gravação.

Você **não** precisa baixar o Betaflight, o ESP-IDF nem o compilador do ESP32. O script de build faz isso na primeira compilação.

## Linux

### 1. Instale as ferramentas

**Ubuntu e Debian:**

```bash
sudo apt-get update
sudo apt-get install -y git make gcc python3 python3-venv curl openssl libusb-1.0-0
```

**Fedora:**

```bash
sudo dnf install git make gcc python3 curl openssl libusb1
```

**Arch:**

```bash
sudo pacman -S --needed git make gcc python curl openssl libusb
```

### 2. Libere o acesso à porta USB

Sem isso, a gravação falha com `Permission denied`.

**Ubuntu, Debian e Fedora:**

```bash
sudo usermod -aG dialout "$USER"
```

**Arch:**

```bash
sudo usermod -aG uucp "$USER"
```

Depois, **reinicie o computador** para a mudança valer.

### 3. Confira a instalação

```bash
for c in git make gcc python3 curl openssl; do
  command -v "$c" >/dev/null && echo "ok     $c" || echo "FALTA  $c"
done
python3 -c 'import venv, ensurepip' && echo "ok     venv" || echo "FALTA  venv"
ldconfig -p | grep -q libusb-1.0 && echo "ok     libusb" || echo "FALTA  libusb"
id -nG | grep -Eqw 'dialout|uucp' && echo "ok     acesso à porta" || echo "FALTA  acesso à porta"
```

Todas as linhas devem começar com `ok`. Se alguma mostrar `FALTA`, volte ao passo 1. Para `acesso à porta`, volte ao passo 2.

### 4. Confira a placa

Conecte a placa pela USB e rode:

```bash
ls /dev/ttyACM*
```

Deve aparecer algo como `/dev/ttyACM0`. Se não aparecer, veja [A placa não aparece](#a-placa-não-aparece).

Tudo certo? Siga para [compilar no Linux](BUILD.md#linux).

## Windows

No Windows, a compilação roda no WSL (um Linux dentro do Windows) e a gravação é feita pelo próprio Windows.

### 1. Instale o WSL com Ubuntu

Abra o PowerShell **como administrador** e rode:

```powershell
wsl --install -d Ubuntu
```

Reinicie o PC e abra o **Ubuntu** pelo menu Iniciar. Na primeira vez, ele pede para criar um usuário e uma senha. Guarde essa senha: o script de build pode pedi-la para instalar as ferramentas do Linux.

### 2. Instale o Git e o Python

Em um PowerShell comum:

```powershell
winget install -e --id Git.Git
winget install -e --id Python.Python.3.13
```

Feche o PowerShell e abra outro, para que ele encontre os programas novos.

### 3. Confira a instalação

```powershell
git --version
py -3 --version
wsl -e bash -c "echo WSL ok"
```

Os três comandos devem responder sem erro: as versões do Git e do Python e a mensagem `WSL ok`.

### 4. Confira a placa

Conecte a placa pela USB e abra o **Gerenciador de Dispositivos**. Em **Portas (COM e LPT)**, deve aparecer um dispositivo serial USB com um número, como `COM5`. Se não aparecer, veja [A placa não aparece](#a-placa-não-aparece).

### 5. Baixe este repositório

Na pasta de sua preferência:

```powershell
git clone https://github.com/Michel-Lobo/ESP32-FlightController.git
cd ESP32-FlightController
```

Tudo certo? Siga para [compilar no Windows](BUILD.md#windows).

## macOS

Funciona em Macs com Apple Silicon (M1 ou mais novo) e com Intel.

### 1. Instale as ferramentas da Apple

Abra o **Terminal** e rode:

```bash
xcode-select --install
```

Confirme na janela que abrir e espere terminar. Se aparecer que as ferramentas já estão instaladas, siga em frente.

### 2. Instale o Homebrew

Se você ainda não tem o [Homebrew](https://brew.sh/pt-br/), rode:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

No final, ele pode mostrar comandos em **Next steps**. Rode esses comandos, feche o Terminal e abra outro.

### 3. Instale o make e o Python

```bash
brew install make python@3.13
```

O `make` que vem no macOS é antigo demais para o Betaflight. O script de build usa o do Homebrew sem alterar o do sistema.

### 4. Confira a instalação

```bash
xcode-select -p >/dev/null 2>&1 && echo "ok     ferramentas da Apple" || echo "FALTA  ferramentas da Apple"
for p in make python@3.13; do
  brew list --versions "$p" >/dev/null 2>&1 && echo "ok     $p" || echo "FALTA  $p"
done
```

Todas as linhas devem começar com `ok`.

### 5. Confira a placa

Conecte a placa pela USB. Se o Mac perguntar, permita a conexão do acessório. Depois, rode:

```bash
ls /dev/cu.usbmodem*
```

Deve aparecer algo como `/dev/cu.usbmodem1101`. O macOS não precisa de driver nem de permissão extra para a porta. Se não aparecer, veja [A placa não aparece](#a-placa-não-aparece).

Tudo certo? Siga para [compilar no macOS](BUILD.md#macos).

## A placa não aparece

1. Troque o cabo USB por um que você saiba que transfere dados.
2. Conecte direto no computador, sem hub.
3. Desconecte a placa, segure o botão **BOOT**, conecte de novo e solte o botão. A placa entra em modo de gravação e deve aparecer.
