# empacotar.ps1 - gera release-1.0\BibliaReinaValera1909-Windows.zip (fora do git): pasta BibliaReinaValera1909 com
# BibliaReinaValera1909.exe, WebView2Loader.dll, ui\ e LEAME.txt. A pasta ui\ é copiada da raiz do repositório
# a cada vez (não duplique à mão). Rode antes o compilar.ps1.
# Uso: powershell -ExecutionPolicy Bypass -File windows\empacotar.ps1 [nome-do-zip]

param([string]$Nome = "BibliaReinaValera1909-Windows.zip")
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
$raiz  = (Resolve-Path "..").Path  # raiz deste repositório
$pasta = "build\pacote\BibliaReinaValera1909"
$saida = Join-Path $raiz "release-1.0"
$zip   = Join-Path $saida $Nome

Remove-Item -Recurse -Force "build\pacote" -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force $pasta, $saida | Out-Null
Copy-Item "build\BibliaReinaValera1909.exe", "kit\WebView2Loader.dll" $pasta
Copy-Item "..\ui" $pasta -Recurse

# LEAME.txt em espanhol (o texto de tela dos apps é em espanhol)
$leia = @"
Biblia Reina-Valera 1909 - Ortografía actualizada 12/2026 · Dominio público
App para Windows, versión 1.0 · texto v.12/26

Para abrir: haga doble clic en BibliaReinaValera1909.exe.
No hace falta instalar y funciona sin internet.
Para llevarla en una memoria USB: copie esta carpeta entera.

Si aparece "Windows protegió su PC":
haga clic en "Más información" y después en "Ejecutar de todas formas".

Proyecto abierto: https://github.com/RomuloCSR/biblia-reina-valera-1909-rvr-windows-app
Sitio: https://www.biblialivre.app.br/biblia-reina-valera-1909-rvr/
¿Encontró un error? Avise solo por GitHub, en la pestaña Issues:
https://github.com/RomuloCSR/biblia-reina-valera-1909-rvr-windows-app/issues
Donativos voluntarios al ministerio por PayPal: rocosari@gmail.com
"@
[IO.File]::WriteAllText((Join-Path (Resolve-Path $pasta) "LEAME.txt"), $leia.Replace("`r`n", "`n").Replace("`n", "`r`n"), (New-Object Text.UTF8Encoding($true)))

Remove-Item $zip -ErrorAction SilentlyContinue
Compress-Archive -Path $pasta -DestinationPath $zip
Write-Host "Pronto: $zip ($([math]::Round((Get-Item $zip).Length/1MB,2)) MB)"
(Get-FileHash $zip -Algorithm SHA256).Hash.ToLower()
