/* Biblia Reina-Valera 1909 (app 1.0): aplica o color (Original, Azul, Vino, Verde) e o modo (claro/oscuro)
   antes de desenhar a tela (evita piscar). Mesma fórmula dos apps 1.1 do mesmo autor, com chaves próprias (rv1909-app-*).
   Ordem: ?cor=... e ?tema=... na URL (só testes e capturas) > escolha guardada > Original / modo do aparelho. */
(function () {
  "use strict";
  var CORES = ["padrao", "azul", "vinho", "verde"];
  function ler(k) { try { return window.localStorage.getItem(k); } catch (e) { return null; } }
  var raiz = document.documentElement;

  var m = /[?&]tema=(claro|escuro)/.exec(location.search);
  var modo = m ? m[1] : ler("rv1909-app-modo");
  if (modo !== "claro" && modo !== "escuro") {
    modo = (window.matchMedia && window.matchMedia("(prefers-color-scheme: dark)").matches) ? "escuro" : "claro";
  }
  var c = /[?&]cor=(padrao|azul|vinho|verde)/.exec(location.search);
  var cor = c ? c[1] : ler("rv1909-app-cor");
  if (CORES.indexOf(cor) < 0) cor = "padrao";

  raiz.setAttribute("data-modo", modo);
  raiz.setAttribute("data-cor", cor);
  raiz.className += " js";
})();
