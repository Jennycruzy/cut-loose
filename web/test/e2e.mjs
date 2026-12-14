// Drives the real site in headless Chrome over the DevTools protocol (no
// packages). Usage: node test/e2e.mjs https://site.example [outdir]
// It loads every page at three widths, looks for console errors and sideways
// overflow, checks tag sizes and tap areas on the phone, and then plays level 1
// live through the public URL: hang, call, cut, read the chain's answer.
import { spawn } from 'node:child_process';
import { mkdirSync, writeFileSync } from 'node:fs';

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
const sizes = [[1280, 900, false], [390, 844, true], [320, 640, true]];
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

  log('\n## Play level 1 live through the public URL\n');
  for (const [w, h, mobile] of [[390, 844, true], [320, 640, true], [1280, 900, false]]) {
    page.errors.length = 0;
    await page.open(base + '/app/', w, h, mobile);
    await page.eval('localStorage.clear()');
    await page.open(base + '/app/', w, h, mobile);
    await page.eval('document.querySelector("#start").click()');
    const t0 = Date.now();
    await page.until('document.querySelectorAll("#scene .thing").length > 0', 120000);
    log(`- level 1 hung and read back in ${((Date.now() - t0) / 1000).toFixed(1)} s at ${w}px`);
    const tagPx = await page.eval(`(() => { const t = document.querySelector("#scene .tag text"); const r = t.getBoundingClientRect(); const s = t.getScreenCTM().a; return +(+t.getAttribute('font-size') * s).toFixed(1); })()`);
    check(tagPx >= 12, `tag text is ${tagPx}px tall on screen at ${w}px (needs 12 or more)`);
    const small = await page.eval(`[...document.querySelectorAll("#scene .thing .hit, #scene .rope .hit")].filter(e => { const r = e.getBoundingClientRect(); return Math.min(r.width, r.height) < 44 && !e.classList.contains('hit') ; }).length`);
    const thingHit = await page.eval('(() => { const r = document.querySelector("#scene .thing .hit").getBoundingClientRect(); return Math.round(Math.min(r.width, r.height)); })()');
    check(thingHit >= 44, `a thing is ${thingHit}px across to tap at ${w}px (needs 44 or more)`);
    const btnH = await page.eval('Math.round(document.querySelector("#cut").getBoundingClientRect().height)');
    check(btnH >= 44, `the Cut button is ${btnH}px tall`);
    const gone0 = await page.eval('document.querySelectorAll("#scene .thing.fell").length');
    check(gone0 === 0, 'nothing has fallen before the cut');
    // call the brass lantern and the oak barrel to fall (first two things), then cut
    await page.eval('document.querySelectorAll("#scene .thing")[0].dispatchEvent(new MouseEvent("click", {bubbles: true}))');
    await page.shot(`play-called-${w}`);
    await page.eval('document.querySelector("#cut").click()');
    await sleep(1500);
    const earlyFall = await page.eval('document.querySelectorAll("#scene .thing.fell").length');
    check(earlyFall === 0, 'nothing falls while the cut is still waiting for the chain');
    await page.until('!document.querySelector("#result").hidden', 120000);
    const res = await page.eval('({score: document.querySelector("#score").textContent, lists: document.querySelector("#lists").textContent, block: document.querySelector("#block").textContent, tx: document.querySelector("#tx").href, bytes: document.querySelector("#bytes").textContent})');
    log(`- result: ${res.score}; ${res.lists}; block ${res.block}; ${res.bytes}`);
    check(/Your call: \d+ of \d+ right/.test(res.score), 'the scorecard says how many calls were right');
    check(/Not found: #\d+/.test(res.lists), 'the chain answered "not found" for the fallen things');
    check(res.tx.includes('gnoscan') && res.tx.includes('chainId='), 'the tx link goes to the explorer with the chain id');
    await sleep(1800);
    const inView = await page.eval('(() => { const r = document.querySelector("#result").getBoundingClientRect(); return r.top < innerHeight; })()');
    check(inView, 'the answer is in view after the cut');
    check(page.errors.length === 0, `no console errors during the play ${page.errors.join(' | ')}`);
    await page.shot(`play-result-${w}`);
    // tidy: take the rig down so the house gets its deposit back
    await page.eval(`fetch('/api/reset', {method: 'POST', body: JSON.stringify({token: localStorage.getItem('cutloose.token')})}).then(r => r.status)`);
  }
} catch (e) {
  failures++;
  log('\nERROR: ' + e.message);
}
log(`\n${failures ? failures + ' check(s) failed' : 'All checks passed'}`);
writeFileSync(`${out}/web-check.md`, lines.join('\n') + '\n');
chrome.kill();
process.exit(failures ? 1 : 0);
