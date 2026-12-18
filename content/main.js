// Schaltet den Dark Mode per Klasse am <html> an/aus.
// Die Regeln selbst stehen in sites/<seite>.css und greifen nur unter html.dm-on.
(() => {
  // Der Filter am Top-Dokument invertiert eingebettete Frames schon mit.
  // Im Frame also nicht nochmal invertieren (sonst wieder hell), sondern nur
  // Bilder zurückdrehen (Klasse dm-frame statt dm-on).
  const cls = window.top === window ? 'dm-on' : 'dm-frame';
  const root = document.documentElement;
  const apply = (on) => root.classList.toggle(cls, on);

  browser.storage.local.get({ enabled: true }).then(({ enabled }) => apply(enabled));
  browser.storage.onChanged.addListener((changes, area) => {
    if (area === 'local' && 'enabled' in changes) apply(changes.enabled.newValue);
  });
})();
