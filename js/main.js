/* TC RAIBA Steinach – kleine Helfer: Menü, Kopfzeile, Einblenden, Galerie, Formular */
(function () {
  'use strict';

  var header = document.getElementById('kopf');
  var burger = document.querySelector('.burger');
  var menu = document.getElementById('menue');

  /* Kopfzeile wird beim Scrollen dichter */
  function onScroll() {
    header.classList.toggle('is-scrolled', window.scrollY > 40);
  }
  onScroll();
  window.addEventListener('scroll', onScroll, { passive: true });

  /* Mobiles Menü */
  function setMenu(open) {
    menu.classList.toggle('is-open', open);
    menu.setAttribute('aria-hidden', String(!open));
    burger.setAttribute('aria-expanded', String(open));
    burger.setAttribute('aria-label', open ? 'Menü schließen' : 'Menü öffnen');
    burger.querySelector('use').setAttribute('href', open ? '#i-close' : '#i-menu');
    document.body.classList.toggle('menu-open', open);
  }
  burger.addEventListener('click', function () {
    setMenu(!menu.classList.contains('is-open'));
  });
  menu.addEventListener('click', function (e) {
    if (e.target.closest('a')) setMenu(false);
  });
  document.addEventListener('keydown', function (e) {
    if (e.key === 'Escape' && menu.classList.contains('is-open')) setMenu(false);
  });

  /* Aktiven Menüpunkt markieren */
  var links = Array.prototype.slice.call(document.querySelectorAll('.nav-links a'));
  if ('IntersectionObserver' in window) {
    var byId = {};
    links.forEach(function (a) { byId[a.getAttribute('href').slice(1)] = a; });
    var spy = new IntersectionObserver(function (entries) {
      entries.forEach(function (en) {
        if (en.isIntersecting && byId[en.target.id]) {
          links.forEach(function (a) { a.classList.remove('is-active'); });
          byId[en.target.id].classList.add('is-active');
        }
      });
    }, { rootMargin: '-45% 0px -50% 0px' });
    Object.keys(byId).forEach(function (id) {
      var el = document.getElementById(id);
      if (el) spy.observe(el);
    });
  }

  /* Elemente beim Scrollen sanft einblenden */
  var revealEls = document.querySelectorAll('[data-reveal]');
  if ('IntersectionObserver' in window) {
    var io = new IntersectionObserver(function (entries) {
      entries.forEach(function (en) {
        if (en.isIntersecting) {
          en.target.classList.add('is-in');
          io.unobserve(en.target);
        }
      });
    }, { rootMargin: '0px 0px -8% 0px', threshold: 0.08 });
    revealEls.forEach(function (el) { io.observe(el); });
  } else {
    revealEls.forEach(function (el) { el.classList.add('is-in'); });
  }

  /* Galerie: Pfeile und Punkte */
  var gal = document.querySelector('.gallery');
  var dotsBox = document.querySelector('.gallery-dots');
  if (gal) {
    var cards = gal.querySelectorAll('.album');
    var step = function () { return cards[0].getBoundingClientRect().width + 14; };
    document.querySelectorAll('[data-gal]').forEach(function (btn) {
      btn.addEventListener('click', function () {
        var dir = btn.getAttribute('data-gal') === 'next' ? 1 : -1;
        gal.scrollBy({ left: dir * step(), behavior: 'smooth' });
      });
    });
    cards.forEach(function () { dotsBox.appendChild(document.createElement('span')); });
    var dots = dotsBox.children;
    var updateDots = function () {
      var i = Math.round(gal.scrollLeft / step());
      for (var k = 0; k < dots.length; k++) dots[k].classList.toggle('on', k === i);
    };
    gal.addEventListener('scroll', function () { window.requestAnimationFrame(updateDots); }, { passive: true });
    updateDots();
  }

  /* Kontaktformular: öffnet das Mailprogramm mit fertiger Nachricht */
  var form = document.getElementById('kontaktformular');
  if (form) {
    form.addEventListener('submit', function (e) {
      e.preventDefault();
      var name = form.name.value.trim();
      var mail = form.email.value.trim();
      var msg = form.nachricht.value.trim();
      if (!name || !mail || !msg) {
        form.reportValidity && form.reportValidity();
        return;
      }
      var body = msg + '\n\n– ' + name + ' (' + mail + ')';
      window.location.href = 'mailto:renate.clara@gmx.at?subject=' +
        encodeURIComponent('Anfrage über tc-steinach.at') + '&body=' + encodeURIComponent(body);
    });
  }

  /* Jahr in der Fußzeile */
  var y = document.querySelector('[data-year]');
  if (y) y.textContent = new Date().getFullYear();
})();
