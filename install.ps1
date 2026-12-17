# Instalador do EyesConnect para Windows (versao de desenvolvimento).
#
# No CMD:
#   powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://raw.githubusercontent.com/joselucasdavidoliva-sudo/EyesConnect-install/main/install.ps1 | iex"
#
# Opcional, antes do comando (no CMD):
#   set EYESCONNECT_SERVER=http://IP:8080          servidor de ID
#   set EYESCONNECT_TRUSTED_KEYS=1:<hex>           chave de confianca do servidor
#   set EYESCONNECT_TRUSTED_KEYS=none              este PC so acessa, nao e acessado
#
# Instala em %LOCALAPPDATA%\EyesConnect, sem pedir administrador, e cria
# atalhos no Menu Iniciar e na Area de Trabalho. Rodar de novo atualiza.

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'   # o Invoke-WebRequest fica muito lento com a barra
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$Repo     = 'joselucasdavidoliva-sudo/EyesConnect-install'
$ZipUrl   = "https://github.com/$Repo/releases/latest/download/EyesConnect-windows.zip"
$Dest     = Join-Path $env:LOCALAPPDATA 'EyesConnect'
$Launcher = Join-Path $Dest 'Abrir EyesConnect.bat'

function Say($msg) { Write-Host "EyesConnect: $msg" -ForegroundColor Cyan }

Say "instalando em $Dest"

# Um EyesConnect aberto prende o .exe e impede a atualizacao.
$running = Get-Process -Name 'eyesconnect' -ErrorAction SilentlyContinue
if ($running) {
    Say 'fechando o EyesConnect que esta aberto'
    $running | Stop-Process -Force
    Start-Sleep -Seconds 1
}

$tmp = Join-Path ([IO.Path]::GetTempPath()) ("eyesconnect-" + [Guid]::NewGuid())
New-Item -ItemType Directory -Path $tmp | Out-Null
try {
    $zip = Join-Path $tmp 'EyesConnect-windows.zip'
    Say 'baixando (cerca de 40 MB)'
    Invoke-WebRequest -Uri $ZipUrl -OutFile $zip -UseBasicParsing

    Expand-Archive -Path $zip -DestinationPath $tmp -Force
    $src = Join-Path $tmp 'EyesConnect-windows'
    if (-not (Test-Path (Join-Path $src 'eyesconnect.exe'))) {
        throw 'o pacote baixado nao tem o eyesconnect.exe'
    }

    New-Item -ItemType Directory -Path $Dest -Force | Out-Null
    Copy-Item -Path (Join-Path $src '*') -Destination $Dest -Recurse -Force
}
finally {
    Remove-Item -Path $tmp -Recurse -Force -ErrorAction SilentlyContinue
}

# Servidor e chave: o pacote ja traz valores; as variaveis os substituem.
$bat = [IO.File]::ReadAllText($Launcher)
if ($env:EYESCONNECT_SERVER) {
    $bat = $bat -replace '(?m)^set SERVER=[^\r\n]*', ("set SERVER=" + $env:EYESCONNECT_SERVER)
    Say "servidor: $($env:EYESCONNECT_SERVER)"
}
if ($env:EYESCONNECT_TRUSTED_KEYS) {
    $key = $env:EYESCONNECT_TRUSTED_KEYS
    if ($key -eq 'none') { $key = '' }
    $bat = $bat -replace '(?m)^set EYESCONNECT_TRUSTED_KEYS=[^\r\n]*', ("set EYESCONNECT_TRUSTED_KEYS=" + $key)
}
# O .bat usa chcp 65001: grava em UTF-8 sem BOM, como veio.
[IO.File]::WriteAllText($Launcher, $bat, (New-Object Text.UTF8Encoding($false)))

# Atalhos: Menu Iniciar e Area de Trabalho, com a janela do .bat minimizada.
$shell = New-Object -ComObject WScript.Shell
$places = @(
    [Environment]::GetFolderPath('Programs'),
    [Environment]::GetFolderPath('Desktop')
)
foreach ($dir in $places) {
    if (-not $dir) { continue }
    $lnk = $shell.CreateShortcut((Join-Path $dir 'EyesConnect.lnk'))
    $lnk.TargetPath       = $Launcher
    $lnk.WorkingDirectory = $Dest
    $lnk.IconLocation     = (Join-Path $Dest 'eyesconnect.exe') + ',0'
    $lnk.WindowStyle      = 7
    $lnk.Description      = 'EyesConnect - acesso remoto'
    $lnk.Save()
}

Say 'pronto. Abra pelo atalho "EyesConnect" na Area de Trabalho ou no Menu Iniciar.'
Say "diagnostico da captura: $Dest\Testar captura.bat"
Say "registros: $Dest\eyesconnect-log.txt"
