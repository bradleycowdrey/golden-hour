// Mac App Store screenshots (2880 x 1800), from the real app, on the Cowdrey family's template
// (design/app-store/store-frame.mjs): a dusk-purple ground, a headline, one line, and a MacBook with the app's window.
//
// Run: scripts/build-web.sh && node tests/app-store-mac.mjs [--shots=1,2]   (needs Playwright, as app-store-screens.mjs)
//   -> docs/app-store/mac-N-<slug>.png (RGB, no alpha, as App Store Connect wants them)
//
// The Mac app is the web app in a window whose title bar takes the page's sky colour (mac/Sources), so each window is
// the built web app (docs/) at the window's size at 2x, under a title bar in that colour. The forecast, the places and
// the map are the tests' stand-ins (tests/standin.js): Denver at midday on Tuesday 23 June 2026, a Go evening.
import fs from 'node:fs'; import path from 'node:path'; import http from 'node:http'; import { execSync } from 'node:child_process';
import { createRequire } from 'node:module'; import { fileURLToPath } from 'node:url';
import { compose, desktop, THEMES } from '../design/app-store/store-frame.mjs';
const require = createRequire(import.meta.url);
let pw; try { pw = require('playwright'); } catch { pw = require(path.join(execSync('npm root -g').toString().trim(), 'playwright')); }
const { NOON, DENVER, BOULDER, OSM, NEAR, AGREED, agree, standIn } = require('./standin.js');

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const SITE = path.join(root, 'docs'), OUT = path.join(root, 'docs/app-store');
const ARG = Object.fromEntries(process.argv.slice(2).map((a) => a.replace(/^--/, '').split('=')));
const SHOTS = ARG.shots ? ARG.shots.split(',').map(Number) : null;
const WIN = { w: 1180, h: 836, bar: 28 };   // points
const GO = NOON + 3 * 86400000, CLOCK = 'Tue Jun 23  12:00 PM';   // the menu bar says what the app says
const { forecastBody, airBody, archiveBody } = standIn(12);

const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css', '.svg': 'image/svg+xml', '.png': 'image/png', '.woff2': 'font/woff2', '.tsv': 'text/plain', '.webmanifest': 'application/manifest+json' };
const server = http.createServer((req, res) => {
  const p = decodeURIComponent(req.url.split('?')[0]), file = path.join(SITE, p === '/' ? 'index.html' : p);
  if (!file.startsWith(SITE) || !fs.existsSync(file) || fs.statSync(file).isDirectory()) { res.writeHead(404); return res.end(); }
  res.writeHead(200, { 'content-type': TYPES[path.extname(file)] || 'application/octet-stream' });
  fs.createReadStream(file).pipe(res);
});

const CUR = '.page[aria-current="true"] ';
let browser, BASE;
async function app(w) {
  const ctx = await browser.newContext({ viewport: { width: w, height: WIN.h - WIN.bar }, deviceScaleFactor: 2, colorScheme: 'dark', locale: 'en-US', timezoneId: 'America/Denver', serviceWorkers: 'block',
    userAgent: 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko)' });
  await ctx.addInitScript(() => { window.webkit = { messageHandlers: { goldenHour: { postMessage() {} } } }; });
  await ctx.addInitScript(agree, AGREED);
  await ctx.route(/open-meteo\.com|openfreemap\.org|overpass|photon\.komoot/, (route) => {
    const url = new URL(route.request().url());
    const json = (body) => route.fulfill({ status: 200, contentType: 'application/json', headers: { 'access-control-allow-origin': '*' }, body: JSON.stringify(body) });
    if (url.hostname === 'geocoding-api.open-meteo.com') { const q = url.searchParams.get('name').toLowerCase(); return json({ results: [DENVER, BOULDER].filter((c) => c.name.toLowerCase().startsWith(q)) }); }
    if (url.hostname === 'api.open-meteo.com') return json(forecastBody(url));
    if (url.hostname === 'air-quality-api.open-meteo.com') return json(airBody());
    if (url.hostname === 'archive-api.open-meteo.com') return json(archiveBody());
    if (/overpass/.test(url.hostname)) return json({ elements: /around:300/.test(url.searchParams.get('data') || '') ? NEAR : OSM });
    if (url.hostname === 'tiles.openfreemap.org') return json({ version: 8, sources: {}, layers: [{ id: 'bg', type: 'background', paint: { 'background-color': '#2B4A4A' } }] });
    return route.abort();
  });
  const page = await ctx.newPage();
  page.problems = [];
  page.on('pageerror', (e) => page.problems.push(String(e)));
  await page.clock.setFixedTime(new Date(GO));
  await page.goto(BASE);
  await page.waitForSelector('#view .hero, #view .card');
  await page.click('#view [data-act="add-place"]');
  await page.fill('#q', 'Denv');
  await page.click('.result');
  await page.waitForFunction(() => { const g = window.__gh, d = g && g.DATA[g.S.current]; return g.S.places[0] && g.S.places[0].normals && d && d.spots && typeof d.spots === 'object' && d.near && typeof d.near === 'object'; }, null, { timeout: 15000 });
  await page.waitForFunction((cur) => document.querySelector('.sky .layer.in') && document.querySelector(cur + '.pick .srow'), CUR);
  page.ctx = ctx;
  return page;
}
/** The window: the page under a title bar in the colour the app gives it (mac/Sources/bridge.js). */
async function windowPng(page, w) {
  const png = await page.screenshot();
  const sky = await page.evaluate(() => { const back = document.getElementById('sheetback'), hex = getComputedStyle(document.documentElement).getPropertyValue('--sky-top').trim();
    return `rgb(${[1, 3, 5].map((i) => Math.round(parseInt(hex.substr(i, 2), 16) * (back.hidden ? 1 : 0.45))).join(',')})`; });
  const ctx = await browser.newContext({ viewport: { width: w, height: WIN.h }, deviceScaleFactor: 2 }), p = await ctx.newPage();
  await p.setContent(`<style>*{margin:0}body{background:${sky}}img{display:block;margin-top:${WIN.bar}px;width:100%}</style><img src="data:image/png;base64,${png.toString('base64')}">`);
  const out = await p.screenshot();
  await ctx.close();
  return out;
}

const STORIES = [
  { slug: 'tonight', head: 'Is tonight worth it?', sub: 'When to go, why, and where to watch from.', async shoot() {} },
  { slug: 'plan', head: 'Plan the evening, start to finish.', sub: 'When to leave, and when to head back by dark.',
    w: 860,   // one column, so the evening's times show; beside them the stand-in map is only a blank colour
    async shoot(page) { await page.click(CUR + '.pick [data-act="plan-new"]'); await page.waitForSelector('.planhero'); } },
  { slug: 'places', head: 'Find the best place to watch.', sub: 'Viewpoints, parks and rooftops, with filters.',
    async shoot(page) { await page.click(CUR + '[data-act="spots-all"]'); await page.waitForSelector('.chips'); } },
  { slug: 'tomorrow', head: 'Tomorrow’s light, hour by hour.', sub: 'Golden hour, blue hour, and where the sun sets.',
    async shoot(page) { await page.locator(CUR + 'button.day').nth(1).click(); await page.waitForSelector('#sheet .light'); } },
];

const b64 = (f) => fs.readFileSync(path.join(root, f)).toString('base64');
const FONTS = { fraunces: b64('design/app-store/fraunces.woff2'), instrument: b64('design/app-store/instrument-sans.woff2') };
await new Promise((r) => server.listen(0, '127.0.0.1', r));
BASE = `http://localhost:${server.address().port}/`;
browser = await pw.chromium.launch({ args: ['--use-gl=swiftshader', '--enable-unsafe-swiftshader'] });
fs.mkdirSync(OUT, { recursive: true });
let bad = 0;
for (const [k, story] of STORIES.entries()) {
  if (SHOTS && !SHOTS.includes(k + 1)) continue;
  const w = story.w || WIN.w, page = await app(w);
  await story.shoot(page);
  await page.waitForTimeout(1500);
  const win = await windowPng(page, w);
  if (page.problems.length) { bad++; console.error(`${story.slug}: ${page.problems.join('; ')}`); }
  await page.ctx.close();
  const png = await desktop(browser, { theme: THEMES.goldenhour, app: 'Golden Hour', clock: CLOCK, fonts: FONTS,
    windows: [{ png: win, w, h: WIN.h, chrome: 'none', lights: true }] });
  const file = `mac-${k + 1}-${story.slug}.png`;
  fs.writeFileSync(path.join(OUT, file), await compose(browser, 'mac', { head: story.head, sub: story.sub, png, device: 'macbook', file }, THEMES.goldenhour, FONTS));
  console.log('wrote docs/app-store/' + file);
}
await browser.close();
server.close();
if (bad) process.exit(1);
