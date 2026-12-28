<#
Compila o Betaflight para a ESP32-S3 Super Mini (no WSL) e grava na placa (pelo Windows).

Requisitos: WSL com Ubuntu (wsl --install) e, para gravar, Python 3 no Windows.

Uso, na raiz do repositório:
  powershell -ExecutionPolicy Bypass -File script\build_supermini.ps1            # detecta a porta
  powershell -ExecutionPolicy Bypass -File script\build_supermini.ps1 -Port COM5
  powershell -ExecutionPolicy Bypass -File script\build_supermini.ps1 -BuildOnly # só compila
#>
param(
    [string]$Port,
    [switch]$BuildOnly
)
$ErrorActionPreference = 'Stop'

$Repo = Split-Path -Parent $PSScriptRoot
$Bin  = Join-Path $Repo 'build\betaflight_ESP32S3_SUPER_MINI.bin'
$Venv = Join-Path $Repo 'build\venv'

# --- Compilação ---
if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) {
    throw 'WSL não encontrado. Rode "wsl --install" como administrador e reinicie o PC.'
}
wsl.exe -e bash -c 'exit 0'
if ($LASTEXITCODE -ne 0) {
    throw 'O WSL não tem uma distribuição pronta. Rode "wsl --install -d Ubuntu" e abra o Ubuntu uma vez.'
}

wsl.exe --cd $PSScriptRoot -e bash ./build_wsl.sh
if ($LASTEXITCODE -ne 0) { throw 'A compilação falhou. Veja as mensagens acima.' }

if ($BuildOnly) { return }

# --- Porta serial: procura o USB da Espressif (VID 303A) ---
if (-not $Port) {
    $found = @(Get-CimInstance Win32_PnPEntity |
        Where-Object { $_.DeviceID -match 'VID_303A' -and $_.Name -match '\((COM\d+)\)' } |
        ForEach-Object { [regex]::Match($_.Name, '\((COM\d+)\)').Groups[1].Value })
    if ($found.Count -eq 0) {
        throw 'Placa não encontrada. Conecte-a (segure BOOT ao ligar, se preciso) ou informe -Port COMx.'
    }
    if ($found.Count -gt 1) {
        throw "Mais de uma placa encontrada ($($found -join ', ')). Informe -Port COMx."
    }
    $Port = $found[0]
}

# --- Gravação ---
$Py = Join-Path $Venv 'Scripts\python.exe'
if (-not (Test-Path $Py)) {
    if (Get-Command py.exe -ErrorAction SilentlyContinue) { py.exe -3 -m venv $Venv }
    else { python.exe -m venv $Venv }
    if ($LASTEXITCODE -ne 0) { throw 'Falha ao criar o ambiente Python. Instale o Python 3 (python.org).' }
}
& $Py -c 'import esptool'
if ($LASTEXITCODE -ne 0) {
    & $Py -m pip install 'esptool==4.13.0'
    if ($LASTEXITCODE -ne 0) { throw 'Falha ao instalar o esptool.' }
}

Write-Host "Gravando $Bin em $Port"
& $Py -m esptool --chip esp32s3 --port $Port write_flash 0x0 $Bin
if ($LASTEXITCODE -ne 0) {
    throw "Falha ao gravar em $Port. Feche o Betaflight Configurator e tente de novo segurando BOOT."
}

Write-Host "Pronto. Se mudou valores padrão no config.h, rode 'defaults' no CLI."
