# EyesConnect: instalador para Windows

Versão de desenvolvimento do EyesConnect (acesso remoto). O código fica num
repositório privado. Aqui ficam só o instalador e o pacote para Windows.

## Instalar (CMD)

```bat
powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://raw.githubusercontent.com/joselucasdavidoliva-sudo/EyesConnect-install/main/install.ps1 | iex"
```

Instala em `%LOCALAPPDATA%\EyesConnect`, sem pedir administrador, e cria o
atalho **EyesConnect** na Área de Trabalho e no Menu Iniciar. Rodar de novo
atualiza.

Para outro servidor ou outra chave, defina antes, no mesmo CMD:

```bat
set EYESCONNECT_SERVER=http://IP-DO-SERVIDOR:8080
set EYESCONNECT_TRUSTED_KEYS=1:<hex>
```

`set EYESCONNECT_TRUSTED_KEYS=none` deixa o computador só acessar outros,
sem poder ser acessado.

O programa não é assinado: o SmartScreen pode avisar ("Mais informações" >
"Executar assim mesmo") e o Firewall pode pedir permissão em redes privadas.
