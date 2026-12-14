// Reads the Cut function from the realm source and writes the lines the
// landing page shows (data/cut.json). Nothing is retyped: each shown line is a
// line of the source, with its line number, and the test checks they match.
// Usage: node web/build/excerpt.mjs
import { readFileSync, writeFileSync } from 'node:fs';

const src = readFileSync(new URL('../../r/cutloose/cutloose.gno', import.meta.url), 'utf8').split('\n');
const start = src.findIndex((l) => l.startsWith('func Cut('));
if (start < 0) throw new Error('func Cut not found');
const end = src.findIndex((l, i) => i > start && l === '}');
const want = [(l) => l.startsWith('func Cut('), (l) => l.includes('slot := rg.Slot('), (l) => l.includes('rg.MarkCut('), (l) => l.includes('*slot = nil')];
const lines = want.map((f) => {
  const i = src.findIndex((l, j) => j >= start && j < end && f(l));
  if (i < 0) throw new Error('a line of Cut moved; update the excerpt');
  return { n: i + 1, text: src[i] };
});
writeFileSync(new URL('../data/cut.json', import.meta.url), JSON.stringify({ file: 'r/cutloose/cutloose.gno', lines }, null, 1) + '\n');
console.log(lines.map((l) => `${l.n}: ${l.text}`).join('\n'));
