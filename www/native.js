/* iPhone extras. In a normal browser every function here quietly does nothing. */
const native = (() => {
  const app = window.Capacitor, plugins = app?.Plugins || {}, KEY = 'snake-grove';
  /* iOS may clear web storage when space is short, so progress is also kept in the app's own settings. */
  try {
    if (plugins.Preferences && !localStorage.getItem(KEY)) {
      plugins.Preferences.get({key: KEY}).then(r => {
        if (r?.value && !localStorage.getItem(KEY)) { localStorage.setItem(KEY, r.value); location.reload(); }
      }).catch(() => {});
    }
  } catch {}
  return {
    keep(value) { plugins.Preferences?.set({key: KEY, value}).catch(() => {}); },
    buzz(style) { plugins.Haptics?.impact({style}).catch(() => {}); },
  };
})();
