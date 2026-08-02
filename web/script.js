(function () {
  const panel = document.getElementById('panel');
  const nameEl = document.getElementById('panel-name');
  const descriptionEl = document.getElementById('panel-description');
  const iconEl = document.getElementById('panel-icon');
  const btnConfirm = document.getElementById('btn-confirm');
  const btnClose = document.getElementById('btn-close');
  const btnCloseX = document.getElementById('btn-close-x');

  const CONFIRM_LABEL_DEFAULT = btnConfirm.textContent;
  const CONFIRM_FEEDBACK_DELAY = 550;

  // Small self-contained icon set, no external assets or icon fonts.
  const ICONS = {
    wrench:
      '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M14.7 6.3a4 4 0 0 0-5.4 5.4L4 17l3 3 5.3-5.3a4 4 0 0 0 5.4-5.4l-2.6 2.6-2-2Z"></path></svg>',
    info:
      '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="9"></circle><line x1="12" y1="11" x2="12" y2="16"></line><circle cx="12" cy="7.6" r="0.6" fill="currentColor" stroke="none"></circle></svg>',
    board:
      '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="4" y="4" width="16" height="12" rx="1.5"></rect><line x1="8" y1="20" x2="16" y2="20"></line><line x1="12" y1="16" x2="12" y2="20"></line></svg>',
    star:
      '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M12 3.5 14.4 9l6 .6-4.5 3.9 1.4 5.9L12 16.4 6.7 19.4l1.4-5.9L3.6 9.6l6-.6Z"></path></svg>',
    check:
      '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><polyline points="5 12.5 10 17 19 7"></polyline></svg>',
  };

  let confirmTimeoutId = null;

  function resourceName() {
    return typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'fivem-interaction-kit';
  }

  function post(endpoint, data) {
    fetch(`https://${resourceName()}/${endpoint}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json; charset=UTF-8' },
      body: JSON.stringify(data || {}),
    }).catch(() => {});
  }

  function resetActions() {
    if (confirmTimeoutId) {
      clearTimeout(confirmTimeoutId);
      confirmTimeoutId = null;
    }
    btnConfirm.disabled = false;
    btnClose.disabled = false;
    btnConfirm.classList.remove('is-confirmed');
    btnConfirm.textContent = CONFIRM_LABEL_DEFAULT;
  }

  function openPanel(data) {
    resetActions();
    nameEl.textContent = data.name || 'Interaction point';
    descriptionEl.textContent = data.description || '';
    iconEl.innerHTML = ICONS[data.icon] || ICONS.info;
    panel.classList.add('visible');
    panel.setAttribute('aria-hidden', 'false');
  }

  function closePanel(notifyClient) {
    if (confirmTimeoutId) {
      clearTimeout(confirmTimeoutId);
      confirmTimeoutId = null;
    }
    panel.classList.remove('visible');
    panel.setAttribute('aria-hidden', 'true');
    if (notifyClient) post('close');
  }

  window.addEventListener('message', (event) => {
    const data = event.data || {};
    if (data.action === 'open') {
      openPanel(data);
    } else if (data.action === 'close') {
      closePanel(false);
    }
  });

  btnConfirm.addEventListener('click', () => {
    if (btnConfirm.disabled) return;

    post('confirm');

    btnConfirm.disabled = true;
    btnClose.disabled = true;
    btnConfirm.classList.add('is-confirmed');
    btnConfirm.innerHTML = `<span class="btn-icon-inline">${ICONS.check}</span>Confirmed`;

    confirmTimeoutId = setTimeout(() => {
      closePanel(false);
    }, CONFIRM_FEEDBACK_DELAY);
  });

  btnClose.addEventListener('click', () => {
    if (btnClose.disabled) return;
    closePanel(true);
  });

  btnCloseX.addEventListener('click', () => closePanel(true));

  document.addEventListener('keyup', (event) => {
    if (event.key === 'Escape' && panel.classList.contains('visible')) {
      closePanel(true);
    }
  });
})();
