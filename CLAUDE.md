# Dark Mode (Firefox-Extension)

Dark Mode für Webseiten ohne eigenen. Bisher nur Gmail (`mail.google.com`). Schwester-Projekt: `DasHasan/firefox-vim-keys`
(gleiches Release-Verfahren).

## Funktionsweise
- `content/main.js` setzt am `<html>` die Klasse `dm-on` (Top-Dokument) bzw. `dm-frame` (eingebettete Frames), gesteuert
  über `storage.local.enabled` (Popup-Schalter, Standard an)
- `sites/gmail.css`: Ansatz **Filter-Invertierung**: `html.dm-on { filter: invert(0.92) hue-rotate(180deg) }`, Bilder
  werden zurückgedreht. Wichtige Erkenntnisse:
  - Der Filter am Top-Dokument invertiert eingebettete Frames mit. In Frames darum **nicht** nochmal invertieren (sonst
    wieder hell, z. B. Drive-Freigabe-Mails), dort nur Bilder zurückdrehen (`dm-frame`)
  - Dynamische Mails (AMP) liegen in `mail.google.com/dynamic-email/…` → darin ein `data:`-Frame. Damit das Skript dort
    läuft: `match_origin_as_fallback` + `match_about_blank` im Manifest
  - Gmail-Icons sind oft `<img src="cleardot.gif">` mit Hintergrund-Sprite (z. B. Chevrons Neuere/Ältere): nicht
    zurückdrehen, sondern `brightness(0.3)`, damit sie danach weiß sind
  - Gmail-Logo: Googles Dark-Variante `logo_gmail_lockup_dark_1x_r5.png` per `content: url()`
  - Overlays von Vim Keys (`vim-keys-*`-Elemente) mit `!important` zurückdrehen (sie setzen `all:initial` inline)

## Entwickeln
- `npx web-ext run --start-url https://mail.google.com` (lädt bei Dateiänderung neu, Tab danach mit F5 neu laden)
- Analyse im gemeinsamen Playwright-Firefox: `dev/inject.sh` erzeugt `dev/inject.gen.js`, einspielen per
  `browser_run_code_unsafe { filename: …/dev/inject.gen.js }`. Spielt nur ins Top-Dokument ein, Frames bei Bedarf von Hand
- Unsignierte Extensions lädt der Playwright-Firefox **nicht** (`.xpi` in `extensions/` wird beim Start gelöscht,
  `xpinstall.signatures.required=false` greift nicht). Nur signierte Releases dort installierbar

## Veröffentlichen (auf dem Rechner mit AMO-Zugang)
Einmalig:
1. AMO-API-Schlüssel als Repo-Secrets setzen (interaktiv, nicht per Pipe):
   `gh secret set AMO_JWT_ISSUER -R DasHasan/firefox-dark-mode` und `gh secret set AMO_JWT_SECRET -R DasHasan/firefox-dark-mode`
   (gleiche Schlüssel wie bei firefox-vim-keys)

Pro Version:
1. `version` in `manifest.json` erhöhen (erste Version: 0.1.0, steht schon drin), committen, pushen
2. `git tag v<version> && git push origin v<version>`
3. Action `.github/workflows/amo.yml` packt, reicht per `web-ext sign --channel=unlisted` bei AMO ein (beim ersten Mal
   legt AMO das Add-on mit der ID `dark-mode@firefox-extensions.local` neu an), wartet auf die Signatur (ca. 5 Min.)
   und legt das GitHub-Release mit `dark-mode-<v>.xpi` und `updates.json` an. Verfolgen: `gh run watch`
4. Installieren: `.xpi` aus dem Release in Firefox öffnen. Danach Updates automatisch über `update_url`
   (**funktioniert nur, wenn das Repo öffentlich ist**, Release-Downloads privater Repos brauchen Login)
5. Optional für Playwright: signierte `.xpi` nach `~/.playwright-login/profile/extensions/dark-mode@firefox-extensions.local.xpi`
   kopieren, `systemctl --user restart playwright-mcp`

Fallback von Hand: AMO-Entwicklerecke → Neues Add-on/Neue Version, „Selbständig“, Zip aus
`zip -r ext.zip manifest.json content sites popup icons`.

## Stand (18.12.2026)
- 0.1.0: Gmail per Filter-Invertierung, getestet in `web-ext run` (Firefox 162): Mails inkl. Drive-Freigaben, Chevrons,
  Logo, Avatare in Frames, Vim-Keys-Hints. Released 18.12.2026 (AMO unlisted, GitHub-Release), Repo öffentlich
- Offen: weitere Seiten (`sites/<seite>.css` + Eintrag in `content_scripts`), Feinschliff Kontraste
