// Drives the web build like a user and saves a screenshot of every screen,
// plus (with --video) a ~30 s screen recording.
//
//   flutter build web --release --no-web-resources-cdn
//   (cd build/web && python3 -m http.server 8765) &
//   node tool/capture/capture.mjs --out docs/screenshots [--video]
//
// Needs `npm i playwright` and a Chromium (set CHROME_PATH to use your own).
import { chromium } from 'playwright';
import fs from 'node:fs';
import path from 'node:path';

const args = process.argv.slice(2);
const outDir = args.includes('--out') ? args[args.indexOf('--out') + 1] : 'docs/screenshots';
const video = args.includes('--video');
const url = process.env.APP_URL ?? 'http://localhost:8765/';
fs.mkdirSync(outDir, { recursive: true });

const browser = await chromium.launch({ executablePath: process.env.CHROME_PATH || undefined });
const ctx = await browser.newContext({
  viewport: { width: 390, height: 844 },
  deviceScaleFactor: video ? 2 : 3,
  isMobile: true,
  hasTouch: true,
});
const page = await ctx.newPage();

// Video: record Chrome's screencast frames with timestamps; ffmpeg joins them.
const frames = [];
let cdp;
if (video) {
  fs.mkdirSync(path.join(outDir, 'frames'), { recursive: true });
  cdp = await ctx.newCDPSession(page);
  cdp.on('Page.screencastFrame', async ({ data, metadata, sessionId }) => {
    const file = path.join(outDir, 'frames', `f${String(frames.length).padStart(5, '0')}.jpg`);
    fs.writeFileSync(file, Buffer.from(data, 'base64'));
    frames.push({ file, t: metadata.timestamp });
    await cdp.send('Page.screencastFrameAck', { sessionId }).catch(() => {});
  });
  await cdp.send('Page.startScreencast', { format: 'jpeg', quality: 85, everyNthFrame: 1 });
}
// In video mode the pauses are shorter so the recording stays around 30 s.
const wait = (ms) => page.waitForTimeout(video ? Math.round(ms * 0.55) : ms);
const realWait = (ms) => page.waitForTimeout(ms);
const shot = async (name) => {
  if (!video) await page.screenshot({ path: path.join(outDir, `${name}.png`) });
  console.log('✓', name);
};

/** Click a Flutter semantics node by its accessible name (exact or prefix). */
async function tap(name, { prefix = false, role } = {}) {
  const byLabel = page.locator(
    prefix ? `flt-semantics[aria-label^="${name}"]` : `flt-semantics[aria-label="${name}"]`,
  );
  const target = (await byLabel.count()) ? byLabel.first() : page.getByRole(role ?? 'button', { name, exact: !prefix }).first();
  await target.click();
}

async function openSettings() {
  await page.getByRole('button', { name: /^(Settings|সেটিংস)$/ }).first().click();
  await wait(700);
}
async function closeSheet() {
  await page.mouse.click(195, 30);
  await wait(600);
}
async function toggle(label) {
  await page.getByRole('switch', { name: label }).or(page.getByRole('checkbox', { name: label })).first().click();
  await wait(250);
}

await page.goto(url);
await wait(1500);
await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
await wait(1000);
await shot('01_loading_skeleton');

await realWait(4200); // the brief's 5 s mock delay, shown in full
await shot('02_notices');

// Faster demo from here on.
await openSettings();
await page.getByRole('button', { name: '0.5 s' }).or(page.getByText('0.5 s')).first().click();
await wait(300);
if (!video) await shot('10_settings_and_demo_controls');
await closeSheet();

await tap('Unread. Exam routine published', { prefix: true });
await wait(900);
await shot('03_notice_opened_in_place');

// Save failed → rollback + Retry snackbar.
await openSettings();
await toggle('Fail next save');
await closeSheet();
await tap('Unread. Class rescheduled', { prefix: true });
await wait(1400);
await shot('04_save_failed_rollback');
await page.getByRole('button', { name: 'RETRY' }).first().click().catch(() => {});
await wait(1200);

// Unread filter and "all caught up".
const unreadChip = () => page.getByRole('button', { name: /^Unread\s*\d*$/ }).first();
const allChip = () => page.getByRole('button', { name: /^All$/ }).first();
await unreadChip().click();
await wait(700);
await shot('05_unread_filter');
await allChip().click();
await wait(400);
await tap('Mark all read');
await wait(1500);
await unreadChip().click();
await wait(800);
await shot('06_all_caught_up');
await allChip().click();
await wait(500);

// Swipe to toggle read with Undo.
const card = page.getByRole('button', { name: /^Read\. Exam reminder/ }).first();
const box = await card.boundingBox().catch(() => null);
if (box) {
  await page.mouse.move(box.x + box.width * 0.85, box.y + box.height / 2);
  await page.mouse.down();
  await page.mouse.move(box.x + box.width * 0.15, box.y + box.height / 2, { steps: 12 });
  await page.mouse.up();
  await wait(1300);
  await shot('07_swipe_with_undo');
  await page.getByRole('button', { name: 'Undo' }).first().click().catch(() => {});
  await wait(1200);
}

// Bangla.
await openSettings();
await page.getByText('বাংলা').first().click();
await wait(900);
await closeSheet();
await shot('08_bangla');

// Dark mode (back to English).
await openSettings();
await page.getByText('English').first().click();
await wait(500);
await page.getByText('Dark').first().click();
await wait(700);
if (!video) await shot('11_settings_dark');
await closeSheet();
await wait(800);
await shot('09_dark_mode');

// Empty state, then error state (offline), then Retry after reconnecting.
await openSettings();
await page.getByText('Light').first().click();
await wait(400);
if (!video) {
  await toggle('Empty API response');
  await page.getByText('Reset demo data').first().click();
  await wait(1500);
  await shot('12_empty_state');

  await realWait(5000); // let the "Demo data reset" snackbar go away
  await openSettings();
  await toggle('Empty API response');
}
await toggle('Simulate offline');
await page.getByText('Reset demo data').first().click();
await wait(1500);
await shot('13_error_state');

await realWait(video ? 4200 : 5000);
await openSettings();
await toggle('Simulate offline');
await closeSheet();
await tap('Retry');
await wait(1500);
await shot('14_after_retry');

if (video) {
  await wait(1000);
  await cdp.send('Page.stopScreencast');
  // ffconcat list: each frame shown until the next one arrived.
  const lines = ['ffconcat version 1.0'];
  frames.forEach((f, i) => {
    const next = frames[i + 1]?.t ?? f.t + 0.5;
    lines.push(`file '${path.resolve(f.file)}'`, `duration ${Math.max(next - f.t, 0.001).toFixed(3)}`);
  });
  lines.push(`file '${path.resolve(frames.at(-1).file)}'`);
  fs.writeFileSync(path.join(outDir, 'frames.ffconcat'), lines.join('\n'));
  console.log('frames:', frames.length, 'seconds:', (frames.at(-1).t - frames[0].t).toFixed(1));
}
await ctx.close();
await browser.close();
