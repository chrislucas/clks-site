// Layout IDE: progressive enhancement. Sem este arquivo, o site continua navegável:
// a sidebar abre/fecha via <details> e o botão "Copiar link" simplesmente não aparece.
(function () {
  'use strict';

  // Sidebar: aberta no desktop, recolhida no mobile (<768px). Complementa o CSS
  // (::details-content) em navegadores que ainda não o suportam.
  var sidebar = document.querySelector('[data-ide-sidebar]');
  if (sidebar && window.matchMedia) {
    var desktop = window.matchMedia('(min-width: 768px)');
    var syncSidebar = function () { sidebar.open = desktop.matches; };
    syncSidebar();
    desktop.addEventListener('change', syncSidebar);
  }

  // Menu mobile do Hextra: o tema esconde a gaveta fechada com aria-hidden, mas os links continuam
  // focáveis (fora da tela). `inert` acompanha o aria-hidden e tira esses links da ordem do Tab.
  var drawer = document.querySelector('.hextra-sidebar-container');
  if (drawer && window.MutationObserver) {
    var syncInert = function () { drawer.inert = drawer.getAttribute('aria-hidden') === 'true'; };
    syncInert();
    new MutationObserver(syncInert).observe(drawer, { attributes: true, attributeFilter: ['aria-hidden'] });
    // O menu.js move o foco para dentro da gaveta no mesmo clique que a abre, antes do observer
    // rodar: libera a gaveta na fase de captura, antes do handler do tema.
    var hamburger = document.querySelector('.hextra-hamburger-menu');
    if (hamburger) {
      document.addEventListener('click', function (e) {
        if (hamburger.contains(e.target)) drawer.inert = false;
      }, true);
    }
  }

  // "Copiar link": a API de clipboard só existe em contexto seguro (HTTPS ou localhost).
  if (!navigator.clipboard || !window.isSecureContext) return;

  document.querySelectorAll('[data-ide-copy]').forEach(function (button) {
    var item = button.closest('[data-ide-copy-item]');
    var status = button.closest('section') && button.closest('section').querySelector('[data-ide-copy-status]');
    var label = button.textContent;
    var timer;
    if (item) item.hidden = false;

    button.addEventListener('click', function () {
      navigator.clipboard.writeText(button.dataset.ideCopy).then(function () {
        var copied = button.dataset.ideCopied || label;
        button.textContent = copied;
        if (status) status.textContent = copied;
        clearTimeout(timer);
        timer = setTimeout(function () {
          button.textContent = label;
          if (status) status.textContent = '';
        }, 2000);
      });
    });
  });
})();
