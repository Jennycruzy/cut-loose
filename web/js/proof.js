// The receipts page, drawn from data/receipts.json: real runs on the chains.
// Each run names its own network, so its links open that network's pages.
import { NET, pathLink } from './config.js';
import { esc } from './skin.js';
import { runSection, strandedText } from './receipts.js';
import { evalJSON } from './chain.js';

const $ = (s) => document.querySelector(s);
const fmt = (n) => Number(n).toLocaleString('en-US');

async function main() {
  const data = await (await fetch('../data/receipts.json')).json();
  $('#net').textContent = `on gno.land · ${NET.label}`;
  $('#sourcelink').href = pathLink(NET.realm);
  $('#pkglink').href = pathLink(NET.packagePath);
  evalJSON('Stranded()').then((j) => { const t = strandedText(j.pairs); if (t) { $('#stranded').textContent = t; $('#stranded').hidden = false; } }).catch(() => {});
  const wide = matchMedia('(min-width: 861px)').matches;
  const jump = [];
  // on a wide screen the run the game plays on is open and older runs are folded
  // away; on a phone every run and every rule is folded, so the page is short
  $('#runs').innerHTML = data.runs
    .map((run) => {
      const s = runSection(run, wide && run.current);
      jump.push(`<a href="#run-${esc(run.id)}">${esc(s.title.replace(': the one the game plays on', ''))}</a>`);
      return `<section id="run-${esc(run.id)}" aria-labelledby="h-${esc(run.id)}"><details class="run"${run.current && wide ? ' open' : ''}><summary><h2 id="h-${esc(run.id)}">${esc(s.title)}</h2></summary>${s.body}</details></section>`;
    })
    .join('');
  jump.push('<a href="#tests-h">Tests</a>');
  $('#jump').innerHTML = jump.join('');
  const t = data.tests;
  $('#tests').innerHTML = `<article class="card"><h3>Realm and package</h3><p class="big">${t.unit + t.filetests}</p><p>${t.unit} unit tests and ${t.filetests} filetests that run in the Gno VM and check the store log of every rule and every refusal.</p></article>
    <article class="card"><h3>The VM decides</h3><p class="big">${fmt(t.agreementRigs)} of ${fmt(t.agreementRigs)}</p><p>Random riggings agree with the package's prediction, plus ${esc(t.agreementLevels)}: ${fmt(t.agreementCuts)} single-rope cuts, ${fmt(t.agreementDeleted)} objects deleted by the VM, every one as predicted.</p></article>
    <article class="card"><h3>Relay</h3><p class="big">${t.relayUnit}</p><p>Unit tests of the relay: the rate limit, the daily budget, two cuts at once, the idle sweeper, the gas limit of each call.</p></article>
    <article class="card"><h3>Website</h3><p class="big">${t.webUnit}</p><p>Unit tests of the website: the layout, the scoring, the result card, the receipts, and the proof page's own numbers.</p></article>`;
}
main();
