// Which level a link asks for, and whether a rig the chain still holds for this browser
// should be picked up or the level the link names shown first.

// levelFromHash reads "#level=3" (1 to 7); anything else is no level.
export function levelFromHash(hash) {
  const m = String(hash || '').match(/level=(\d)\b/);
  const n = m ? Number(m[1]) : 0;
  return n >= 1 && n <= 7 ? n : 0;
}

// startMode says what the page does on load: "resume" the rig the chain holds, or show the
// preview of the level the link names (the held rig stays on the chain until the visitor hangs).
export function startMode(hashLevel, heldLevel) {
  if (heldLevel && (!hashLevel || hashLevel === heldLevel)) return 'resume';
  return 'preview';
}
