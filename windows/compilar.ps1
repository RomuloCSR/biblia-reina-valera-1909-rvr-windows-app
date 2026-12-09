# compilar.ps1 - gera o BibliaReinaValera1909.exe (Biblia Reina-Valera 1909 para Windows) em windows\build\
# Uso: powershell -ExecutionPolicy Bypass -File windows\compilar.ps1   (na pasta deste repositório)
# Estrutura copiada do app Windows 1.1 da Bíblia Traduzida (WebView2), sem kernel. Precisa do GCC (MinGW-w64).

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
New-Item -ItemType Directory -Force "build" | Out-Null

# 1. Ícone (o mesmo do site; gerado por ferramentas\gerar-icones.ps1)
windres "src\icone.rc" -O coff -o "build\icone.o"
if ($LASTEXITCODE -ne 0) { throw "Erro ao compilar o ícone." }

# 2. Janela do aplicativo
g++ -O2 -std=c++17 -Wall -Ikit -c "src\app.cpp" -o "build\app.o"
if ($LASTEXITCODE -ne 0) { throw "Erro ao compilar o aplicativo." }

# 3. Um .exe sem depender de DLLs do compilador
g++ -o "build\BibliaReinaValera1909.exe" "build\app.o" "build\icone.o" -mwindows -municode -static -static-libgcc -static-libstdc++ -lole32 -lshell32 -luser32 -lgdi32
if ($LASTEXITCODE -ne 0) { throw "Erro ao gerar o BibliaReinaValera1909.exe." }

Write-Host "Pronto: $PSScriptRoot\build\BibliaReinaValera1909.exe"
