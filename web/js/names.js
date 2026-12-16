// How the levels are named on the page. Before the chain has answered, a level
// is named for what hangs in it and says nothing about the rule it teaches; the
// rule (the realm's own title and lesson) is shown in the scorecard afterwards.
// The names and blurbs live in the rigging package (levels.gno); the page asks
// the realm for them (Levels()) and adopts them, and this copy is what shows
// until the realm answers. A unit test keeps the copy equal to the package.
export const LEVELS = {
  1: { name: 'The brass lantern', blurb: 'Two lanterns, a barrel, a keg and an inn sign hang in the rafters. Call what falls.' },
  2: { name: 'The chandelier', blurb: 'Two lanterns, a barrel and a chandelier hang in the rafters. Call what falls.' },
  3: { name: 'The oak barrel', blurb: 'Two lanterns, a barrel and a keg hang in the rafters. Call what falls.' },
  4: { name: 'The ledger', blurb: 'A lantern, a barrel and a keg hang in the rafters, and a ledger board hangs on the wall. Call what falls.' },
  5: { name: 'The pocket', blurb: 'A lantern, a barrel, a keg and a chandelier hang in the rafters, and a gnome’s pocket hangs on the wall. Call what falls.' },
  6: { name: 'The key ring', blurb: 'Three lanterns, a barrel, a keg, a chandelier and a bell hang in the rafters, and a key ring hangs on the wall. Call what falls.' },
  7: { name: 'Tonight’s rigging', blurb: 'A new rigging every night. Call what falls.' },
};

// adopt takes the list the realm's Levels() returns and uses its names.
export function adopt(levels) {
  for (const l of levels || []) {
    if (l && l.name) LEVELS[l.level] = { name: l.name, blurb: l.blurb || '' };
  }
}

export const levelName = (n) => (LEVELS[n] || {}).name || `Level ${n}`;
export const levelBlurb = (n) => (LEVELS[n] || {}).blurb || '';

// The heading on the game page: "Level 3: The oak barrel", and "Tonight's rigging" for the nightly one.
export const heading = (n) => (n === 7 ? levelName(7) : `Level ${n}: ${levelName(n)}`);

// spoken is a thing's name as it reads inside a sentence: "the brass lantern".
export const spoken = (name) => name.charAt(0).toLowerCase() + name.slice(1);

// shortName is a thing's name cut down for a tag on a small screen and on the card:
// its first word ("Gilded"). The rigging package gives the same word (ShortName) and
// keeps it different for every thing in a rigging.
export const shortName = (name) => name.split(' ')[0];
