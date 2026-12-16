// How the levels are named on the page. Before the chain has answered, a level
// is named for what hangs in it and says nothing about the rule it teaches; the
// rule (the realm's own title and lesson) is shown in the scorecard afterwards.
// The names and blurbs live in the rigging package (levels.gno); the page asks
// the realm for them (Levels()) and adopts them, and this copy is what shows
// until the realm answers. A unit test keeps the copy equal to the package.
export const LEVELS = {
  1: { name: 'The brass lantern', blurb: 'A lantern, a barrel, a keg and an inn sign hang in the rafters. Call what falls.' },
  2: { name: 'The chandelier', blurb: 'A chandelier hangs between two lanterns. Call what falls.' },
  3: { name: 'The twins', blurb: 'Two lanterns hang one under the other, below an oak barrel. Call what falls.' },
  4: { name: 'The ledger', blurb: 'A ledger board hangs on the wall beside the rafters. Call what falls.' },
  5: { name: 'The pocket', blurb: 'A gnome’s pocket hangs on the wall beside two lanterns and a barrel. Call what falls.' },
  6: { name: 'The key ring', blurb: 'A key ring hangs on the wall, and the rafters are busy. Call what falls.' },
  7: { name: 'Tonight’s rigging', blurb: 'A new rigging every night, with more than one rule in it. Call what falls.' },
};

// adopt takes the list the realm's Levels() returns and uses its names.
export function adopt(levels) {
  for (const l of levels || []) {
    if (l && l.name) LEVELS[l.level] = { name: l.name, blurb: l.blurb || '' };
  }
}

export const levelName = (n) => (LEVELS[n] || {}).name || `Level ${n}`;
export const levelBlurb = (n) => (LEVELS[n] || {}).blurb || '';

// The heading on the game page: "Level 3: The twins", and "Tonight's rigging" for the nightly one.
export const heading = (n) => (n === 7 ? levelName(7) : `Level ${n}: ${levelName(n)}`);

// spoken is a thing's name as it reads inside a sentence: "the brass lantern".
// The two twins, named A and B on the chain, read as the first and second twin.
export function spoken(name) {
  if (/^Twin lantern A$/i.test(name)) return 'first twin lantern';
  if (/^Twin lantern B$/i.test(name)) return 'second twin lantern';
  return name.charAt(0).toLowerCase() + name.slice(1);
}

// shortName is a thing's name cut down for a tag on a small screen: the first
// word ("Gilded"), or "Twin A" and "Twin B" for the pair.
export function shortName(name) {
  const twin = name.match(/^Twin lantern ([AB])$/i);
  if (twin) return `Twin ${twin[1].toUpperCase()}`;
  return name.split(' ')[0];
}
