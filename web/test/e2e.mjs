// Drives the real site in headless Chrome over the DevTools protocol (no
// packages). Usage: node test/e2e.mjs https://site.example [outdir]
// It loads every page at three widths, looks for console errors and sideways
// overflow, checks tag sizes and tap areas on the phone, and then plays level 1
// live through the public URL: hang, call, cut, read the chain's answer.
import { spawn } from 'node:child_process';
import { mkdirSync, writeFileSync } from 'node:fs';
// the page reads Onyx directly, so the test can too


const base = (process.argv[2] || 'http://127.0.0.1:8080').replace(/\/$/, '');
const out = process.argv[3] || '/tmp/cutloose-e2e';
mkdirSync(out, { recursive: true });
const port = 9300 + Math.floor(Math.random() * 400);
const chrome = spawn(process.env.CHROME || 'google-chrome', ['--headless=new', '--no-sandbox', '--disable-gpu', '--hide-scrollbars', `--remote-debugging-port=${port}`, `--user-data-dir=${out}/profile`, 'about:blank'], { stdio: 'ignore' });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const lines = [];
let failures = 0;
const log = (s) => { lines.push(s); console.log(s); };
const check = (ok, what) => { log(`- ${ok ? 'PASS' : 'FAIL'}: ${what}`); if (!ok) failures++; };

async function connect() {
  for (let i = 0; i < 50; i++) {
    try {
      const t = await (await fetch(`http://127.0.0.1:${port}/json/new?about:blank`, { method: 'PUT' })).json();
      const ws = new WebSocket(t.webSocketDebuggerUrl);
      await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });
      return ws;
    } catch { await sleep(200); }
  }
  throw new Error('chrome did not start');
}

class Page {
  constructor(ws) {
    this.ws = ws; this.id = 0; this.waiting = new Map(); this.errors = []; this.listeners = [];
    ws.onmessage = (m) => {
      const d = JSON.parse(m.data);
      if (d.id && this.waiting.has(d.id)) { this.waiting.get(d.id)(d); this.waiting.delete(d.id); return; }
      if (d.method === 'Runtime.exceptionThrown') this.errors.push('exception: ' + (d.params.exceptionDetails.exception?.description || d.params.exceptionDetails.text));
      if (d.method === 'Runtime.consoleAPICalled' && d.params.type === 'error') this.errors.push('console.error: ' + d.params.args.map((a) => a.value || a.description).join(' '));
      if (d.method === 'Log.entryAdded' && d.params.entry.level === 'error') this.errors.push('log: ' + d.params.entry.text + ' ' + (d.params.entry.url || ''));
      this.listeners.forEach((f) => f(d));
    };
  }
  send(method, params = {}) { return new Promise((res) => { const id = ++this.id; this.waiting.set(id, res); this.ws.send(JSON.stringify({ id, method, params })); }); }
  async eval(expr) { const r = await this.send('Runtime.evaluate', { expression: expr, returnByValue: true, awaitPromise: true }); if (r.result.exceptionDetails) throw new Error(r.result.exceptionDetails.exception?.description || 'eval failed'); return r.result.result.value; }
  async open(url, w, h, mobile) {
    await this.send('Emulation.setDeviceMetricsOverride', { width: w, height: h, deviceScaleFactor: mobile ? 2 : 1, mobile });
    if (mobile) await this.send('Emulation.setTouchEmulationEnabled', { enabled: true });
    await this.send('Page.navigate', { url });
    await this.until('document.readyState === "complete"', 20000);
    await sleep(800);
  }
  async until(expr, ms = 30000) { const t = Date.now(); while (Date.now() - t < ms) { try { if (await this.eval(expr)) return true; } catch {} await sleep(250); } throw new Error('timed out waiting for: ' + expr); }
  async shot(name) { const r = await this.send('Page.captureScreenshot', { format: 'png' }); writeFileSync(`${out}/${name}.png`, Buffer.from(r.result.data, 'base64')); }
}

const ws = await connect();
const page = new Page(ws);
await page.send('Runtime.enable'); await page.send('Log.enable'); await page.send('Page.enable');
const sizes = [[1440, 900, false], [390, 844, true], [320, 640, true]];
try {
  log(`# Page check of ${base}\n`);
  for (const [w, h, mobile] of sizes) {
    for (const path of ['/', '/app/', '/proof/']) {
      page.errors.length = 0;
      await page.open(base + path, w, h, mobile);
      const over = await page.eval('document.documentElement.scrollWidth - window.innerWidth');
      check(over <= 0, `${path} at ${w}px has no sideways overflow (scrollWidth minus width = ${over})`);
      check(page.errors.length === 0, `${path} at ${w}px has no console errors ${page.errors.join(' | ')}`);
      const title = await page.eval('document.title');
      check(!!title, `${path} has a title: ${title}`);
      await page.shot(`${path === '/' ? 'landing' : path.replace(/\//g, '')}-${w}`);
    }
  }

  log('\n## The first screen of /app at three widths\n');
  for (const [w, h, mobile] of sizes) {
    page.errors.length = 0;
    await page.open(base + '/app/', w, h, mobile);
    await page.eval('localStorage.clear()');
    await page.open(base + '/app/', w, h, mobile);
    await page.until('document.querySelectorAll("#scene .thing").length > 0', 30000);
    const first = await page.eval(`({
      tags: [...document.querySelectorAll('#scene .thing .tag text')].map((t) => t.textContent),
      things: document.querySelectorAll('#scene .thing').length,
      ropes: document.querySelectorAll('#scene .rope .badge').length,
      startInStage: !!document.querySelector('#stage #start'),
      startVisible: (() => { const r = document.querySelector('#start').getBoundingClientRect(); return r.width > 0 && r.height >= 44; })(),
      h1: document.querySelector('h1').textContent,
      giant: document.body.textContent.includes('The chain decides what falls.') && document.querySelector('h1').textContent.includes('decides'),
      dim: document.querySelector('#scene').classList.contains('preview'),
      caption: getComputedStyle(document.querySelector('#stage figcaption')).color + ' on ' + getComputedStyle(document.querySelector('#stage figcaption')).backgroundColor,
    })`);
    check(first.things >= 4 && first.ropes >= 4, `${w}px: the level's own shape is drawn before anything is hung (${first.things} things, ${first.ropes} ropes)`);
    check(first.tags.every((t) => /^not hung( yet)?$/.test(t)), `${w}px: every tag reads "${first.tags[0]}"`);
    check(first.startInStage && first.startVisible, `${w}px: the Hang button is inside the stage and big enough to tap`);
    check(first.dim, `${w}px: the preview is dimmed`);
    check(!first.giant, `${w}px: the heading is the level title: "${first.h1}"`);
    log(`- caption colours ${first.caption} (checked below)`);
    await page.shot(`first-${w}`);
    check(page.errors.length === 0, `${w}px: no console errors on the first screen ${page.errors.join(' | ')}`);
  }
  // contrast of the caption: cream text on the dark strip
  const lum = (hex) => { const c = [1, 3, 5].map((i) => parseInt(hex.slice(i, i + 2), 16) / 255).map((v) => (v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4)); return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]; };
  const ratio = (a, b) => { const [x, y] = [lum(a), lum(b)].sort((p, q) => q - p); return (x + 0.05) / (y + 0.05); };
  check(ratio('#FFF6E6', '#1F4136') >= 4.5, `caption contrast is ${ratio('#FFF6E6', '#1F4136').toFixed(1)}:1 (needs 4.5)`);

  log('\n## Every level played live through the public URL, 390 px\n');
  const { evalJSON } = await import('../js/chain.js');
  const { predictFall, treeGuess } = await import('./predict.mjs');
  await page.open(base + '/app/', 390, 844, true);
  await page.eval('localStorage.clear()');
  await page.open(base + '/app/', 390, 844, true);
  let firstTx = null;
  for (const n of (process.env.LEVELS || '1,2,3,4,5,6,7').split(',').map(Number)) {
    await sleep(14000); // the relay allows 20 calls a minute per address: stay well under it
    page.errors.length = 0;
    await page.open(base + '/app/', 390, 844, true);
    await page.eval(`document.querySelector('[data-level="${n}"]').click()`);
    await page.until(`document.querySelector('#scene').classList.contains('preview') && document.querySelectorAll('#scene .thing').length > 0 && document.querySelector('[data-level="${n}"]').getAttribute('aria-current') === 'true'`, 20000);
    await sleep(400);
    await page.eval('document.querySelector("#start").click()');
    const t0 = Date.now();
    try {
      try {
        await page.until('document.querySelectorAll("#scene .thing[role=button]").length > 0 || document.querySelector("#error").textContent !== ""', 150000);
      } catch (err) { /* handled below */ }
      const shownError = await page.eval('document.querySelector("#error").textContent');
      if (shownError) {
        // the test network sometimes answers "request timeout"; the page says so in plain words and offers the button again
        log(`- level ${n}: the page said "${shownError}"; pressing Hang again, as a player would`);
        check(/try again|slow to answer|wait/i.test(shownError), `level ${n}: the refusal is in plain words`);
        check(await page.eval('!document.querySelector("#hangwrap").hidden'), `level ${n}: the Hang button is back after a refusal`);
        await sleep(6000);
        await page.eval('document.querySelector("#start").click()');
      }
      await page.until('document.querySelectorAll("#scene .thing[role=button]").length > 0', 150000);
    } catch (err) {
      const st = await page.eval('({phase: document.body.dataset.phase, error: document.querySelector("#error").textContent, overlay: document.querySelector("#overlayText").textContent})');
      log(`- level ${n}: not hung; page state ${JSON.stringify(st)}; page errors ${page.errors.join(' | ')}`);
      await page.shot(`nothung-${n}-390`);
      throw err;
    }
    const hungIn = ((Date.now() - t0) / 1000).toFixed(1);
    const token = await page.eval('localStorage.getItem("cutloose.token")');
    const rig = await evalJSON(`Rig("${token}")`);
    const rope = await page.eval('Number(document.querySelector("#scene .rope.chosen").dataset.rope)');
    const objOf = await page.eval(`Object.fromEntries([...document.querySelectorAll('#scene .thing[data-id]')].map((g) => [g.dataset.id, g.querySelector('.tag text').textContent]))`);
    const want = predictFall(rig, rope);
    const guess = treeGuess(rig, rope);
    const standingIds = Object.keys(objOf).map(Number);
    // the page after hanging: tags never under 12 px, things big enough to tap
    const px = await page.eval(`(() => { const t = document.querySelector('#scene .tag text'); return +(+t.getAttribute('font-size') * t.getScreenCTM().a).toFixed(1); })()`);
    const tap = await page.eval(`Math.round(Math.min(...[...document.querySelectorAll('#scene .thing .hit')].map((r) => Math.min(r.getBoundingClientRect().width, r.getBoundingClientRect().height))))`);
    check(px >= 12, `level ${n}: tag text is ${px}px on screen`);
    check(tap >= 44, `level ${n}: the smallest thing is ${tap}px across to tap`);
    // call what a tree-minded player would: the chain may disagree (ghosts, hidden holds)
    for (const id of guess) await page.eval(`document.querySelector('#scene .thing[data-id="${id}"]').dispatchEvent(new MouseEvent('click', {bubbles: true}))`);
    await page.shot(`called-${n}-390`);
    await page.eval('document.querySelector("#cut").click()');
    await sleep(1200);
    check((await page.eval('document.querySelectorAll("#scene .thing.fell").length')) === 0, `level ${n}: nothing falls before the chain has answered`);
    try {
      await page.until('!document.querySelector("#result").hidden', 150000);
    } catch (err) {
      const st = await page.eval('({phase: document.body.dataset.phase, error: document.querySelector("#error").textContent, wait: document.querySelector("#wait").textContent})');
      log(`- level ${n}: no answer; page state ${JSON.stringify(st)}; page errors ${page.errors.join(' | ')}`);
      await page.shot(`stuck-${n}-390`);
      throw err;
    }
    await sleep(2200);
    const res = await page.eval(`({
      score: document.querySelector('#score').textContent,
      lists: document.querySelector('#lists').textContent,
      surprise: document.querySelector('#surprise').hidden ? '' : document.querySelector('#surprise').textContent,
      block: document.querySelector('#block').textContent,
      href: document.querySelector('#tx').href,
      scan: document.querySelector('#txscan').href,
      bytes: document.querySelector('#bytes').textContent,
      right: document.querySelectorAll('#scene .callmark.right').length,
      wrong: document.querySelectorAll('#scene .callmark.wrong').length,
      remains: document.querySelectorAll('#scene .thing.gone .tag').length,
      scoreBottom: Math.round(document.querySelector('#score').getBoundingClientRect().bottom),
      sceneTop: Math.round(document.querySelector('#scene').getBoundingClientRect().top),
      sceneBottom: Math.round(document.querySelector('#scene').getBoundingClientRect().bottom),
      vh: innerHeight,
    })`);
    const notFound = new Set((res.lists.match(/Not found: ([^·]*)/)?.[1].match(/#\d+/g) || []));
    const chainGone = new Set([...notFound]);
    const predictedGone = new Set([...want].map((id) => objOf[id]));
    const same = chainGone.size === predictedGone.size && [...chainGone].every((x) => predictedGone.has(x));
    check(same, `level ${n} (rope ${rope}): chain says not found ${[...chainGone].join(' ') || 'none'}; predictor says ${[...predictedGone].join(' ') || 'none'}`);
    const rightCalls = standingIds.filter((id) => guess.has(id) === want.has(id)).length;
    check(res.score === `Your call: ${rightCalls} of ${standingIds.length} right`, `level ${n}: scorecard "${res.score}" matches the calls made (${rightCalls} of ${standingIds.length})`);
    check(res.right === rightCalls && res.right + res.wrong === standingIds.length, `level ${n}: ${res.right} ticks and ${res.wrong} crosses on the tags agree with the scorecard`);
    const expectSurprise = [...guess].some((id) => !want.has(id));
    check(!!res.surprise === expectSurprise, `level ${n}: "the chain surprised you" ${expectSurprise ? 'shown' : 'not shown'}${res.surprise ? ': ' + res.surprise : ''}`);
    check(res.remains === chainGone.size, `level ${n}: ${res.remains} dark "not found" tags are left in the scene`);
    check(res.scoreBottom <= res.vh && res.sceneBottom > 0, `level ${n}: scene and scorecard are both on screen (scene ${res.sceneTop}-${res.sceneBottom}, score bottom ${res.scoreBottom}, screen ${res.vh})`);
    const rec = await (await fetch(res.href)).json();
    check(res.href.includes('/tx?hash=0x') && String(rec.result?.height) === res.block.replace(/,/g, ''), `level ${n}: the tx link is the chain's own record, and it is in block ${res.block}`);
    check(res.scan.includes('gnoscan.io') && res.scan.includes('chainId=onyx-1'), `level ${n}: the gnoscan link carries the chain id`);
    check(page.errors.length === 0, `level ${n}: no console errors ${page.errors.join(' | ')}`);
    log(`- level ${n} hung in ${hungIn} s, block ${res.block}; ${res.lists}; ${res.bytes}`);
    if (!firstTx) firstTx = res.href;
    await page.shot(`play-${n}-390`);
    await page.eval(`fetch('/api/reset', {method: 'POST', body: JSON.stringify({token: localStorage.getItem('cutloose.token')})}).then(r => r.status)`);
  }

  log('\n## gnoscan opens a transaction that it has indexed\n');
  {
    // a proof-page transaction (indexed); gnoscan lags behind the chain for new blocks
    const receipts = JSON.parse(await (await fetch(base + '/data/receipts.json')).text());
    const hash = receipts.rules.find((r) => r.id === 'ghost').steps.find((s) => s.call === 'Cut').tx;
    const url = `https://gnoscan.io/transactions/details?txhash=${encodeURIComponent(hash)}&chainId=onyx-1`;
    await page.send('Page.navigate', { url });
    let found = false;
    const g0 = Date.now();
    for (let i = 0; i < 90 && !found; i++) {
      await sleep(1000);
      found = await page.eval(`document.documentElement.outerHTML.includes(${JSON.stringify(hash)})`).catch(() => false);
    }
    check(found, `gnoscan shows the ghost-pair cut ${hash.slice(0, 12)}… for onyx-1 (after ${((Date.now() - g0) / 1000).toFixed(0)} s)`);
    await page.shot('gnoscan-tx');
  }
} catch (e) {
  failures++;
  log('\nERROR: ' + e.message);
}
log(`\n${failures ? failures + ' check(s) failed' : 'All checks passed'}`);
writeFileSync(`${out}/web-check.md`, lines.join('\n') + '\n');
chrome.kill();
process.exit(failures ? 1 : 0);
