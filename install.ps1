# Instalador do EyesConnect para Windows (versao de desenvolvimento).
#
# No PowerShell:
#   irm https://raw.githubusercontent.com/joselucasdavidoliva-sudo/EyesConnect-install/main/install.ps1 | iex
#
# Opcional, antes do comando (no mesmo PowerShell):
#   $env:EYESCONNECT_SERVER = 'http://IP:8080'      servidor de ID
#   $env:EYESCONNECT_TRUSTED_KEYS = '1:<hex>'       chave de confianca do servidor
# Sem elas vale o que ja vem dentro do programa.
#
# Baixa o EyesConnect.exe da ultima versao, instala em
# %LOCALAPPDATA%\EyesConnect (sem pedir administrador), cria os atalhos no
# Menu Iniciar e na Area de Trabalho e abre o EyesConnect. Rodar de novo
# atualiza.

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'   # o Invoke-WebRequest fica muito lento com a barra
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$Repo   = 'joselucasdavidoliva-sudo/EyesConnect-install'
$ExeUrl = "https://github.com/$Repo/releases/latest/download/EyesConnect.exe"
$Dest   = Join-Path $env:LOCALAPPDATA 'EyesConnect'
$Exe    = Join-Path $Dest 'eyesconnect.exe'

function Say($msg) { Write-Host "EyesConnect: $msg" -ForegroundColor Cyan }

Say "instalando em $Dest"

# 1. Baixa o programa para uma pasta temporaria e confere que e um .exe.
$tmp = Join-Path ([IO.Path]::GetTempPath()) ("eyesconnect-" + [Guid]::NewGuid())
New-Item -ItemType Directory -Path $tmp | Out-Null
try {
    $download = Join-Path $tmp 'eyesconnect.exe'
    Say 'baixando o programa (cerca de 35 MB)'
    Invoke-WebRequest -Uri $ExeUrl -OutFile $download -UseBasicParsing
    $bytes = [IO.File]::ReadAllBytes($download)
    if ($bytes.Length -lt 1MB -or $bytes[0] -ne 0x4D -or $bytes[1] -ne 0x5A) {
        throw 'o arquivo baixado nao e o programa do EyesConnect'
    }

    # 2. Um EyesConnect aberto prende o .exe e impede a atualizacao.
    $running = Get-Process -Name 'eyesconnect' -ErrorAction SilentlyContinue |
        Where-Object { $_.SessionId -eq (Get-Process -Id $PID).SessionId }
    if ($running) {
        Say 'fechando o EyesConnect que esta aberto'
        $running | Stop-Process -Force
        Start-Sleep -Seconds 1
    }

    # 3. Instala.
    New-Item -ItemType Directory -Path $Dest -Force | Out-Null
    Copy-Item -Path $download -Destination $Exe -Force
    Unblock-File -Path $Exe -ErrorAction SilentlyContinue
}
finally {
    Remove-Item -Path $tmp -Recurse -Force -ErrorAction SilentlyContinue
}

# Sobras dos pacotes antigos (zip com .bat e DLLs): o programa agora roda sozinho.
$old = @('Abrir EyesConnect.bat', 'Testar captura.bat', 'Testar encoder.bat', 'LEIA-ME.txt',
         'capture_windows.exe', 'codec_bench.exe', 'libstdc++-6.dll', 'libgcc_s_seh-1.dll',
         'libwinpthread-1.dll', 'eyesconnect-log.txt')
foreach ($name in $old) {
    Remove-Item -Path (Join-Path $Dest $name) -Force -ErrorAction SilentlyContinue
}

# 4. Atalhos: Menu Iniciar e Area de Trabalho, direto no programa.
$shell = New-Object -ComObject WScript.Shell
$places = @(
    [Environment]::GetFolderPath('Programs'),
    [Environment]::GetFolderPath('Desktop')
)
foreach ($dir in $places) {
    if (-not $dir) { continue }
    $lnk = $shell.CreateShortcut((Join-Path $dir 'EyesConnect.lnk'))
    $lnk.TargetPath       = $Exe
    $lnk.Arguments        = ''
    $lnk.WorkingDirectory = $Dest
    $lnk.IconLocation     = "$Exe,0"
    $lnk.Description      = 'EyesConnect - acesso remoto'
    $lnk.Save()
}

# 5. Abre o EyesConnect. Servidor e chave dados aqui ficam guardados na
#    configuracao dele para as proximas vezes.
$arguments = @()
if ($env:EYESCONNECT_SERVER) {
    $arguments += @('--server', $env:EYESCONNECT_SERVER)
    Say "servidor: $($env:EYESCONNECT_SERVER)"
}
if ($env:EYESCONNECT_TRUSTED_KEYS) {
    $arguments += @('--trust', $env:EYESCONNECT_TRUSTED_KEYS)
}
Say 'abrindo o EyesConnect'
if ($arguments.Count -gt 0) {
    Start-Process -FilePath $Exe -WorkingDirectory $Dest -ArgumentList $arguments
} else {
    Start-Process -FilePath $Exe -WorkingDirectory $Dest
}

Say 'pronto. Da proxima vez, abra pelo atalho "EyesConnect" na Area de Trabalho ou no Menu Iniciar.'
Say "registros: $Dest\logs\eyesconnect-log.txt"
