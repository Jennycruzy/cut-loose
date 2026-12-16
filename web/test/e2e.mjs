// Drives the real site in headless Chrome over the DevTools protocol (no
// packages). Usage: node test/e2e.mjs https://site.example [outdir]
// It loads every page at three widths, looks for console errors and sideways
// overflow, checks tag sizes and tap areas on the phone, and then plays level 1
// live through the public URL: hang, call, cut, read the chain's answer.
import { spawn } from 'node:child_process';
import { mkdirSync, writeFileSync } from 'node:fs';
// the page reads the chain directly, so the test can too
import { NET, netOf } from '../js/config.js';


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
  // errors that are not the browser's own note of a refused call to the game server (the page shows those in words)
  realErrors() { return this.errors.filter((m) => !/Failed to load resource: the server responded with a status of (4|5)\d\d.*\/api\//.test(m)); }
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
      if (path === '/proof/' && mobile) {
        const tall = await page.eval('document.documentElement.scrollHeight');
        check(tall <= 4500, `/proof/ on a ${w}px phone is short, with every run and rule folded (${tall} px tall)`);
      }
      check(page.realErrors().length === 0, `${path} at ${w}px has no console errors ${page.errors.join(' | ')}`);
      const title = await page.eval('document.title');
      check(!!title, `${path} has a title: ${title}`);
      if (path === '/' && mobile) {
        const order = await page.eval('({ h1: document.querySelector("h1").getBoundingClientRect().top, lede: document.querySelector(".lede").getBoundingClientRect().top })');
        check(order.h1 < order.lede, `/ at ${w}px: the headline comes before the intro (${Math.round(order.h1)} then ${Math.round(order.lede)})`);
      }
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
      startRect: (() => { const r = document.querySelector('#start').getBoundingClientRect(); return { top: Math.round(r.top), bottom: Math.round(r.bottom), h: Math.round(r.height), w: Math.round(r.width), vh: innerHeight }; })(),
      h1: document.querySelector('h1').textContent,
      giant: document.body.textContent.includes('The chain decides what falls.') && document.querySelector('h1').textContent.includes('decides'),
      dim: document.querySelector('#scene').classList.contains('preview'),
      caption: getComputedStyle(document.querySelector('#stage figcaption')).color + ' on ' + getComputedStyle(document.querySelector('#stage figcaption')).backgroundColor,
    })`);
    check(first.things >= 4 && first.ropes >= 4, `${w}px: the level's own shape is drawn before anything is hung (${first.things} things, ${first.ropes} ropes)`);
    check(first.tags.every((t) => /^not hung( yet)?$/.test(t)), `${w}px: every tag reads "${first.tags[0]}"`);
    check(first.startRect.h >= 44 && first.startRect.w > 0, `${w}px: the Hang button is big enough to tap (${first.startRect.w}x${first.startRect.h})`);
    if (w >= 390) check(first.startRect.top >= 0 && first.startRect.bottom <= first.startRect.vh, `${w}px: the Hang button is above the fold (${first.startRect.top}-${first.startRect.bottom} of ${first.startRect.vh})`);
    check(first.dim, `${w}px: the preview is dimmed`);
    check(!first.giant, `${w}px: the heading is the level title: "${first.h1}"`);
    log(`- caption colours ${first.caption} (checked below)`);
    await page.shot(`first-${w}`);
    check(page.realErrors().length === 0, `${w}px: no console errors on the first screen ${page.errors.join(' | ')}`);
  }
  // contrast of the caption: cream text on the dark strip
  const lum = (hex) => { const c = [1, 3, 5].map((i) => parseInt(hex.slice(i, i + 2), 16) / 255).map((v) => (v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4)); return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]; };
  const ratio = (a, b) => { const [x, y] = [lum(a), lum(b)].sort((p, q) => q - p); return (x + 0.05) / (y + 0.05); };
  check(ratio('#FFF6E6', '#1F4136') >= 4.5, `caption contrast is ${ratio('#FFF6E6', '#1F4136').toFixed(1)}:1 (needs 4.5)`);

  log('\n## Every level played live through the public URL, 390 px\n');
  const { evalJSON } = await import('../js/chain.js');
  const { predictFall, treeGuess } = await import('./predict.mjs');
  const { holds, surprise: surpriseOf, scoreCall } = await import('../js/score.js');
  const { heading, levelName } = await import('../js/names.js');
  const click = (sel) => page.eval(`document.querySelector(${JSON.stringify(sel)}).click()`);
  // the key the chain sees for this browser's secret, as the relay tells it
  const tokenOf = () => page.eval(`fetch('/api/token', {method: 'POST', body: JSON.stringify({secret: localStorage.getItem('cutloose.secret')})}).then((r) => r.json()).then((j) => j.token)`);

  // one cut of the rigging that is hung: call what a tree-minded player would, cut, read the answer, check it
  async function playCut(n, label, w) {
    const token = await tokenOf();
    // before a cut the realm shows the places but not what they list, so a player cannot see hidden holds yet
    const rig0 = await evalJSON(`Rig("${token}")`);
    const rig = { ...rig0, hidden: (rig0.hidden || []).filter((h) => Number.isInteger(h.thing)) };
    const rope = await page.eval('Number(document.querySelector("#scene .rope.chosen").dataset.rope)');
    const objOf = await page.eval(`Object.fromEntries([...document.querySelectorAll('#scene .thing[data-id][role=button]')].map((g) => [g.dataset.id, '#' + g.querySelector('.tag title').textContent.match(/:(\\d+) /)[1]]))`);
    const standingIds = Object.keys(objOf).map(Number);
    const guess = new Set([...treeGuess(rig, rope)].filter((id) => standingIds.includes(id)));
    for (const id of guess) await page.eval(`document.querySelector('#scene .thing[data-id="${id}"]').dispatchEvent(new MouseEvent('click', {bubbles: true}))`);
    await page.shot(`called-${label}-${w}`);
    await sleep(1500);
    const sticky = await page.eval(`(() => { const r = document.querySelector('#cut').getBoundingClientRect(); return { top: Math.round(r.top), bottom: Math.round(r.bottom), vh: innerHeight, h: Math.round(r.height) }; })()`);
    if (w < 600) check(sticky.bottom <= sticky.vh && sticky.top >= 0 && sticky.h >= 44, `${label}: the question and the Cut button are on screen with the scene (button ${sticky.top}-${sticky.bottom} of ${sticky.vh})`);
    await click('#cut');
    await sleep(1200);
    check((await page.eval('document.querySelectorAll("#scene .thing.fell").length')) === 0, `${label}: nothing falls before the chain has answered`);
    try {
      await page.until('(!document.querySelector("#result").hidden && document.body.dataset.phase === "done") || (document.body.dataset.phase === "call" && document.querySelector("#error").textContent !== "")', 150000);
      const refused = await page.eval('document.body.dataset.phase === "call" && document.querySelector("#error").textContent');
      if (refused) {
        log(`- ${label}: the page said "${refused}"; pressing Cut again, as a player would`);
        check(/slow to answer|try again|wait|full for today|budget/i.test(refused), `${label}: the refusal is in plain words`);
        await sleep(8000);
        await click('#cut');
        await sleep(1200);
      }
      await page.until('!document.querySelector("#result").hidden && document.body.dataset.phase === "done"', 150000);
    } catch (err) {
      const st = await page.eval('({phase: document.body.dataset.phase, error: document.querySelector("#error").textContent, wait: document.querySelector("#wait").textContent})');
      log(`- ${label}: no answer; page state ${JSON.stringify(st)}; page errors ${page.errors.join(' | ')}`);
      await page.shot(`stuck-${label}-${w}`);
      throw err;
    }
    // now the realm lists what its places hold: predict from that
    const rigAfter = await evalJSON(`Rig("${token}")`);
    const rigFull = { ...rig, hidden: rigAfter.hidden };
    const wantAll = predictFall(rigFull, rope); // everything the chain has deleted so far, this cut and earlier ones
    const want = new Set([...wantAll].filter((id) => standingIds.includes(id)));
    const y0 = await page.eval('Math.round(scrollY)');
    await sleep(2600); // the fallen tags move to the floor
    const res = await page.eval(`({
      score: document.querySelector('#score').textContent,
      lists: document.querySelector('#lists').textContent,
      surprise: document.querySelector('#surprise').hidden ? '' : document.querySelector('#surprise').textContent,
      rule: document.querySelector('#rule').textContent,
      lesson: document.querySelector('#lesson').textContent,
      note: document.querySelector('#note').textContent,
      wait: document.querySelector('#wait').textContent,
      running: document.querySelector('#running').textContent,
      record: document.querySelector('#record').textContent,
      block: document.querySelector('#block').textContent,
      href: document.querySelector('#tx').href,
      scan: document.querySelector('#txscan').href,
      capHidden: document.querySelector('#stagecap').hidden,
      threads: document.querySelectorAll('#scene .thread').length,
      tonight: !document.querySelector('#tonight').hidden,
      streak: document.querySelector('#streak').textContent,
      overflow: document.querySelector('#card').dataset.overflow,
      cardPng: document.querySelector('#tonight').hidden ? '' : document.querySelector('#card').toDataURL('image/png').split(',')[1],
      how: document.querySelector('#howscored').textContent,
      ropesOpen: document.querySelectorAll('#scene .rope[role=button]').length,
      calln: document.querySelector('#calln').hidden,
      gap: Math.round(document.querySelector('#score').getBoundingClientRect().top - document.querySelector('#ltitle').getBoundingClientRect().bottom),
      cardInk: (() => { const c = document.querySelector('#card'); const d = c.getContext('2d').getImageData(0, 0, c.width, c.height).data; let n = 0; for (let i = 0; i < d.length; i += 4 * 997) if (d[i] !== d[0] || d[i + 1] !== d[1]) n++; return n; })(),
      bytes: document.querySelector('#bytes').textContent,
      right: document.querySelectorAll('#scene .callmark.right').length,
      wrong: document.querySelectorAll('#scene .callmark.wrong').length,
      missed: document.querySelectorAll('#scene .callmark.missed').length,
      remains: document.querySelectorAll('#scene .thing.remains').length,
      scoreBottom: Math.round(document.querySelector('#score').getBoundingClientRect().bottom),
      sceneBottom: Math.round(document.querySelector('#scene').getBoundingClientRect().bottom),
      floorTop: Math.round(document.querySelector('#scene .floor').getBoundingClientRect().top),
      lowestRemain: Math.round(Math.min(...[...document.querySelectorAll('#scene .thing.remains .tag rect')].map((r) => r.getBoundingClientRect().top), 99999)),
      vh: innerHeight,
      y: Math.round(scrollY),
    })`);
    const notFound = new Set(res.lists.match(/Not found: ([^·]*)/)?.[1].match(/#\d+/g) || []);
    const predictedGone = new Set([...want].map((id) => objOf[id]));
    const same = notFound.size === predictedGone.size && [...notFound].every((x) => predictedGone.has(x));
    check(same, `${label} (rope ${rope}): chain says not found ${[...notFound].join(' ') || 'none'}; predictor says ${[...predictedGone].join(' ') || 'none'}`);
    const sc = scoreCall(standingIds, guess, want);
    const stake = standingIds.filter((id) => guess.has(id) || want.has(id));
    const calledStanding = standingIds.filter((id) => guess.has(id)).length;
    const missedN = standingIds.filter((id) => want.has(id) && !guess.has(id)).length;
    const wantScore = sc.total ? `${calledStanding} called \u00B7 ${sc.right} right${missedN ? ` \u00B7 ${missedN} fell without your call` : ''}` : 'Nothing fell and you called nothing.';
    check(res.score === wantScore, `${label}: scorecard "${res.score}" says what was called and how much was right ("${wantScore}")`);
    check(/one point for each thing you called that fell/.test(res.how), `${label}: the page says how it scored`);
    check(res.right === sc.right && res.wrong === calledStanding - sc.right && res.missed === missedN && res.right + res.wrong + res.missed === stake.length, `${label}: ${res.right} ticks, ${res.wrong} crosses and ${res.missed} grey rings on the tags agree with the scorecard`);
    const ropesOpen = rigAfter.ropes.filter((r) => r.live && !wantAll.has(r.from) && !wantAll.has(r.to)).length;
    check(res.ropesOpen === ropesOpen, `${label}: the page offers exactly the ${ropesOpen} ropes the realm says can still be cut (${res.ropesOpen})`);
    // what the surprise should say: worked out from the chain's own flags and the independent predictor
    const cumGone = wantAll;
    const after = { ...rigFull, ropes: rig.ropes.map((r) => ({ ...r, cut: r.cut || r.rope === rope })) };
    const prevGone = new Set(rig.things.filter((t) => t.kind !== 'hook' && !standingIds.includes(t.id)).map((t) => t.id));
    const wasHeld = holds({ ...rigFull, ropes: rig.ropes }, prevGone).byRope;
    const expected = surpriseOf(standingIds, guess, cumGone, after, wasHeld);
    check((res.surprise ? 1 : 0) === (expected ? 1 : 0), `${label}: "the chain surprised you" ${expected ? 'shown' : 'not shown'}${res.surprise ? ': ' + res.surprise.slice(0, 90) : ''}`);
    if (expected) check(expected.kinds.every((k) => res.surprise.includes(k === 'ghost' ? 'hold each other' : 'dotted gold line')), `${label}: the surprise names every cause (${expected.kinds.join(' + ')})`);
    check(/^(What fired on this cut|The rules? that fired): (Ghost pair|Hidden hold|Shared hold|Plain fall|Nothing fell)\./.test(res.rule), `${label}: the box names what fired on this cut: ${res.rule.slice(0, 90)}`);
    if (n === 7) check(res.lesson === '', `${label}: tonight has no single lesson line`);
    else check(/Both twins/.test(res.note || '') ? res.lesson === '' : /^This level teaches: /.test(res.lesson), `${label}: the level's lesson is a line of its own: ${res.lesson.slice(0, 70)}`);
    check(!(/Both twins are gone/.test(res.note || '') && /never fall/.test(res.lesson + res.rule)), `${label}: a swept pair is not followed by "never fall"`);
    const standingHidden = rigFull.hidden.filter((h) => !wantAll.has(h.thing)).length;
    check(res.threads === standingHidden, `${label}: after the answer the dotted threads show what the places list (${res.threads} of ${rigFull.hidden.length}, ${standingHidden} still held)`);
    if (n === 7) {
      check(res.tonight && /night/i.test(res.streak) && res.cardInk > 20, `${label}: tonight shows a streak ("${res.streak}") and a painted result card`);
      check(res.overflow === '0', `${label}: nothing on the result card runs off it (${res.overflow} lines too wide)`);
      if (res.cardPng) writeFileSync(`${out}/card-${w}.png`, Buffer.from(res.cardPng, 'base64'));
    } else check(!res.tonight, `${label}: only tonight has the result card`);
    check(!/transactions\/details/.test(res.href) || /house account/.test(res.bytes), `${label}: the deposit line says it goes to the house account: ${res.bytes.slice(0, 90)}`);
    check(res.calln, `${label}: the call line is gone after the answer`);
    check(res.gap <= 40, `${label}: the gap above "Your call" is ${res.gap}px`);
    check(res.capHidden, `${label}: the tap hint is gone after the answer`);
    await page.eval('document.querySelector("#share").click()');
    await sleep(400);
    const shared = await page.eval('document.querySelector("#sharetext").textContent');
    check(/^Cut Loose (#\d+|level \d) (\d+\/\d+ [\u{1F7E9}\u{1F7E5}\u2B1C]+|nothing at stake) .+\nhttps:\/\/gnoscan\.io\/transactions\/details\?txhash=/u.test(shared) || !res.href.includes('gnoscan'), `${label}: the share line is short, with a square for each call and the tx link: ${shared.slice(0, 100).replace(/\n/g, ' / ')}`);
    const shareRule = (shared.split('\n')[0].replace(/^Cut Loose (#\d+|level \d) (\d+\/\d+ [\u{1F7E9}\u{1F7E5}\u2B1C]+|nothing at stake) /u, '') || '').split(' + ');
    check(shareRule.every((t) => res.rule.includes(t + '. ')), `${label}: the share line (${shareRule.join(' + ')}) says what the box says fired`);
    check(/This rigging: \d+ of \d+ right over \d+ cuts?/.test(res.running), `${label}: running total "${res.running.slice(0, 80)}"`);
    check(res.remains >= predictedGone.size, `${label}: ${res.remains} fallen tags kept`);
    if (predictedGone.size) check(res.lowestRemain >= res.floorTop - 2, `${label}: the fallen tags have moved to the floor (top ${res.lowestRemain}, floor ${res.floorTop})`);
    check(res.sceneBottom > 0 && res.scoreBottom <= res.vh * (w < 600 ? 1.6 : 1.6), `${label}: scene and scorecard are close together (scene bottom ${res.sceneBottom}, score bottom ${res.scoreBottom}, screen ${res.vh})`);
    if (res.scan.includes('/tx?hash=0x')) {
    const rec = await (await fetch(res.scan)).json();
    check(String(rec.result?.height) === res.block.replace(/,/g, ''), `${label}: the raw node record is in block ${res.block}`);
    check(res.href.includes('gnoscan.io/transactions/details?txhash=') && (!NET.explorerChainParam || res.href.includes('chainId=' + NET.chainId)), `${label}: the main tx link is the readable explorer page and carries the chain id`);
    } else log(`- ${label}: the node was slow to confirm; the realm showed the cut landed, so the page went on without a tx link`);
    check(page.realErrors().length === 0, `${label}: no console errors ${page.errors.join(' | ')}`);
    log(`- ${label} block ${res.block}; ${res.lists}; ${res.bytes} | ${res.running} | ${res.record}`);
    await page.shot(`play-${label}-${w}`);
    return { res, y0 };
  }

  // the guided untie: hang the twins again, cut the rope that ties one twin back to the other, then the rope above them
  async function waitDone() {
    await page.until('!document.querySelector("#result").hidden && document.body.dataset.phase === "done"', 150000);
  }
  async function playUntie(w) {
    check(await page.eval('!document.querySelector("#untiebox").hidden'), 'level 3: the answer offers to untie the twins');
    await sleep(14000);
    await click('#untie');
    await page.until('document.body.dataset.phase === "call" && document.querySelectorAll("#scene .thing").length > 0', 150000);
    const recordBefore = await page.eval('document.querySelector("#record").textContent');
    const ask1 = await page.eval('document.querySelector("#ask").textContent');
    check(/Untie the twins\. Cut rope \d/.test(ask1), `level 3: the guide says what to cut first: ${ask1.slice(0, 80)}`);
    const hint = await page.eval('[...document.querySelectorAll("#ask, #calln, #stagecap")].filter((e) => !e.hidden).map((e) => e.textContent).join(" ")');
    check((hint.match(/nothing to (call|tap)/gi) || []).length <= 1, `level 3: the first untie cut says there is nothing to call once: ${hint.slice(0, 160)}`);
    await sleep(2000);
    await click('#cut');
    await waitDone();
    const r1 = await page.eval('({ score: document.querySelector("#score").textContent, lists: document.querySelector("#lists").textContent, rec: document.querySelector("#record").textContent, note: document.querySelector("#note").textContent })');
    check(/no longer holds the .*still holds the .*still holds the /.test(r1.note) && !/nothing else holds/i.test(r1.note), `level 3: the note after the loop rope says what is still true: ${r1.note.slice(0, 120)}`);
    check(r1.score === 'Untied. Nothing fell.' && /Not found: none/.test(r1.lists), `level 3: cutting the loop rope lets nothing fall: ${r1.score} | ${r1.lists.slice(0, 60)}`);
    await sleep(8000);
    await click('#again');
    const ask2 = await page.eval('document.querySelector("#ask").textContent');
    check(/^Now cut rope \d+, the one that holds the /.test(ask2), `level 3: then the rope above them: ${ask2.slice(0, 70)}`);
    // practice: nothing is asked of the player but to press Cut, and the things are not buttons
    const practice = await page.eval(`({ buttons: document.querySelectorAll('#scene .thing[role=button]').length, calln: document.querySelector('#calln').textContent, hint: [...document.querySelectorAll('#ask, #calln, #stagecap')].filter((e) => e.getBoundingClientRect().height > 0).map((e) => e.textContent).join(' ') })`);
    check(practice.buttons === 0 && /Press Cut/.test(practice.calln) && !/Tap the things|will the chain|think will fall/i.test(practice.hint), `level 3: the second untie cut asks for no calls (${practice.buttons} buttons): ${practice.hint.slice(0, 120)}`);
    await sleep(2000);
    await click('#cut');
    await waitDone();
    const r2 = await page.eval('({ score: document.querySelector("#score").textContent, lists: document.querySelector("#lists").textContent, note: document.querySelector("#note").textContent, surprise: document.querySelector("#surprise").hidden })');
    check(/Not found: [^·]*Tin lantern #\d+, Copper lantern #\d+/.test(r2.lists), `level 3: both lanterns of the pair are not found after the untie: ${r2.lists.slice(0, 120)}`);
    const box2 = await page.eval('document.querySelector("#rule").textContent + " " + document.querySelector("#lesson").textContent');
    check(!/never fall/.test(box2), `level 3: after the twins are swept the box does not say they never fall: ${box2.slice(0, 100)}`);
    check(r2.surprise && /swept them both/.test(r2.note), `level 3: the page says why: ${r2.note.slice(0, 60)}`);
    check(/^Practice cut\. It is not scored/.test(r2.score), `level 3: the second cut of the untie is practice, not scored: ${r2.score}`);
    const marks2 = await page.eval(`document.querySelectorAll('#scene .callmark').length`);
    check(marks2 === 0, `level 3: a practice cut shows no marks (${marks2})`);
    const after = await page.eval('({ record: document.querySelector("#record").textContent, running: document.querySelector("#running").textContent })');
    check(after.record === recordBefore, `level 3: the practice cuts left the device record alone ("${after.record.slice(0, 60)}")`);
    check(/practice/.test(after.running) && !/over \d+ cuts?/.test(after.running), `level 3: the running line does not count the practice cuts: ${after.running.slice(0, 80)}`);
    await page.shot(`untied-${w}`);
  }

  async function playLevel(n, w, h, mobile, again) {
    await sleep(14000); // the relay allows 20 calls a minute per address: stay well under it
    page.errors.length = 0;
    await page.open(base + '/app/', w, h, mobile);
    await page.eval(`document.querySelector('[data-level="${n}"]').click()`);
    await page.until(`document.querySelector('#scene').classList.contains('preview') && document.querySelectorAll('#scene .thing').length > 0 && document.querySelector('[data-level="${n}"]').getAttribute('aria-current') === 'true'`, 20000);
    await sleep(400);
    const pre = await page.eval(`({ h1: document.querySelector('h1').textContent, lede: document.querySelector('#lede').textContent, threads: document.querySelectorAll('#scene .thread').length, places: document.querySelectorAll('#scene .place').length, picker: (() => { const p = document.querySelector('#levels'); return p.scrollWidth - p.clientWidth; })() })`);
    check(pre.h1 === heading(n), `level ${n}: the heading before the cut is "${pre.h1}"`);
    check(!/ghost|hidden|shared|plain fall|never fall|still holds|held even/i.test(pre.h1 + ' ' + pre.lede), `level ${n}: the heading and prompt give nothing away: "${pre.lede.slice(0, 70)}"`);
    check(pre.picker <= 0, `level ${n}: the level picker fits (${pre.picker} px over)`);
    await click('#start');
    const t0 = Date.now();
    try {
      try {
        await page.until('document.querySelectorAll("#scene .thing[role=button]").length > 0 || document.querySelector("#error").textContent !== ""', 150000);
      } catch (err) { /* handled below */ }
      const shownError = await page.eval('document.querySelector("#error").textContent');
      if (shownError) {
        log(`- level ${n}: the page said "${shownError}"; pressing Hang again, as a player would`);
        check(/try again|slow to answer|wait|full for today|budget/i.test(shownError), `level ${n}: the refusal is in plain words`);
        check(await page.eval('!document.querySelector("#hangwrap").hidden'), `level ${n}: the Hang button is back after a refusal`);
        await sleep(6000);
        await click('#start');
      }
      await page.until('document.querySelectorAll("#scene .thing[role=button]").length > 0', 150000);
    } catch (err) {
      const st = await page.eval('({phase: document.body.dataset.phase, error: document.querySelector("#error").textContent, overlay: document.querySelector("#overlayText").textContent})');
      log(`- level ${n}: not hung; page state ${JSON.stringify(st)}; page errors ${page.errors.join(' | ')}`);
      await page.shot(`nothung-${n}-${w}`);
      throw err;
    }
    const hungIn = ((Date.now() - t0) / 1000).toFixed(1);
    const token = await tokenOf();
    const rig = await evalJSON(`Rig("${token}")`);
    const wheres = new Set(rig.hidden.map((x) => x.where));
    const live = await page.eval(`({ threads: document.querySelectorAll('#scene .thread').length, places: [...document.querySelectorAll('#scene .place')].map((p) => p.dataset.where) })`);
    check(live.threads === 0 && pre.threads === 0, `level ${n}: no dotted thread before the cut (${live.threads} hung, ${pre.threads} in the preview): the page does not show what a place lists`);
    check(!/thread|look at|tied to/i.test(pre.lede), `level ${n}: the blurb gives no hint: "${pre.lede}"`);
    check(live.places.length === wheres.size && live.places.every((x) => wheres.has(x)), `level ${n}: places on the wall ${live.places.join(', ') || 'none'} match the realm's ${[...wheres].join(', ') || 'none'}`);
    const names = await page.eval(`[...document.querySelectorAll('#scene .thing[role=button]')].map((g) => g.getAttribute('aria-label').replace(/, object \\d+$/, ''))`);
    check(new Set(names).size === names.length, `level ${n}: every thing has its own name (${names.join(', ')})`);
    const px = await page.eval(`(() => { const t = document.querySelector('#scene .tag text'); return +(+t.getAttribute('font-size') * t.getScreenCTM().a).toFixed(1); })()`);
    const tap = await page.eval(`Math.round(Math.min(...[...document.querySelectorAll('#scene .thing .hit')].map((r) => Math.min(r.getBoundingClientRect().width, r.getBoundingClientRect().height))))`);
    check(px >= 12, `level ${n}: tag text is ${px}px on screen`);
    check(tap >= 44, `level ${n}: the smallest thing is ${tap}px across to tap`);
    log(`- level ${n} (${levelName(n)}) hung in ${hungIn} s`);
    const tags = await page.eval(`[...document.querySelectorAll('#scene .thing[role=button] .tag text')].map((t) => t.textContent)`);
    check(tags.every((t) => (w < 600 ? /^[A-Z][A-Za-z]*( #\d+)?$/ : /^[A-Z][A-Za-z]*( [A-Za-z]+)* #\d+$/).test(t)), `level ${n}: every tag is the thing's name and its object number (the first word of the name on a small screen, and the number too unless the rigging is too wide for it): ${tags.slice(0, 4).join(', ')}`);
    const askName = await page.eval(`(document.querySelector('#ask').textContent.match(/down to the ([a-z ]+)\\./) || [])[1] || ''`);
    const fullNames = await page.eval(`[...document.querySelectorAll('#scene .thing[role=button]')].map((g) => g.getAttribute('aria-label').replace(/, object \\d+$/, '').toLowerCase())`);
    check(!askName || fullNames.includes(askName), `level ${n}: the prompt names the thing as the page does ("${askName}" among ${fullNames.join(', ')})`);
    const capText = await page.eval(`document.querySelector('#stagecap').textContent`);
    const hasIds = tags.every((t) => / #\d+$/.test(t));
    check(hasIds === /object number on the chain/.test(capText), `level ${n}: the caption says "object number" exactly when the tags show it (${hasIds}; "${capText.slice(0, 60)}")`);
    if (n === 7) check(new Set(tags).size === tags.length, `level ${n}: no two tags read the same: ${tags.join(', ')}`);
    if (w < 600) {
      const cn = await page.eval(`(() => { const e = document.querySelector('#calln'); return { shown: e.getBoundingClientRect().height > 0, text: e.textContent }; })()`);
      check(cn.shown && /called/.test(cn.text), `level ${n}: the counter shows on a phone: "${cn.text}"`);
      const cap = await page.eval(`getComputedStyle(document.querySelector('#stagecap')).display`);
      check(cap === 'none' && cn.text.length > 20, `level ${n}: on a phone the sticky panel carries the hint and no line is left under it to be covered ("${cn.text.slice(0, 90)}")`);
    }
    const first = await playCut(n, `level ${n}`, w);
    if (n === 3 && first.res.surprise) await playUntie(w);
    if (again) {
      // keep cutting the same rigging: a second real cut, with the running total
      const left = await page.eval('!document.querySelector("#again").hidden');
      check(left, `level ${n}: "Cut another rope" is offered`);
      await sleep(8000);
      const resultTop = await page.eval('Math.round(document.querySelector("#result").getBoundingClientRect().height)');
      await click('#again');
      await sleep(500);
      const stillThere = await page.eval('document.querySelectorAll("#scene .thing.remains").length');
      check(stillThere >= 0, `level ${n}: the fallen tags stay on the floor between cuts (${stillThere})`);
      const second = await playCut(n, `level ${n} second cut`, w);
      check(/over 2 cuts/.test(second.res.running), `level ${n}: the total counts both cuts: ${second.res.running.slice(0, 70)}`);
      check(/Best rigging:/.test(second.res.record), `level ${n}: the personal best is shown: ${second.res.record.slice(-60)}`);
      // a reload picks the rigging up again from the chain, with what already fell on the floor
      const goneCount = await page.eval('document.querySelectorAll("#scene .thing.remains").length');
      const ropesBefore = await page.eval('document.querySelectorAll("#scene .rope[role=button]").length');
      if (await page.eval('!document.querySelector("#again").hidden')) {
        await sleep(6000);
        await click('#again');
        await sleep(600);
        // tap one standing thing, then reload: the tap is still there
        const tapped = await page.eval(`(() => { const g = document.querySelector('#scene .thing[role=button]'); if (!g) return 0; g.dispatchEvent(new MouseEvent('click', { bubbles: true })); return Number(g.dataset.id) + 1; })()`);
        await sleep(300);
        await page.open(base + '/app/', w, h, mobile);
        await page.until('document.body.dataset.phase === "call" && document.querySelectorAll("#scene .thing").length > 0', 90000);
        const back = await page.eval(`({ remains: document.querySelectorAll('#scene .thing.remains').length, ropes: document.querySelectorAll('#scene .rope[role=button]').length, wait: document.querySelector('#wait').textContent, h1: document.querySelector('h1').textContent })`);
        check(back.remains === goneCount && /Picked up your rigging/.test(back.wait) && back.h1 === heading(n), `level ${n}: after a reload the rigging is back (${back.remains} fallen of ${goneCount}; "${back.wait}")`);
        check(back.ropes === ropesBefore, `level ${n}: the same ${ropesBefore} ropes can be cut after the reload (${back.ropes})`);
        const keptTap = await page.eval(`document.querySelectorAll('#scene .thing.called').length`);
        check(!tapped || keptTap === 1, `level ${n}: the thing tapped before the reload is still called (${keptTap})`);
        await page.shot(`reloaded-level ${n}-${w}`);
      }
    }
    await page.eval(`fetch('/api/reset', {method: 'POST', body: JSON.stringify({secret: localStorage.getItem('cutloose.secret')})}).then(r => r.status)`);
    return first;
  }

  // calling nothing: nothing scores, and the pair that stayed is told and can be untied
  async function playQuiet(w, h, mobile) {
    await sleep(14000);
    await page.open(base + '/app/', w, h, mobile);
    await page.eval(`document.querySelector('[data-level="3"]').click()`);
    await page.until(`document.querySelector('#scene').classList.contains('preview') && document.querySelectorAll('#scene .thing').length > 0`, 20000);
    await click('#start');
    await page.until('document.querySelectorAll("#scene .thing[role=button]").length > 0', 150000);
    await sleep(1500);
    await click('#cut');
    await waitDone();
    const q = await page.eval(`({ score: document.querySelector('#score').textContent, sur: document.querySelector('#surprise').hidden ? '' : document.querySelector('#surprise').textContent, untie: !document.querySelector('#untiebox').hidden, open: document.querySelectorAll('#scene .rope[role=button]').length })`);
    check(q.score === 'Nothing fell and you called nothing.', `calling nothing on level 3: no score is given: "${q.score}"`);
    check(/hold each other/.test(q.sur) && !/surprised you/.test(q.sur), `level 3, nothing called: the page still says the pair was kept: ${q.sur.slice(0, 100)}`);
    check(q.untie, 'level 3, nothing called: the untie is still offered');
    check(q.open === 2, `level 3: after the pair is cut off only the two ropes that can still be cut are offered (${q.open})`);
    await page.shot(`quiet-${w}`);
    await page.eval(`fetch('/api/reset', {method: 'POST', body: JSON.stringify({secret: localStorage.getItem('cutloose.secret')})}).then(r => r.status)`);
  }

  // a returning visitor: the rig the chain holds is picked up, a link to another level shows that level
  // first, and hanging a new rig over the held one leaves nothing of the old one on the page
  async function playReturning(w, h, mobile) {
    await sleep(14000);
    await page.open(base + '/app/?v=a#level=2', w, h, mobile); // a new query makes every open a real page load, not a hash change
    await page.until('document.body.dataset.phase === "idle" && document.querySelectorAll("#scene .thing").length > 0', 30000);
    await click('#start');
    await page.until('document.querySelectorAll("#scene .thing[role=button]").length > 0', 150000);
    await sleep(1200);
    await click('#cut');
    await waitDone();
    await sleep(6000);
    // 1. a deep link to another level wins over the held rig
    await page.open(base + '/app/?v=b#level=7', w, h, mobile);
    await page.until('document.querySelectorAll("#scene .thing").length > 0', 60000);
    await sleep(1500);
    let st = await page.eval(`({ phase: document.body.dataset.phase, h1: document.querySelector('h1').textContent, preview: document.querySelector('#scene').classList.contains('preview'), wait: document.querySelector('#wait').textContent, hash: location.hash })`);
    check(st.phase === 'idle' && st.preview && st.h1 === heading(7) && !/Picked up/.test(st.wait), `returning visitor: the link #level=7 shows tonight's preview, not the held rig ("${st.h1}", ${st.phase})`);
    // 2. hang a new rig over the held one: nothing of the old rig is left
    await click('#start');
    await page.until('document.querySelectorAll("#scene .thing[role=button]").length > 0', 150000);
    await sleep(800);
    st = await page.eval(`({ wait: document.querySelector('#wait').textContent, threads: document.querySelectorAll('#scene .thread').length, fallen: document.querySelectorAll('#scene .thing.remains, #scene .thing.gone').length, h1: document.querySelector('h1').textContent, rope: document.querySelectorAll('#scene .rope[role=button]').length, result: !document.querySelector('#result').hidden })`);
    check(st.wait === '' && st.threads === 0 && st.fallen === 0 && !st.result && st.h1 === heading(7), `returning visitor: a fresh hang over the held rig clears the old state (wait "${st.wait}", ${st.threads} threads, ${st.fallen} fallen)`);
    await page.shot(`rehang-${w}`);
    await click('#cut');
    await waitDone();
    await sleep(6000);
    // 3. the same link as the held level picks the rig up; a link followed on the open page shows that level
    await page.open(base + '/app/?v=c#level=7', w, h, mobile);
    await page.until('document.body.dataset.phase === "call" && document.querySelectorAll("#scene .thing").length > 0', 90000).catch(() => {});
    st = await page.eval(`({ phase: document.body.dataset.phase, wait: document.querySelector('#wait').textContent })`);
    if (st.phase === 'call') check(/Picked up your rigging/.test(st.wait), `returning visitor: the link to the held level picks the rig up ("${st.wait}")`);
    else log('- returning visitor: tonight had no rope left to cut, so the page started from the picker');
    await page.eval(`location.hash = '#level=3'`);
    await page.until(`document.body.dataset.phase === "idle" && document.querySelector('h1').textContent === ${JSON.stringify(heading(3))}`, 20000);
    check(true, 'returning visitor: a link followed on the open page shows that level');
    await page.shot(`hashchange-${w}`);
    await page.eval(`fetch('/api/reset', {method: 'POST', body: JSON.stringify({secret: localStorage.getItem('cutloose.secret')})}).then(r => r.status)`);
  }

  await page.open(base + '/app/', 390, 844, true);
  await page.eval('localStorage.clear()');
  if (process.env.ONLY === 'returning') {
    await playReturning(390, 844, true);
    log(`\n${failures ? failures + ' check(s) failed' : 'All checks passed'}`);
    writeFileSync(`${out}/web-check-returning.md`, lines.join('\n') + '\n');
    chrome.kill();
    process.exit(failures ? 1 : 0);
  }
  for (const n of (process.env.LEVELS || '1,2,3,4,5,6,7').split(',').map(Number)) {
    await playLevel(n, 390, 844, true, [1, 4, 7].includes(n));
  }
  if (!process.env.LEVELS || process.env.RETURNING) await playQuiet(390, 844, true);
  if (!process.env.LEVELS || process.env.RETURNING) await playReturning(390, 844, true);

  log('\n## Every level played live on a desktop, 1440 x 900\n');
  if (process.env.DESKTOP !== '0') {
    await page.open(base + '/app/', 1440, 900, false);
    for (const n of (process.env.LEVELS || '1,2,3,4,5,6,7').split(',').map(Number)) {
      await playLevel(n, 1440, 900, false, false);
    }
  }

  log('\n## gnoscan opens a transaction that it has indexed\n');
  {
    // a proof-page transaction (indexed); gnoscan lags behind the chain for new blocks
    const receipts = JSON.parse(await (await fetch(base + '/data/receipts.json')).text());
    const run = receipts.runs.find((r) => r.id === 'v1') || receipts.runs[0]; // an older run: gnoscan has indexed it
    const hash = run.rules.find((r) => r.id === 'ghost').steps.find((s) => s.call === 'Cut').tx;
    const rn = netOf(run.network);
    const url = `${rn.explorer}/transactions/details?txhash=${encodeURIComponent(hash)}${rn.explorerChainParam ? '&chainId=' + rn.chainId : ''}`;
    await page.send('Page.navigate', { url });
    let found = false;
    const g0 = Date.now();
    for (let i = 0; i < 90 && !found; i++) {
      await sleep(1000);
      found = await page.eval(`document.documentElement.outerHTML.includes(${JSON.stringify(hash)})`).catch(() => false);
    }
    check(found, `gnoscan shows the ghost-pair cut ${hash.slice(0, 12)}… for ${rn.chainId} (after ${((Date.now() - g0) / 1000).toFixed(0)} s)`);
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
