// chalmers.js
// - Fits the slide height to the screen: width stays 1920 px, height follows the screen's aspect
//   ratio (1080 on 16:9, 1200 on 16:10, 1440 on 4:3), so there are no letterbox bands. Content is
//   anchored to the top, the footer to the bottom, title and last slides to the middle.
//   PDF export and screens wider than 16:9 keep 1920x1080.
// - Per-slide footer (frame number, short title, purple wordmark), drawn inside the slide so it
//   scales with it. Title, "uncounted" and last slides get no number.
(function () {
  var BASE_HEIGHT = 1080;

  function fitHeight() {
    if (Reveal.isPrintView && Reveal.isPrintView()) return;
    var width = Reveal.getConfig().width;
    var height = Math.max(BASE_HEIGHT, Math.round(width * window.innerHeight / window.innerWidth));
    if (height !== Reveal.getConfig().height) Reveal.configure({ height: height });
  }

  function addFooters() {
    var meta = document.querySelector('meta[name="chalmers-short-title"]');
    var shortTitle = meta ? meta.content : document.title;
    var n = 0;
    Reveal.getSlides().forEach(function (s) {
      if (s.id === 'title-slide' || s.classList.contains('chalmers-last')) return;
      if (s.getAttribute('data-visibility') === 'uncounted') return;
      n += 1;
      if (s.classList.contains('no-footer') || s.querySelector('.chalmers-footer')) return;
      var f = document.createElement('div');
      f.className = 'chalmers-footer';
      var num = document.createElement('span');
      num.className = 'num';
      num.textContent = n;
      var title = document.createElement('span');
      title.className = 'short';
      title.textContent = shortTitle;
      var img = document.createElement('img');
      img.src = '_template/assets/figures/chalmers_wordmark_purple.svg';
      img.alt = 'Chalmers';
      f.append(num, title, img);
      s.appendChild(f);
    });
  }
  function init() {
    fitHeight();
    addFooters();
    window.addEventListener('resize', fitHeight);
  }

  window.addEventListener('DOMContentLoaded', function () {
    if (Reveal.isReady()) init(); else Reveal.on('ready', init);
  });
})();
