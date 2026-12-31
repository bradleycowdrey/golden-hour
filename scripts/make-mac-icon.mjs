// Draws the Mac app's icon at its ten sizes from web/icon.svg: macOS's tile, an 824-point body with rounded corners on
// a 1024 canvas, and a soft shadow. Run from anywhere: node scripts/make-mac-icon.mjs (needs Playwright).
import fs from 'node:fs'; import path from 'node:path'; import { execSync } from 'node:child_process';
import { createRequire } from 'node:module'; import { fileURLToPath } from 'node:url';
const require = createRequire(import.meta.url);
let pw; try { pw = require('playwright'); } catch { pw = require(path.join(execSync('npm root -g').toString().trim(), 'playwright')); }
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const out = path.join(root, 'mac/Resources/Assets.xcassets/AppIcon.appiconset');
const svg = `data:image/svg+xml;base64,${fs.readFileSync(path.join(root, 'web/icon.svg')).toString('base64')}`;
const browser = await pw.chromium.launch();
for (const [pt, scale] of [16, 32, 128, 256, 512].flatMap((s) => [[s, 1], [s, 2]])) {
  const px = pt * scale, k = px / 1024;
  const page = await browser.newPage({ viewport: { width: px, height: px }, deviceScaleFactor: 1 });
  await page.setContent(`<style>*{margin:0}body{background:none}img{position:absolute;left:${100 * k}px;top:${100 * k}px;width:${824 * k}px;height:${824 * k}px;filter:drop-shadow(0 ${10 * k}px ${10 * k}px rgba(0,0,0,.3))}</style><img src="${svg}">`);
  await page.locator('img').evaluate((i) => i.decode());
  await page.screenshot({ path: path.join(out, `icon_${pt}x${pt}${scale === 2 ? '@2x' : ''}.png`), omitBackground: true });
  await page.close();
}
await browser.close();
