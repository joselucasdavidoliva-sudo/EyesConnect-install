# EyesConnect: instalador para Windows

Versão de desenvolvimento do EyesConnect (acesso remoto). O código fica num
repositório privado. Aqui ficam só o instalador e o programa para Windows.

## Instalar (PowerShell)

Abra o **PowerShell** (não precisa ser como administrador) e rode:

```powershell
irm https://raw.githubusercontent.com/joselucasdavidoliva-sudo/EyesConnect-install/main/install.ps1 | iex
```

O instalador:

1. baixa o `EyesConnect.exe` da última versão;
2. instala em `%LOCALAPPDATA%\EyesConnect`, sem pedir administrador;
3. cria o atalho **EyesConnect** na Área de Trabalho e no Menu Iniciar;
4. abre o EyesConnect.

Rodar de novo atualiza para a versão mais nova. Os registros ficam em
`%LOCALAPPDATA%\EyesConnect\logs\eyesconnect-log.txt`.

O servidor e a chave de confiança já vêm dentro do programa. Para usar
outros, defina antes, no mesmo PowerShell:

```powershell
$env:EYESCONNECT_SERVER = 'http://IP-DO-SERVIDOR:8080'
$env:EYESCONNECT_TRUSTED_KEYS = '1:<hex>'
```

Eles ficam guardados na configuração do EyesConnect para as próximas vezes.

## Sem instalar

O programa também roda sozinho: baixe o
[EyesConnect.exe](https://github.com/joselucasdavidoliva-sudo/EyesConnect-install/releases/latest/download/EyesConnect.exe)
e abra com dois cliques.

## Avisos

O programa não é assinado: o SmartScreen pode avisar ("Mais informações" >
"Executar assim mesmo") e o Firewall pode pedir permissão em redes privadas.
