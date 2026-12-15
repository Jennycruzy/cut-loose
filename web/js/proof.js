// The receipts page, drawn from data/receipts.json: real runs on the testnet.
import { NET, txLink, recordLink, pathLink } from './config.js';
import { esc } from './skin.js';
import { heading } from './names.js';

const $ = (s) => document.querySelector(s);
const fmt = (n) => Number(n).toLocaleString('en-US');
const link = (hash) => `<a href="${txLink(hash)}" target="_blank" rel="noopener">${esc(hash.slice(0, 10))}…</a>`;
// a new block can take a while to reach the explorer, so the second deploy's receipts also link the node's own record
const freshLink = (hash) => `<a href="${recordLink(hash)}" target="_blank" rel="noopener">${esc(hash.slice(0, 10))}…</a> (<a href="${txLink(hash)}" target="_blank" rel="noopener">explorer</a>)`;

function stepLine(s, fresh) {
  const arg = s.call === 'Reset' ? '' : `, ${s.call === 'Hang' ? 'level' : 'rope'} ${s.arg}`;
  const store = s.storage < 0 ? `${fmt(-s.storage)} bytes freed` : `${fmt(s.storage)} bytes stored`;
  return `<li>${s.call}${arg} · block ${fmt(s.height)} · ${store} · tx ${(fresh ? freshLink : link)(s.tx)}</li>`;
}

function chips(answer) {
  return Object.entries(answer.result)
    .map(([name, v]) => `<span class="chip ${v === 'found' ? '' : 'gone'}">${esc(name)} <small>${v === 'found' ? 'found' : 'not found'}</small></span>`)
    .join('');
}

function ruleCard(r, fresh) {
  const answers = r.answers.map((a) => `<p class="mono">After cutting rope ${a.rope}, the chain says:</p><div class="chips">${chips(a)}</div>`).join('');
  const ids = Object.entries(r.things).map(([n, id]) => `${esc(n)} #${esc(id.split(':')[1])}`).join(' · ');
  return `<article class="card"><h3>${esc(heading(r.level))}</h3><p class="lesson">The rule it shows: ${esc(r.title)}. ${esc(r.lesson)}</p>
    <ul class="steps">${r.steps.map((s) => stepLine(s, fresh)).join('')}</ul>${answers}<p class="mono">Objects: ${ids}</p><p class="note">${esc(r.note)}</p></article>`;
}

async function main() {
  const data = await (await fetch('../data/receipts.json')).json();
  $('#net').textContent = `on gno.land · ${NET.label}`;
  $('#netname').textContent = NET.label;
  $('#sourcelink').href = pathLink(NET.realm);
  $('#pkglink').href = pathLink(NET.packagePath);
  const deployCard = (d, label, fresh) => `<article class="card"><h3>${esc(d.name)}, ${esc(label)}</h3><p class="mono">${esc(d.path)}</p><p class="mono">Block ${fmt(d.height)} · tx ${(fresh ? freshLink : link)(d.tx)}</p><p><a href="${pathLink(d.path)}" target="_blank" rel="noopener">Read the source on gnoweb</a></p></article>`;
  $('#deploys').innerHTML = data.v1.deploys.map((d) => deployCard(d, 'second deploy (v1), the one the game plays on', true)).join('') +
    data.deploys.map((d) => deployCard(d, 'first deploy (v0)', false)).join('');
  $('#rules').innerHTML = data.v1.rules.map((r) => ruleCard(r, true)).join('');
  $('#rules0').innerHTML = data.rules.map((r) => ruleCard(r, false)).join('');
  const refused = data.refusals.map((r) => `<li>${esc(r.what)}: <b>${esc(r.message)}</b></li>`).join('');
  const sim = data.simultaneous[0];
  $('#more').innerHTML = `<article class="card"><h3>Refusals (first deploy)</h3><p class="lesson">The realm and the relay say no out loud.</p><ul class="steps">${refused}</ul></article>
    <article class="card"><h3>Two cuts at once (first deploy)</h3><p class="lesson">Two visitors cut in the same moment.</p><ul class="steps">${sim.tx.map((t, i) => `<li>Cut · block ${fmt(sim.heights[i])} · tx ${link(t)}</li>`).join('')}</ul><p class="note">Both went through. One queue signs every transaction, so they land in order and the account never clashes.</p></article>`;
  const t = data.tests;
  $('#tests').innerHTML = `<article class="card"><h3>Realm and package</h3><p class="big">${t.unit + t.filetests}</p><p>${t.unit} unit tests and ${t.filetests} filetests that run in the Gno VM and check the store log of every rule and every refusal.</p></article>
    <article class="card"><h3>The VM decides</h3><p class="big">${fmt(t.agreementRigs)} of ${fmt(t.agreementRigs)}</p><p>Random riggings agree with the page's prediction, plus ${esc(t.agreementLevels)}: ${fmt(t.agreementCuts)} single-rope cuts, ${fmt(t.agreementDeleted)} objects deleted by the VM, every one as predicted.</p></article>
    <article class="card"><h3>Relay</h3><p class="big">${t.relayUnit + t.relayIntegration}</p><p>${t.relayUnit} unit tests and ${t.relayIntegration} tests that run against a real node: two cuts at once, a rate limit, the daily budget, and the idle sweeper.</p></article>`;
}
main();
