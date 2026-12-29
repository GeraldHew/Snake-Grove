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
  /* Apple's Game Center: world and friends rankings. These ids must match App Store Connect exactly. */
  const gc = plugins.GameCenter, BOARDS = {0: 'com.snakegrove.endless.easy', 1: 'com.snakegrove.endless.medium', 2: 'com.snakegrove.endless.hard', stars: 'com.snakegrove.stars',
    a0: 'com.snakegrove.arena.easy', a1: 'com.snakegrove.arena.medium', a2: 'com.snakegrove.arena.hard'};
  return {
    ranked: !!gc,
    listed: !!gc,   /* the world top 10 inside the game */
    /* resolves to true once the player is signed in */
    join() { return gc ? gc.signIn({}).then(r => !!r?.signedIn).catch(() => false) : Promise.resolve(false); },
    rank(board, score) { if (gc && score > 0) gc.submit({id: BOARDS[board], score}).catch(() => {}); },
    /* resolves to false when the player is not signed in */
    ranking(board) { return gc ? gc.show({id: BOARDS[board]}).then(() => true).catch(() => false) : Promise.resolve(false); },
    /* the world top 10: {entries, mine}, or {why: 'signin' | 'failed'} */
    top(board) {
      if (!gc) return Promise.resolve({why: 'failed'});
      const wait = new Promise(done => setTimeout(done, 12000, {why: 'failed'}));
      const load = Promise.resolve().then(() => gc.top({id: BOARDS[board]})).then(r => ({entries: r?.entries || [], mine: r?.mine})).catch(e => ({why: e?.code === 'SIGNIN' ? 'signin' : 'failed'}));
      return Promise.race([load, wait]);
    },
    keep(value) { plugins.Preferences?.set({key: KEY, value}).catch(() => {}); },
    /* eat: one firm tap. combo: two. treat: Apple's "success" pattern. crash: Apple's "error" pattern. */
    buzz(kind) {
      const h = plugins.Haptics;
      if (!h) { navigator.vibrate?.({eat: 35, combo: [35, 45, 45], treat: [30, 40, 70], crash: 180}[kind]); return; }
      const tap = () => h.impact({style: 'HEAVY'}).catch(() => {});
      if (kind === 'treat') h.notification({type: 'SUCCESS'}).catch(() => {});
      else if (kind === 'crash') h.notification({type: 'ERROR'}).catch(() => {});
      else { tap(); if (kind === 'combo') setTimeout(tap, 90); }
    },
  };
})();
