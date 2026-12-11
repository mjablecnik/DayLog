// Renders every mockup phone of the Energy module preview to PNG, in the light and
// the dark theme, into renders/<theme>/<NN-name>.png. The PNGs are the visual
// reference of the Energy module spec and the check during development.
//
// Run from the DayLog project root (Playwright comes from a sibling project,
// Chromium is pre-installed in the sandbox; never run `playwright install`):
//   NODE_PATH=../WorkLog/node_modules node .design/energy-preview/render.mjs
// Set CHROMIUM_PATH when the pre-installed Chromium lives elsewhere.
import { createRequire } from 'node:module';
import { mkdirSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const require = createRequire(import.meta.url);
const { chromium } = require('playwright');

const here = dirname(fileURLToPath(import.meta.url));
const themes = ['dark', 'light'];

const executablePath = process.env.CHROMIUM_PATH ?? '/opt/playwright-browsers/chromium-1255/chrome-linux64/chrome';
const browser = await chromium.launch({ executablePath });
const context = await browser.newContext({ viewport: { width: 1400, height: 900 }, deviceScaleFactor: 2.7 });
const page = await context.newPage();
await page.goto(pathToFileURL(join(here, 'index.html')).href);
await page.waitForLoadState('load');
await page.waitForTimeout(1500);
const names = await page.$$eval('[data-render]', (els) => els.map((el) => el.dataset.render));
for (const theme of themes) {
  await page.evaluate((t) => { document.getElementById('mocks').dataset.app = t; }, theme);
  const dir = join(here, 'renders', theme);
  mkdirSync(dir, { recursive: true });
  for (const name of names) {
    await page.locator(`[data-render="${name}"]`).screenshot({ path: join(dir, `${name}.png`) });
  }
}
console.log(`${names.length} mockups x ${themes.length} themes`);
await browser.close();
