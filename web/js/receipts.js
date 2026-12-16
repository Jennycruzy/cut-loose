// The receipts, as HTML. Pure functions: every link is built from the network
// that the receipt itself names, never from the network the game plays on, so a
// run on one chain keeps opening that chain's pages after the game moves to
// another.
import { netOf, txLink, recordLink, pathLink, explorerName } from './config.js';
import { esc } from './skin.js';
import { heading } from './names.js';

const fmt = (n) => Number(n).toLocaleString('en-US');

export const runNet = (run) => netOf(run.network);
export const runTitle = (run) => `${runNet(run).label}, ${run.version}`;

// a transaction: the explorer page first, then the node's own raw record
export function txCell(hash, run) {
  const net = runNet(run);
  return `<a href="${txLink(hash, net)}" target="_blank" rel="noopener">${esc(hash.slice(0, 10))}…</a> (<a href="${recordLink(hash, net)}" target="_blank" rel="noopener" title="The node's own record, as raw JSON">raw</a>)`;
}

export function stepLine(s, run) {
  const arg = s.call === 'Reset' ? '' : `, ${s.call === 'Hang' ? 'level' : 'rope'} ${s.arg}`;
  const store = s.storage < 0 ? `${fmt(-s.storage)} bytes freed` : `${fmt(s.storage)} bytes stored`;
  return `<li>${s.call}${arg} · block ${fmt(s.height)} · ${store} · tx ${txCell(s.tx, run)}</li>`;
}

export function chips(answer) {
  return Object.entries(answer.result)
    .map(([name, v]) => `<span class="chip ${v === 'found' ? '' : 'gone'}">${esc(name)} <small>${v === 'found' ? 'found' : 'not found'}</small></span>`)
    .join('');
}

// ruleCard is one rule's run, folded: the heading shows the level and the rule,
// and the steps and the chain's answers open under it.
export function ruleCard(r, run, open = false) {
  const answers = r.answers.map((a) => `<p class="mono">After cutting rope ${a.rope}, the chain says:</p><div class="chips">${chips(a)}</div>`).join('');
  const ids = Object.entries(r.things).map(([n, id]) => `${esc(n)} #${esc(id.split(':')[1])}`).join(' · ');
  return `<details class="card fold" id="${esc(run.id)}-${esc(r.id)}"${open ? ' open' : ''}><summary><span class="h3">${esc(heading(r.level))}</span><span class="rulename">${esc(r.title)}</span></summary>
    <p class="lesson">The rule it shows: ${esc(r.title)}. ${esc(r.lesson)}</p>
    <ul class="steps">${r.steps.map((s) => stepLine(s, run)).join('')}</ul>${answers}<p class="mono">Objects: ${ids}</p><p class="note">${esc(r.note)}</p></details>`;
}

export function deployCard(d, run) {
  const net = runNet(run);
  return `<article class="card"><h3>${esc(d.name)}, ${esc(runTitle(run))}</h3><p class="mono">${esc(d.path)}</p><p class="mono">Block ${fmt(d.height)} · tx ${txCell(d.tx, run)}</p><p><a href="${pathLink(d.path, net)}" target="_blank" rel="noopener">Read the source on gnoweb</a></p></article>`;
}

// the refusals and the two-at-once run, which were recorded on one deploy
export function extrasCard(run) {
  const out = [];
  if (run.refusals) {
    const list = run.refusals.map((r) => `<li>${esc(r.what)}: <b>${esc(r.message)}</b></li>`).join('');
    out.push(`<article class="card"><h3>Refusals (${esc(runTitle(run))})</h3><p class="lesson">The realm and the relay say no out loud.</p><ul class="steps">${list}</ul></article>`);
  }
  if (run.simultaneous && run.simultaneous[0]) {
    const sim = run.simultaneous[0];
    out.push(`<article class="card"><h3>Two cuts at once (${esc(runTitle(run))})</h3><p class="lesson">Two visitors cut in the same moment.</p><ul class="steps">${sim.tx.map((t, i) => `<li>Cut · block ${fmt(sim.heights[i])} · tx ${txCell(t, run)}</li>`).join('')}</ul><p class="note">Both went through. One queue signs every transaction, so they land in order and the account never clashes.</p></article>`);
  }
  return out.join('');
}

// runSection is one run's heading, deploys, rules and extras.
export function runSection(run, open) {
  const lede = run.lede ? `<p class="lede">${esc(run.lede)}</p>` : '';
  const body = `${lede}<div class="cards">${run.deploys.map((d) => deployCard(d, run)).join('')}</div>
    <div class="cards folds">${run.rules.map((r) => ruleCard(r, run, open)).join('')}</div>
    ${extrasCard(run) ? `<div class="cards">${extrasCard(run)}</div>` : ''}`;
  return { title: `${runTitle(run)}${run.current ? ': the one the game plays on' : ''}`, body };
}

export { explorerName };

// strandedText says how many pairs of twins the realm holds for good, as the realm counts them.
export function strandedText(pairs) {
  if (!Number.isInteger(pairs) || pairs < 0) return '';
  if (pairs === 0) return 'No ghost pair is stranded on this realm right now. Each one a cut leaves behind stays on the chain for good.';
  return `Right now this realm holds ${pairs} ${pairs === 1 ? 'ghost pair' : 'ghost pairs'} on the chain for good: things that hold only each other, left with nothing above them by a cut. The count is read live from the realm.`;
}
