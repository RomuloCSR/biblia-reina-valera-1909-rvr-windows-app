# Biblia Reina-Valera 1909 — Computadora Windows

**Versión 12/2026 · ortografía actualizada en diciembre de 2026**

La Santa Biblia Reina-Valera 1909 completa en su computadora, con la ortografía actualizada. Dominio público.

## [🪟 Descargar para Windows](https://github.com/RomuloCSR/biblia-reina-valera-1909-rvr-windows-app/releases/latest/download/BibliaReinaValera1909-Windows.zip)

**Gratis • Sin anuncios • Funciona sin internet • No hace falta instalar**

---

## Usar en 3 pasos

1. Haga clic en **🪟 Descargar para Windows** arriba. Se descarga el archivo `BibliaReinaValera1909-Windows.zip`.
2. En la carpeta *Descargas*, haga clic derecho en el archivo → **Extraer todo...** → **Extraer**.
3. Abra la carpeta `BibliaReinaValera1909` y haga **doble clic** en **`BibliaReinaValera1909.exe`**.

Funciona en Windows 11 o en Windows 10 actualizado.

### Si aparece la pantalla azul "Windows protegió su PC"

Windows muestra ese aviso con cualquier programa nuevo que no viene de la Microsoft Store. Es un aviso normal y no quiere decir que el programa tenga un problema.

Haga clic en **Más información** (debajo del texto del aviso) y después en **Ejecutar de todas formas**.

### Llevarla en una memoria USB

Copie la **carpeta `BibliaReinaValera1909` entera** a la memoria USB. En cualquier computadora con Windows, abra la carpeta y haga doble clic en `BibliaReinaValera1909.exe`.

> Mantenga juntos, en la misma carpeta: `BibliaReinaValera1909.exe`, `WebView2Loader.dll` y la carpeta `ui`. Sin ellos el programa no abre.

**Envíela a quien la necesite:** copie este enlace:

```
https://github.com/RomuloCSR/biblia-reina-valera-1909-rvr-windows-app/releases/latest/download/BibliaReinaValera1909-Windows.zip
```

---

## Qué hace el programa

* Los 66 libros, 1189 capítulos y 31 102 versículos de la Reina-Valera 1909. Solo se puso al día la ortografía (por ejemplo, «fué» pasó a «fue»); las palabras y el sentido son los mismos de 1909.
* Haga clic en el ícono de la Biblia (o en el título) arriba para volver al inicio, la lista de los libros.
* Antiguo y Nuevo Testamento, libros, capítulos y versículos. Botones **Ant.** y **Sig.**, o las flechas del teclado.
* Letra más grande o más pequeña (**A−** y **A+**, o `Ctrl` `+` y `Ctrl` `−`).
* **Copiar** y **Enviar** el capítulo o solo los versículos marcados (haga clic en el versículo para marcarlo). El texto se copia para pegarlo en WhatsApp.
* 4 colores (Original, Azul, Vino, Verde) y modo claro u oscuro.
* Recuerda el último capítulo leído.
* Gratis, sin anuncios, sin registro y sin recoger datos. Funciona sin internet.

## ¿Es seguro?

Sí. El proyecto es gratuito, sin fines de lucro y de código abierto: todo lo que hay dentro del programa está en esta página, para que cualquier persona lo compruebe. Solo usa internet si usted hace clic en un enlace del **Acerca de** (sitio o GitHub), que se abre en el navegador.

Si el programa avisa que falta el **WebView2**: ya viene en Windows 10 y 11 actualizados. Si falta, descárguelo gratis del sitio de Microsoft: [Microsoft Edge WebView2](https://developer.microsoft.com/microsoft-edge/webview2/).

## Enlaces

* Sitio: [biblialivre.app.br/biblia-reina-valera-1909-rvr](https://www.biblialivre.app.br/biblia-reina-valera-1909-rvr/)
* Biblia Reina-Valera 1909 para celular Android: [biblia-reina-valera-1909-rvr-celular-android-apk](https://github.com/RomuloCSR/biblia-reina-valera-1909-rvr-celular-android-apk)
* Biblia Reina-Valera 1909 para computadora Linux: [biblia-reina-valera-1909-rvr-linux-app](https://github.com/RomuloCSR/biblia-reina-valera-1909-rvr-linux-app)
* Proyecto del texto (ortografía actualizada, CC0): [reina-valera-1909-ortografia-actualizada](https://github.com/RomuloCSR/reina-valera-1909-ortografia-actualizada)
* Versiones: pestaña [Releases](https://github.com/RomuloCSR/biblia-reina-valera-1909-rvr-windows-app/releases)

¿Encontró un error? Avise solo por GitHub, en la pestaña **[Issues](https://github.com/RomuloCSR/biblia-reina-valera-1909-rvr-windows-app/issues)**.
Donativos voluntarios al ministerio por PayPal: `rocosari@gmail.com`

---

## Para desarrolladores

Todo lo que el programa necesita está en este repositorio. Nada lee carpetas de fuera.

| Carpeta / archivo | Qué es |
|---|---|
| `ui/` | La pantalla (HTML, CSS y JavaScript). `ui/dados/biblia.js` se genera, no lo edite a mano |
| `texto/rv1909-ortografia-actualizada_vpl.txt` | El texto (un versículo por línea, `GEN 1:1 texto`): fuente del `biblia.js` |
| `texto/json/` | Los 66 libros en JSON (otra copia del mismo texto, para la comprobación) |
| `windows/src/app.cpp` | Ventana de Windows con WebView2 |
| `windows/kit/` | Archivos del Microsoft WebView2 SDK (`WebView2.h` y `WebView2Loader.dll`) |
| `windows/compilar.ps1` / `empacotar.ps1` | Generan el `BibliaReinaValera1909.exe` y el zip |
| `windows/capturar-janela.ps1` | Abre el programa, toma la captura de la ventana y cierra solo ese proceso (para las pruebas) |
| `ferramentas/gerar_dados.py` / `conferir_dados.py` | Generan y comprueban el `biblia.js` con el VPL y con los 66 JSON |
| `ferramentas/livros_es.py` / `libros-urls.tsv` | Nombres de los libros y carpetas del sitio (copias del sitio) |
| `ferramentas/gerar-icones.ps1` | `windows/src/biblia.ico` a partir de `ui/imagens/icone.png` |
| `ferramentas/testes.ps1` | Capturas, prueba del Copiar y del "recordar", programa de verdad, palabras prohibidas |

Armar y comprobar (PowerShell, en la carpeta de este repositorio; necesita GCC / MinGW-w64 y WSL con Python 3):

```
wsl -e sh -c "python3 -B ferramentas/gerar_dados.py && python3 -B ferramentas/conferir_dados.py"
powershell -ExecutionPolicy Bypass -File windows\compilar.ps1
powershell -ExecutionPolicy Bypass -File windows\empacotar.ps1
powershell -ExecutionPolicy Bypass -File ferramentas\testes.ps1
```

El comprobador tiene que decir `RESULTADO: OK, iguais`. El zip sale en `release-1.0\BibliaReinaValera1909-Windows.zip` (fuera de git).
El programa guarda el último capítulo, la letra, el color y el modo en `%LOCALAPPDATA%\BibliaReinaValera1909`. Versión 1.0.

Licencia: [CC0 1.0](LICENSE) (dominio público).
