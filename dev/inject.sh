#!/bin/sh
# Erzeugt dev/inject.gen.js: spielt sites/gmail.css in den Playwright-Tab ein
# (ersetzt vorherige Version, setzt html.dm-on). Nutzung im Playwright-MCP:
#   browser_run_code_unsafe { filename: playground/firefox-dark-mode/dev/inject.gen.js }
cd "$(dirname "$0")/.."
css=$(node -e 'process.stdout.write(JSON.stringify(require("fs").readFileSync("sites/gmail.css","utf8")))')
cat > dev/inject.gen.js <<JS
async (page) => {
  await page.evaluate((css) => {
    document.getElementById('dm-dev')?.remove();
    const s = document.createElement('style');
    s.id = 'dm-dev'; s.textContent = css;
    document.documentElement.append(s);
    document.documentElement.classList.add('dm-on');
  }, $css);
  return 'injected';
}
JS
