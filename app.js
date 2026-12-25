const STORAGE_KEY = 'owned_wps';

const WALLPAPERS = [
  {
    id: 'wp1',
    title: 'Amoled Horizon',
    cat: 'Amoled',
    price: 1.99,
    premium: true,
    resolution: '4K',
    local: false,
    img: 'https://images.unsplash.com/photo-1519681393784-d120267933ba?auto=format&fit=crop&w=900&q=80',
  },
  {
    id: 'wp2',
    title: 'Neon Rain',
    cat: 'Neon',
    price: 1.49,
    premium: true,
    resolution: '4K',
    local: false,
    img: 'https://images.unsplash.com/photo-1504384308090-c894fdcc538d?auto=format&fit=crop&w=900&q=80',
  },
  {
    id: 'wp3',
    title: 'Calm Peaks',
    cat: 'Nature',
    price: 0,
    premium: false,
    resolution: '4K',
    local: false,
    img: 'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?auto=format&fit=crop&w=900&q=80',
  },
  {
    id: 'wp4',
    title: 'Midnight Grid',
    cat: 'Neon',
    price: 2.49,
    premium: true,
    resolution: '4K',
    local: false,
    img: 'https://images.unsplash.com/photo-1550745165-9bc0b252726f?auto=format&fit=crop&w=900&q=80',
  },
  {
    id: 'wp5',
    title: 'Obsidian Silk',
    cat: 'Amoled',
    price: 2.99,
    premium: true,
    resolution: 'HD+',
    local: true,
    img: './assets/obsidian_silk.jpg',
  },
  {
    id: 'wp6',
    title: 'Cyber Alley',
    cat: 'Neon',
    price: 1.99,
    premium: true,
    resolution: 'HD+',
    local: true,
    img: './assets/cyber_alley.jpg',
  },
  {
    id: 'wp7',
    title: 'Misty Valley',
    cat: 'Nature',
    price: 1.49,
    premium: true,
    resolution: 'HD+',
    local: true,
    img: './assets/misty_valley.jpg',
  },
  {
    id: 'wp8',
    title: 'Aurora Ridge',
    cat: 'Amoled',
    price: 0,
    premium: false,
    resolution: 'HD+',
    local: true,
    img: './assets/aurora_ridge.jpg',
  },
];

const CATEGORIES = ['All', 'Amoled', 'Neon', 'Nature', 'Unlocked'];

let activeCat = 'All';
let searchQuery = '';
let pendingItem = null;
let previewItem = null;
let toastTimer = null;

function loadOwned() {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    const parsed = raw ? JSON.parse(raw) : [];
    return new Set(Array.isArray(parsed) ? parsed.filter((x) => typeof x === 'string') : []);
  } catch {
    return new Set();
  }
}

function saveOwned(set) {
  try {
    localStorage.setItem(STORAGE_KEY, JSON.stringify([...set]));
  } catch {
    // Ignore storage quota errors in restricted browsing modes.
  }
}

const owned = loadOwned();

function isUnlocked(wp) {
  return !wp.premium || owned.has(wp.id);
}

function el(tag, className, text) {
  const node = document.createElement(tag);
  if (className) node.className = className;
  if (text !== undefined) node.textContent = text;
  return node;
}

function createSvgIcon(pathD, size = 16, viewBox = '0 0 24 24', fill = 'none') {
  const ns = 'http://www.w3.org/2000/svg';
  const svg = document.createElementNS(ns, 'svg');
  svg.setAttribute('width', String(size));
  svg.setAttribute('height', String(size));
  svg.setAttribute('viewBox', viewBox);
  svg.setAttribute('fill', fill);
  svg.setAttribute('stroke', 'currentColor');
  svg.setAttribute('stroke-width', '2.2');
  svg.setAttribute('stroke-linecap', 'round');
  svg.setAttribute('stroke-linejoin', 'round');
  svg.setAttribute('aria-hidden', 'true');
  const paths = Array.isArray(pathD) ? pathD : [pathD];
  for (const d of paths) {
    const p = document.createElementNS(ns, 'path');
    p.setAttribute('d', d);
    svg.appendChild(p);
  }
  return svg;
}

function lockIcon(size = 18) {
  return createSvgIcon([
    'M7 11V7a5 5 0 0 1 10 0v4',
    'M5 11h14a2 2 0 0 1 2 2v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-7a2 2 0 0 1 2-2Z',
  ], size);
}

function downloadIcon(size = 15) {
  return createSvgIcon([
    'M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4',
    'm7 10 5 5 5-5',
    'M12 15V3',
  ], size);
}

function openIcon(size = 15) {
  return createSvgIcon([
    'M15 3h6v6',
    'M10 14 21 3',
    'M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6',
  ], size);
}

function sparkIcon(size = 15) {
  return createSvgIcon([
    'M12 3v3m0 12v3M3 12h3m12 0h3',
    'm5.6 5.6 2.1 2.1m8.6 8.6 2.1 2.1m0-12.8-2.1 2.1M7.7 16.3l-2.1 2.1',
  ], size);
}

const tabsEl = document.getElementById('tabs');
const gridEl = document.getElementById('grid');
const ownedPill = document.getElementById('ownedPill');
const resetBtn = document.getElementById('resetBtn');
const searchInput = document.getElementById('searchInput');
const sectionTitle = document.getElementById('sectionTitle');
const sectionMeta = document.getElementById('sectionMeta');
const toastEl = document.getElementById('toast');

// Buy modal
const buyModalBg = document.getElementById('buyModalBg');
const mTitle = document.getElementById('mTitle');
const mCat = document.getElementById('mCat');
const mThumb = document.getElementById('mThumb');
const mPrice = document.getElementById('mPrice');
const mMeta = document.getElementById('mMeta');
const mDesc = document.getElementById('mDesc');
const mClose = document.getElementById('mClose');
const mCancel = document.getElementById('mCancel');
const mConfirm = document.getElementById('mConfirm');

// Preview modal
const previewModalBg = document.getElementById('previewModalBg');
const pImg = document.getElementById('pImg');
const pTitle = document.getElementById('pTitle');
const pSubtitle = document.getElementById('pSubtitle');
const pChips = document.getElementById('pChips');
const pActions = document.getElementById('pActions');
const pClose = document.getElementById('pClose');
const lockOverlay = document.getElementById('lockOverlay');
const lockToggle = document.getElementById('lockToggle');
const lockTime = document.getElementById('lockTime');
const lockDate = document.getElementById('lockDate');

function showToast(msg) {
  toastEl.textContent = msg;
  toastEl.classList.add('show');
  if (toastTimer) clearTimeout(toastTimer);
  toastTimer = setTimeout(() => {
    toastEl.classList.remove('show');
  }, 2600);
}

function updateModalBodyState() {
  const anyOpen = !buyModalBg.hidden || !previewModalBg.hidden;
  document.body.classList.toggle('modal-open', anyOpen);
}

function countForCategory(cat) {
  return WALLPAPERS.filter((w) => {
    if (cat === 'All') return true;
    if (cat === 'Unlocked') return isUnlocked(w);
    return w.cat === cat;
  }).length;
}

function updateHeaderStats() {
  const unlockedCount = WALLPAPERS.filter((w) => isUnlocked(w)).length;
  ownedPill.textContent = `Unlocked: ${unlockedCount} / ${WALLPAPERS.length}`;
  resetBtn.hidden = owned.size === 0;
}

function renderTabs() {
  tabsEl.replaceChildren();
  for (const cat of CATEGORIES) {
    const btn = el('button', 'tab-btn');
    btn.type = 'button';
    if (cat === activeCat) btn.classList.add('active');
    btn.setAttribute('aria-pressed', String(cat === activeCat));
    btn.appendChild(document.createTextNode(cat));
    btn.appendChild(el('span', 'tab-count', String(countForCategory(cat))));
    btn.addEventListener('click', () => {
      activeCat = cat;
      renderTabs();
      renderGrid();
    });
    tabsEl.appendChild(btn);
  }
}

function getFilteredList() {
  const q = searchQuery.trim().toLowerCase();
  return WALLPAPERS.filter((w) => {
    const matchesCat =
      activeCat === 'All'
        ? true
        : activeCat === 'Unlocked'
          ? isUnlocked(w)
          : w.cat === activeCat;
    if (!matchesCat) return false;
    if (!q) return true;
    return (
      w.title.toLowerCase().includes(q) ||
      w.cat.toLowerCase().includes(q) ||
      (w.premium ? 'paid premium' : 'free').includes(q)
    );
  });
}

function triggerDownloadOrOpen(wp) {
  if (wp.local) {
    const a = document.createElement('a');
    a.href = wp.img;
    a.download = `${wp.title.toLowerCase().replace(/\s+/g, '-')}.jpg`;
    document.body.appendChild(a);
    a.click();
    a.remove();
    showToast(`Downloading ${wp.title}...`);
  } else {
    window.open(wp.img, '_blank', 'noopener,noreferrer');
  }
}

function openBuyModal(wp) {
  pendingItem = wp;
  mTitle.textContent = wp.title;
  mCat.textContent = `${wp.cat} Collection · ${wp.resolution}`;
  mThumb.src = wp.img;
  mThumb.alt = wp.title;
  mPrice.textContent = `$${wp.price.toFixed(2)}`;
  mMeta.textContent = 'One-time Demo Unlock · 9:16 Vertical';
  mDesc.textContent =
    `මිල: $${wp.price.toFixed(2)} (Demo). Real app එකකදී Google Play Billing / Payment gateway verify වුණාට පසු unlock වේ.`;
  buyModalBg.hidden = false;
  updateModalBodyState();
  mConfirm.focus();
}

function closeBuyModal() {
  pendingItem = null;
  buyModalBg.hidden = true;
  updateModalBodyState();
}

function updateClockPreview() {
  const now = new Date();
  lockTime.textContent = now.toLocaleTimeString('en-GB', {
    hour: '2-digit',
    minute: '2-digit',
    hour12: false,
  });
  lockDate.textContent = now.toLocaleDateString('en-GB', {
    weekday: 'long',
    day: 'numeric',
    month: 'long',
  });
}

function openPreviewModal(wp) {
  previewItem = wp;
  const unlocked = isUnlocked(wp);
  pImg.src = wp.img;
  pImg.alt = wp.title;
  pTitle.textContent = wp.title;
  pSubtitle.textContent = `${wp.cat} Collection`;

  pChips.replaceChildren();
  pChips.appendChild(el('span', 'meta-chip', wp.resolution));
  pChips.appendChild(el('span', 'meta-chip', '9:16 Aspect'));
  pChips.appendChild(
    el('span', 'meta-chip', wp.premium ? (unlocked ? 'Owned' : `$${wp.price.toFixed(2)}`) : 'FREE'),
  );

  pActions.replaceChildren();
  if (unlocked) {
    const primaryBtn = el('button', 'btn btn-dl btn-full');
    primaryBtn.type = 'button';
    primaryBtn.appendChild(wp.local ? downloadIcon(16) : openIcon(16));
    primaryBtn.appendChild(
      document.createTextNode(wp.local ? 'Download Wallpaper' : 'Open Full Image'),
    );
    primaryBtn.addEventListener('click', () => triggerDownloadOrOpen(wp));
    pActions.appendChild(primaryBtn);

    if (wp.local) {
      const openTabBtn = el('a', 'btn btn-secondary btn-full');
      openTabBtn.href = wp.img;
      openTabBtn.target = '_blank';
      openTabBtn.rel = 'noopener noreferrer';
      openTabBtn.appendChild(openIcon(15));
      openTabBtn.appendChild(document.createTextNode('Open in New Tab'));
      pActions.appendChild(openTabBtn);
    }
  } else {
    const buyBtn = el('button', 'btn btn-buy btn-full');
    buyBtn.type = 'button';
    buyBtn.appendChild(lockIcon(15));
    buyBtn.appendChild(document.createTextNode(`Buy to Unlock — $${wp.price.toFixed(2)}`));
    buyBtn.addEventListener('click', () => {
      closePreviewModal();
      openBuyModal(wp);
    });
    pActions.appendChild(buyBtn);
  }

  lockOverlay.hidden = !lockToggle.checked;
  updateClockPreview();
  previewModalBg.hidden = false;
  updateModalBodyState();
  pClose.focus();
}

function closePreviewModal() {
  previewItem = null;
  previewModalBg.hidden = true;
  updateModalBodyState();
}

function renderGrid() {
  const list = getFilteredList();
  gridEl.replaceChildren();

  sectionTitle.textContent =
    activeCat === 'All'
      ? 'All Wallpapers'
      : activeCat === 'Unlocked'
        ? 'Your Unlocked Collection'
        : `${activeCat} Wallpapers`;

  const freeCount = list.filter((w) => !w.premium).length;
  sectionMeta.textContent = `${list.length} item${list.length === 1 ? '' : 's'}${freeCount ? ` · ${freeCount} free` : ''}`;

  if (list.length === 0) {
    const empty = el('div', 'empty-state');
    empty.appendChild(
      el(
        'p',
        null,
        searchQuery.trim()
          ? `No wallpapers match "${searchQuery.trim()}".`
          : 'No unlocked wallpapers in this filter yet.',
      ),
    );
    const resetFilterBtn = el('button', 'btn btn-secondary', 'Show All Wallpapers');
    resetFilterBtn.type = 'button';
    resetFilterBtn.addEventListener('click', () => {
      activeCat = 'All';
      searchQuery = '';
      searchInput.value = '';
      renderTabs();
      renderGrid();
    });
    empty.appendChild(resetFilterBtn);
    gridEl.appendChild(empty);
    return;
  }

  for (const w of list) {
    const unlocked = isUnlocked(w);
    const card = el('article', 'card');

    const thumbBtn = el('button', 'thumb-btn');
    thumbBtn.type = 'button';
    thumbBtn.setAttribute('aria-label', `Preview ${w.title}`);

    const img = el('img', unlocked ? 'thumb-img' : 'thumb-img is-locked');
    img.src = w.img;
    img.alt = w.title;
    img.loading = 'lazy';
    img.addEventListener('error', () => {
      const fallback = el('div', 'thumb-fallback');
      fallback.appendChild(sparkIcon(22));
      fallback.appendChild(el('span', null, w.title));
      img.replaceWith(fallback);
    });
    thumbBtn.appendChild(img);

    const badgeRow = el('div', 'badge-row');
    if (!w.premium) {
      badgeRow.appendChild(el('span', 'badge free', 'FREE'));
    } else if (unlocked) {
      badgeRow.appendChild(el('span', 'badge owned', 'OWNED'));
    } else {
      badgeRow.appendChild(el('span', 'badge', `$${w.price.toFixed(2)}`));
    }
    badgeRow.appendChild(el('span', 'badge res', w.resolution));
    thumbBtn.appendChild(badgeRow);

    if (!unlocked) {
      const lock = el('div', 'lock-overlay');
      const circle = el('div', 'lock-circle');
      circle.appendChild(lockIcon(18));
      lock.appendChild(circle);
      lock.appendChild(el('span', 'lock-label', 'LOCKED'));
      thumbBtn.appendChild(lock);
    }

    thumbBtn.appendChild(
      el('div', 'preview-hint', unlocked ? 'Tap for lock-screen preview' : 'Tap to preview'),
    );
    thumbBtn.addEventListener('click', () => openPreviewModal(w));
    card.appendChild(thumbBtn);

    const body = el('div', 'card-body');
    const info = el('div', 'card-info');
    info.appendChild(el('h3', 'card-title', w.title));

    const meta = el('div', 'card-meta');
    meta.appendChild(el('span', null, w.cat));
    const status = el(
      'span',
      unlocked ? 'status-dot unlocked' : 'status-dot',
      unlocked ? 'Unlocked' : 'Paid',
    );
    meta.appendChild(status);
    info.appendChild(meta);
    body.appendChild(info);

    const actionBtn = el('button', unlocked ? 'btn btn-dl btn-full' : 'btn btn-buy btn-full');
    actionBtn.type = 'button';
    if (unlocked) {
      actionBtn.appendChild(w.local ? downloadIcon(15) : openIcon(15));
      actionBtn.appendChild(document.createTextNode(w.local ? 'Download' : 'Open / Download'));
      actionBtn.addEventListener('click', () => triggerDownloadOrOpen(w));
    } else {
      actionBtn.appendChild(lockIcon(14));
      actionBtn.appendChild(document.createTextNode('Buy to Unlock'));
      actionBtn.addEventListener('click', () => openBuyModal(w));
    }
    body.appendChild(actionBtn);
    card.appendChild(body);
    gridEl.appendChild(card);
  }
}

// Event bindings
mClose.addEventListener('click', closeBuyModal);
mCancel.addEventListener('click', closeBuyModal);
buyModalBg.addEventListener('click', (e) => {
  if (e.target === buyModalBg) closeBuyModal();
});

mConfirm.addEventListener('click', () => {
  if (!pendingItem) return;
  const unlockedTitle = pendingItem.title;
  owned.add(pendingItem.id);
  saveOwned(owned);
  closeBuyModal();
  updateHeaderStats();
  renderTabs();
  renderGrid();
  showToast(`${unlockedTitle} unlocked! දැන් download කළ හැක.`);
});

pClose.addEventListener('click', closePreviewModal);
previewModalBg.addEventListener('click', (e) => {
  if (e.target === previewModalBg) closePreviewModal();
});

lockToggle.addEventListener('change', () => {
  lockOverlay.hidden = !lockToggle.checked;
});

searchInput.addEventListener('input', (e) => {
  searchQuery = e.target.value;
  renderGrid();
});

resetBtn.addEventListener('click', () => {
  owned.clear();
  saveOwned(owned);
  if (activeCat === 'Unlocked') activeCat = 'All';
  updateHeaderStats();
  renderTabs();
  renderGrid();
  showToast('Demo purchases cleared.');
});

document.addEventListener('keydown', (e) => {
  if (e.key === 'Escape') {
    if (!buyModalBg.hidden) closeBuyModal();
    if (!previewModalBg.hidden) closePreviewModal();
  }
});

// PWA Install Prompt & Service Worker
let deferredInstallPrompt = null;
const installBtn = document.getElementById('installBtn');

window.addEventListener('beforeinstallprompt', (e) => {
  e.preventDefault();
  deferredInstallPrompt = e;
  if (installBtn) installBtn.hidden = false;
});

if (installBtn) {
  installBtn.addEventListener('click', async () => {
    if (!deferredInstallPrompt) return;
    deferredInstallPrompt.prompt();
    await deferredInstallPrompt.userChoice;
    deferredInstallPrompt = null;
    installBtn.hidden = true;
  });
}

window.addEventListener('appinstalled', () => {
  deferredInstallPrompt = null;
  if (installBtn) installBtn.hidden = true;
  showToast('Wallpaper Shop installed!');
});

if ('serviceWorker' in navigator) {
  window.addEventListener('load', () => {
    navigator.serviceWorker.register('./sw.js').catch(() => {});
  });
}

// Initial render
updateHeaderStats();
renderTabs();
renderGrid();
