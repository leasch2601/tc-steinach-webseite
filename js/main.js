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

  /* Hero-Foto: Der Spieler soll innerhalb der Kopfzeilen-Breite stehen (rechte Kante
     wie die Kopfzeile) und seine Hand darf nicht unter der Kopfzeile verschwinden.
     Maße im Originalfoto (1672 × 941 Pixel). */
  var photo = document.querySelector('.hero-bg');
  var navBox = document.querySelector('.nav');
  var IMG_W = 1672, IMG_H = 941;
  var PLAYER_RIGHT = 1355;      // rechte Kante des Spielers
  var TIP_Y = 40, FEET_Y = 805; // Fingerspitzen und Schuhsohlen
  var small = window.matchMedia('(max-width: 720px)');

  function px(v) { return v.toFixed(1) + 'px'; }
  function placeHero() {
    if (!photo || !navBox) return;
    var pr = photo.parentNode.getBoundingClientRect();   // Rahmen .hero-media
    var nr = navBox.getBoundingClientRect();
    var W = pr.width, H = pr.height;
    if (!W || !H) return;
    var top0 = pr.top + window.scrollY;                              // Fotokante, ganz oben gescrollt
    var tipMin = nr.bottom - top0 + (small.matches ? 14 : 22);      // Hand frei unter der Kopfzeile
    var feetMax = small.matches ? H * 0.86 : H - Math.max(28, H * 0.05);
    // so groß, dass das Foto füllt – aber nur so groß, dass Hand und Füße ins Bild passen
    var s = Math.min(Math.max(W / IMG_W, H / IMG_H), (feetMax - tipMin) / (FEET_Y - TIP_Y));
    var imgW = IMG_W * s;
    var top = Math.max(tipMin - TIP_Y * s, Math.min(0, feetMax - FEET_Y * s));
    var right = small.matches ? W * 0.74 : nr.right - pr.left - 6;  // rechte Kante des Spielers
    var left = right - PLAYER_RIGHT * s;
    photo.style.left = px(left);
    photo.style.top = px(top);
    photo.style.width = px(imgW);
    photo.style.height = px(IMG_H * s);
    // Kanten, die im Bild liegen, weich ausblenden
    photo.style.setProperty('--fade-l', left > 0.5 ? '160px' : '0px');
    photo.style.setProperty('--fade-r', left + imgW < W - 0.5 ? '160px' : '0px');
    photo.style.setProperty('--fade-t', top > 0.5 ? '48px' : '0px');
  }
  placeHero();
  window.addEventListener('resize', placeHero);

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
        if (!en.isIntersecting) return;
        links.forEach(function (a) { a.classList.remove('is-active'); });
        if (byId[en.target.id]) byId[en.target.id].classList.add('is-active');
      });
    }, { rootMargin: '-45% 0px -50% 0px' });
    document.querySelectorAll('main > section[id]').forEach(function (el) { spy.observe(el); });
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
