# Biblia Reina-Valera 1909 - App Windows 1.0: testes por script (rode depois de compilar e empacotar).
#  1. Capturas da tela no Edge (o WebView2 usa o mesmo motor): PC 1360x768, claro e oscuro, Acerca de.
#  2. Texto do Copiar (Juan 3:16 marcado e Jonás 1 inteiro, com o 17 vazio), conferido com o formato do site,
#     e o "lembrar o último capítulo".
#  3. App Windows de verdade: abre o BibliaReinaValera1909.exe tirado do zip e tira o print de cada tela.
#     O teste fecha só o processo que ele mesmo abriu (pelo PID). Nunca fecha programas do dono.
#  4. Palavras proibidas nos textos do app, no LEAME do zip, no README e no RELEASE.md = 0.
#  5. Ícone e título do topo abrem o Inicio; Génesis 1:3 igual à fonte; GitHub do app no Acerca de.
# Saída: release-1.0\_capturas\ e release-1.0\_capturas\resultado-testes.txt (fora do git)
# Uso (na pasta deste repositório): powershell -ExecutionPolicy Bypass -File ferramentas\testes.ps1
$ErrorActionPreference = 'Continue'
$raiz  = Split-Path -Parent $PSScriptRoot
$out   = Join-Path $raiz 'release-1.0\_capturas'
New-Item -ItemType Directory -Force $out | Out-Null
$edge  = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
# Perfil próprio do teste (nunca o perfil do dono)
$perfil = Join-Path $env:TEMP 'rv1909-windows-edge-perfil'
$base  = 'file:///' + ((Join-Path $raiz 'ui\index.html') -replace '\\', '/')
$GH    = 'https://github.com/RomuloCSR/biblia-reina-valera-1909-rvr-windows-app'
$SITE  = 'https://www.biblialivre.app.br/biblia-reina-valera-1909-rvr/'
$log = New-Object Collections.Generic.List[string]
function L($s) { $log.Add($s); $s }

# ---------- 1. Capturas no Edge (tamanho de PC) ----------
$telas = [ordered]@{
  '01-genesis-1'        = '?tema=claro&cap=1-1'
  '02-salmos-23'        = '?tema=claro&cap=19-23'
  '03-juan-3-marcado'   = '?tema=claro&cap=43-3&marcar=16'
  '04-apocalipsis-22'   = '?tema=claro&cap=66-22'
  '05-jonas-1-17-vacio' = '?tema=claro&cap=32-1&marcar=17'
  '06-oscuro-juan-3'    = '?tema=escuro&cap=43-3'
  '07-libros'           = '?tema=claro&livros=1&cap=43-3'
  '08-capitulos'        = '?tema=claro&caps=1&cap=19-23'
  '09-acerca-de'        = '?tema=claro&sobre=1'
  '10-acerca-de-oscuro' = '?tema=escuro&sobre=1'
  '12-inicio'           = '?tema=claro&inicio=1&cap=40-1'
  '13-mateo-1'          = '?tema=claro&cap=40-1'
}
foreach ($cor in 'padrao','azul','vinho','verde') {
  foreach ($modo in 'claro','escuro') { $telas["11-color-$cor-$modo"] = "?tema=$modo&cor=$cor&cap=19-23" }
}
foreach ($t in $telas.Keys) {
  $png = Join-Path $out "edge-pc-$t.png"
  & $edge --headless --disable-gpu --hide-scrollbars --user-data-dir="$perfil" --allow-file-access-from-files `
    --virtual-time-budget=3000 "--window-size=1360,768" "--screenshot=$png" ($base + $telas[$t]) 2>$null | Out-Null
  Start-Sleep -Milliseconds 300
}
$n = (Get-ChildItem $out -Filter 'edge-pc-*.png').Count
L "1. Capturas no tamanho de PC (1360x768): $n arquivos"

# ---------- 2. Texto do Copiar e lembrar ----------
function TextoCopiar($q) {
  $dom = Join-Path $env:TEMP 'rv1909-windows-dom.txt'
  Start-Process -FilePath $edge -Wait -NoNewWindow -RedirectStandardOutput $dom -ArgumentList `
    '--headless', '--disable-gpu', '--allow-file-access-from-files', "--user-data-dir=`"$perfil-dom`"", '--virtual-time-budget=4000', '--dump-dom', "`"$base$q`""
  $h = [IO.File]::ReadAllText($dom, [Text.Encoding]::UTF8)
  if ($h -match '(?s)<pre id="teste-copiar" hidden="">(.*?)</pre>') {
    return [uri]::UnescapeDataString($Matches[1])
  }
  return $null
}
$assin = "`n`n—`nBiblia Reina-Valera 1909`nOrtografía actualizada · Dominio público`nProyecto abierto: $GH`nDonativos voluntarios al ministerio por PayPal: rocosari@gmail.com"
$jo = TextoCopiar '?copiar=1&cap=43-3&marcar=16'
$v316 = '[16] Porque de tal manera amó Dios al mundo, que ha dado a su Hijo unigénito, para que todo aquel que en él cree, no se pierda, mas tenga vida eterna.'
$ok1 = $jo -and ($jo -ceq "Juan 3:16`n`n$v316`n`n${SITE}juan/juan3.html$assin")
L "2a. Copiar Juan 3:16 marcado (texto inteiro igual): $(if ($ok1) {'OK'} else {'FALHOU'})"
if ($jo) { [IO.File]::WriteAllText((Join-Path $out 'copiar-juan-3-16.txt'), $jo, (New-Object Text.UTF8Encoding $false)) }
$jn = TextoCopiar '?copiar=1&cap=32-1'
$ok2 = $jn -and $jn.Contains("[17] (sin texto en este versículo en la fuente)") -and $jn.StartsWith("Jonás 1`n`n[1] ") -and $jn.EndsWith("${SITE}jonas/jonas1.html$assin")
L "2b. Copiar Jonás 1 inteiro (com o 17 vazio e a nota do site): $(if ($ok2) {'OK'} else {'FALHOU'})"

$dom2 = Join-Path $env:TEMP 'rv1909-windows-dom2.txt'
$lembrar = 'file:///' + ((Join-Path $PSScriptRoot 'teste-lembrar.html') -replace '\\', '/')
Start-Process -FilePath $edge -Wait -NoNewWindow -RedirectStandardOutput $dom2 -ArgumentList `
  '--headless', '--disable-gpu', '--allow-file-access-from-files', "--user-data-dir=`"$perfil-lembrar`"", '--virtual-time-budget=6000', '--dump-dom', "`"$lembrar`""
$h2 = [IO.File]::ReadAllText($dom2)
L "2c. Lembrar o último capítulo (Génesis 4, chave rv1909-app-pos, fecha e abre): $(if ($h2 -match 'LEMBROU_OK') {'OK'} else {'FALHOU'})"

# ---------- 3. App Windows de verdade ----------
$zip = Join-Path $raiz 'release-1.0\BibliaReinaValera1909-Windows.zip'
$tmp = Join-Path $env:TEMP 'rv1909-windows-app-teste'
Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
Expand-Archive $zip $tmp
$exe = Join-Path $tmp 'BibliaReinaValera1909\BibliaReinaValera1909.exe'
$cap = Join-Path $raiz 'windows\capturar-janela.ps1'
$win = [ordered]@{
  'windows-01-inicio' = '?tema=claro&inicio=1&cap=40-1'
  'windows-02-genesis-1' = '?tema=claro&cap=1-1'
  'windows-03-juan-3-marcado' = '?tema=claro&cap=43-3&marcar=16'
  'windows-04-apocalipsis-22' = '?tema=claro&cap=66-22'
  'windows-05-jonas-1-17' = '?tema=claro&cap=32-1&marcar=17'
  'windows-06-oscuro-juan-3' = '?tema=escuro&cap=43-3'
  'windows-07-vino' = '?tema=claro&cor=vinho&cap=19-23'
  'windows-08-acerca-de' = '?tema=claro&sobre=1'
  'windows-09-acerca-de-oscuro' = '?tema=escuro&sobre=1'
  'windows-10-abrir-normal' = ''
}
foreach ($k in $win.Keys) {
  $r = & powershell -ExecutionPolicy Bypass -File $cap $exe (Join-Path $out "$k.png") $win[$k]
  L "3. $k : $($r -join ' | ')"
}

# ---------- 4. Palavras proibidas ----------
# Textos do app (tudo menos o texto bíblico, que é copiado como está), LEAME do zip, README e RELEASE.md.
$proibidas = 'niño', 'niña', 'niñez', 'infancia', 'infantil', '1960', '\bNVI\b', '\bPIX\b', 'vosotros',
  'popular', 'youtube', 'adsense', 'publicidad', 'Traduzida', 'criança'
$arquivos = @(Get-ChildItem (Join-Path $raiz 'ui') -Recurse -File | Where-Object { $_.Name -ne 'biblia.js' -and $_.Extension -ne '.png' })
$arquivos += Get-ChildItem (Join-Path $tmp 'BibliaReinaValera1909\LEAME.txt')
$arquivos += Get-ChildItem (Join-Path $raiz 'README.md') -ErrorAction SilentlyContinue
$arquivos += Get-ChildItem (Join-Path $raiz 'release-1.0\RELEASE.md') -ErrorAction SilentlyContinue
$achou = 0
foreach ($f in $arquivos) {
  $txt = [IO.File]::ReadAllText($f.FullName, [Text.Encoding]::UTF8)
  foreach ($p in $proibidas) {
    $m = [regex]::Matches($txt, $p, 'IgnoreCase')
    if ($m.Count) { $achou += $m.Count; L "   PROIBIDA '$p' x$($m.Count) em $($f.FullName)" }
  }
  # "Reina-Valera" sempre com "1909" (no texto e nos links)
  $m = [regex]::Matches($txt, 'reina-valera(?![ -]1909)', 'IgnoreCase')
  if ($m.Count) { $achou += $m.Count; L "   PROIBIDA 'Reina-Valera sem 1909' x$($m.Count) em $($f.FullName)" }
}
L "4. Palavras proibidas nos textos do app, LEAME do zip, README e RELEASE.md ($($arquivos.Count) arquivos): $achou"

# ---------- 5. Inicio pelo ícone e pelo título ----------
$dom3 = Join-Path $env:TEMP 'rv1909-windows-dom3.txt'
$inicio = 'file:///' + ((Join-Path $PSScriptRoot 'teste-inicio.html') -replace '\\', '/')
Start-Process -FilePath $edge -Wait -NoNewWindow -RedirectStandardOutput $dom3 -ArgumentList `
  '--headless', '--disable-gpu', '--allow-file-access-from-files', "--user-data-dir=`"$perfil-inicio`"", '--virtual-time-budget=6000', '--dump-dom', "`"$inicio`""
$h3 = [IO.File]::ReadAllText($dom3)
$r5 = if ($h3 -match '<pre id="r">(.*?)</pre>') { $Matches[1] } else { 'sem resposta' }
$okGh = $r5 -match ('GITHUB=' + [regex]::Escape([uri]::EscapeDataString($GH)) + '(\s|$)')
foreach ($k in 'ROTULO', 'ICONE', 'TITULO', 'ABRIU', 'GN13', 'VAZIO') { L "5. $k`: $(if ($r5 -match "$k`_OK") {'OK'} else {'FALHOU'})" }
L "5. GitHub do app no Acerca de: $(if ($okGh) {'OK'} else {'FALHOU'})"

[IO.File]::WriteAllText((Join-Path $out 'resultado-testes.txt'), ($log -join "`r`n"), (New-Object Text.UTF8Encoding $false))
