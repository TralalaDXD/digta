(() => {
  'use strict';
  const root = document.documentElement;
  const body = document.body;
  const themeToggle = document.querySelector('.theme-toggle');
  const menuToggle = document.querySelector('.menu-toggle');
  const mobileMenu = document.querySelector('#mobile-menu');
  const filterButtons = [...document.querySelectorAll('.filter-chip')];
  const cards = [...document.querySelectorAll('.product-card')];
  const resultCount = document.querySelector('.result-count');
  const emptyState = document.querySelector('#empty-state');
  const modal = document.querySelector('#preview-modal');
  const modalImage = document.querySelector('#modal-image');
  const modalTitle = document.querySelector('#modal-title');
  const modalDescription = document.querySelector('#modal-description');
  const modalNumber = document.querySelector('#modal-number');
  const toast = document.querySelector('#toast');
  let lastFocused = null;
  let toastTimer;

  const savedTheme = localStorage.getItem('digta-invite-theme');
  if (savedTheme === 'dark' || savedTheme === 'light') root.dataset.theme = savedTheme;
  updateThemeButton();

  themeToggle.addEventListener('click', () => {
    const next = root.dataset.theme === 'dark' ? 'light' : 'dark';
    root.dataset.theme = next;
    localStorage.setItem('digta-invite-theme', next);
    updateThemeButton();
  });
  function updateThemeButton() {
    const dark = root.dataset.theme === 'dark';
    themeToggle.querySelector('.theme-icon').textContent = dark ? '☀' : '☾';
    themeToggle.setAttribute('aria-label', dark ? 'Aktifkan tema terang' : 'Aktifkan tema gelap');
    document.querySelector('meta[name="theme-color"]').setAttribute('content', dark ? '#111A29' : '#F8F6F0');
  }

  menuToggle.addEventListener('click', () => {
    const expanded = menuToggle.getAttribute('aria-expanded') === 'true';
    menuToggle.setAttribute('aria-expanded', String(!expanded));
    menuToggle.setAttribute('aria-label', expanded ? 'Buka menu' : 'Tutup menu');
    mobileMenu.hidden = expanded;
  });
  mobileMenu.querySelectorAll('a').forEach(link => link.addEventListener('click', closeMobileMenu));
  function closeMobileMenu() {
    mobileMenu.hidden = true;
    menuToggle.setAttribute('aria-expanded', 'false');
    menuToggle.setAttribute('aria-label', 'Buka menu');
  }

  filterButtons.forEach(button => button.addEventListener('click', () => {
    const filter = button.dataset.filter;
    filterButtons.forEach(item => {
      const active = item === button;
      item.classList.toggle('is-active', active);
      item.setAttribute('aria-pressed', String(active));
    });
    let visible = 0;
    cards.forEach(card => {
      const matches = filter === 'all' || card.dataset.category.split(' ').includes(filter);
      card.hidden = !matches;
      if (matches) visible++;
    });
    resultCount.textContent = `Menampilkan ${visible} desain`;
    emptyState.hidden = visible !== 0;
  }));

  const favorites = new Set(JSON.parse(localStorage.getItem('digta-invite-favorites') || '[]'));
  cards.forEach(card => {
    const button = card.querySelector('.favorite-button');
    const id = card.dataset.id;
    if (favorites.has(id)) setFavoriteState(button, true);
    button.addEventListener('click', () => {
      const active = !favorites.has(id);
      if (active) favorites.add(id); else favorites.delete(id);
      localStorage.setItem('digta-invite-favorites', JSON.stringify([...favorites]));
      setFavoriteState(button, active);
      showToast(active ? 'Ditambahkan ke favorit' : 'Dihapus dari favorit');
    });
  });
  function setFavoriteState(button, active) {
    button.setAttribute('aria-pressed', String(active));
    button.textContent = active ? '♥' : '♡';
    const title = button.closest('.product-card').dataset.title;
    button.setAttribute('aria-label', `${active ? 'Hapus' : 'Tambahkan'} ${title} ${active ? 'dari' : 'ke'} favorit`);
  }

  cards.forEach(card => card.querySelector('.preview-button').addEventListener('click', () => openPreview(card)));
  function openPreview(card) {
    lastFocused = document.activeElement;
    modalImage.src = card.dataset.image;
    modalImage.alt = `Preview ${card.dataset.title}`;
    modalTitle.textContent = card.dataset.title;
    modalDescription.textContent = card.dataset.description;
    modalNumber.textContent = card.dataset.id;
    modal.classList.add('is-open');
    modal.setAttribute('aria-hidden', 'false');
    body.classList.add('modal-open');
    modal.querySelector('.modal-close').focus();
  }
  function closePreview() {
    if (!modal.classList.contains('is-open')) return;
    modal.classList.remove('is-open');
    modal.setAttribute('aria-hidden', 'true');
    body.classList.remove('modal-open');
    modalImage.src = '';
    if (lastFocused) lastFocused.focus();
  }
  modal.querySelectorAll('[data-close-modal]').forEach(element => element.addEventListener('click', closePreview));
  document.addEventListener('keydown', event => {
    if (event.key === 'Escape') { closePreview(); closeMobileMenu(); }
    if (event.key === 'Tab' && modal.classList.contains('is-open')) {
      const focusable = [...modal.querySelectorAll('button:not([disabled]),a[href]')];
      if (event.shiftKey && document.activeElement === focusable[0]) { event.preventDefault(); focusable[focusable.length - 1].focus(); }
      else if (!event.shiftKey && document.activeElement === focusable[focusable.length - 1]) { event.preventDefault(); focusable[0].focus(); }
    }
  });

  function showToast(message) {
    toast.textContent = message;
    toast.classList.add('is-visible');
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => toast.classList.remove('is-visible'), 1900);
  }

  document.querySelector('#year').textContent = new Date().getFullYear();

  // Extend the existing reveal motion to desktop content without changing mobile layout.
  const desktopMotion = window.matchMedia('(min-width: 901px)');
  if (desktopMotion.matches) {
    const desktopRevealTargets = [
      ...document.querySelectorAll('.intro-grid, .section-heading, .catalog-toolbar, .closing-inner, .footer-main'),
      ...document.querySelectorAll('.product-card')
    ];
    desktopRevealTargets.forEach((element, index) => {
      element.classList.add('reveal');
      if (element.classList.contains('product-card')) {
        element.style.setProperty('--reveal-delay', `${Math.min((index % 4) * 75, 225)}ms`);
      }
    });
  }

  if ('IntersectionObserver' in window && !window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
    const observer = new IntersectionObserver(entries => entries.forEach(entry => {
      if (entry.isIntersecting) { entry.target.classList.add('is-visible'); observer.unobserve(entry.target); }
    }), { threshold: .12 });
    document.querySelectorAll('.reveal').forEach(element => observer.observe(element));
  } else document.querySelectorAll('.reveal').forEach(element => element.classList.add('is-visible'));
})();
