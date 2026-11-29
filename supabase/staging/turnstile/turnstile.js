(() => {
  const statusElement = document.querySelector('#status');
  const sitekey = new URL(location.href).searchParams.get('sitekey');

  function reportFailure() {
    statusElement.textContent = 'Verifikasi gagal. Tutup jendela ini dan coba lagi.';
  }

  if (!sitekey || !/^[A-Za-z0-9_-]+$/.test(sitekey)) {
    reportFailure();
    return;
  }
  const script = document.createElement('script');
  script.src = 'https://challenges.cloudflare.com/turnstile/v0/api.js?render=explicit';
  script.onerror = reportFailure;
  script.onload = () => {
    try {
      statusElement.textContent = '';
      window.turnstile.render('#challenge', {
        sitekey,
        language: 'id',
        size: 'flexible',
        callback: (token) => {
          statusElement.textContent = 'Verifikasi selesai.';
          window.LaurumTurnstile?.postMessage(token);
        },
        'error-callback': reportFailure,
      });
    } catch (_) {
      reportFailure();
    }
  };
  document.head.appendChild(script);
})();
