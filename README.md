# Dark Mode (Firefox-Extension)

Dark Mode für Webseiten, die keinen eigenen haben. Erste Zielseite: Gmail.

## Aufbau
- `manifest.json` – MV3, Content Script nur für `mail.google.com`
- `content/main.js` – setzt `html.dm-on` je nach Schalter (`storage.local.enabled`)
- `sites/gmail.css` – Regeln für Gmail (nur unter `html.dm-on`)
- `popup/` – An/Aus-Schalter

## Testen
`about:debugging#/runtime/this-firefox` → „Temporäres Add-on laden“ → `manifest.json`
oder `npx web-ext run --start-url https://mail.google.com`
