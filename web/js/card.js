// The result card for tonight's rigging: a picture to save or share with the
// score, a grid of the calls, the rule that fired, and the block and the start of
// the transaction hash. The model is plain data (and tested); drawCard paints it
// in the fonts the page itself loads, and reports whether anything ran off the card.

const dayText = (day) => new Date(day * 86400000).toISOString().slice(0, 10);

// cardModel gathers what the card says: the headline ("2 called · 1 right"), the rigging after the cut
// (`pic`: things with their mark, ropes), the rule that fired, and where the cut was made.
export function cardModel({ day, right, total, called, missed, rule, rope, height, hash, netLabel, streak, pic }) {
  const calledN = Number.isFinite(called) ? called : right;
  const missedN = Number.isFinite(missed) ? missed : 0;
  return {
    pic: pic || null,
    title: 'Cut Loose',
    sub: `Tonight, ${dayText(day)}`,
    score: !calledN && !missedN ? 'Nothing fell, nothing called' : `${calledN} called \u00B7 ${right} right`,
    detail: missedN ? `${missedN} fell without your call` : '',
    rule: rule || '',
    where: `Rope ${rope} was cut${height ? ' at block ' + Number(height).toLocaleString('en-US') : ''} on ${netLabel}`,
    tx: hash ? `tx ${hash.slice(0, 8)}\u2026` : '',
    streak: streak && streak.count > 1 ? `${streak.count} nights in a row` : streak ? 'First night of a streak' : '',
    legend: [
      ['right', 'Called, and it fell'],
      ['wrong', 'Called, and it stayed'],
      ['missed', 'Fell, and you did not call it'],
    ],
  };
}

// wrapLines breaks text into lines no wider than max, at spaces, and inside a word that is too long on its own.
export function wrapLines(measure, text, max) {
  const lines = [];
  let row = '';
  for (const word of String(text).split(' ')) {
    let w = word;
    const next = row ? row + ' ' + w : w;
    if (measure(next) <= max) { row = next; continue; }
    if (row) { lines.push(row); row = ''; }
    while (measure(w) > max && w.length > 1) {
      let n = w.length - 1;
      while (n > 1 && measure(w.slice(0, n)) > max) n--;
      lines.push(w.slice(0, n));
      w = w.slice(n);
    }
    row = w;
  }
  if (row) lines.push(row);
  return lines;
}

const FONTS = { serif: "Shrikhand, Georgia, serif", sans: "Jost, 'Helvetica Neue', Arial, sans-serif", mono: "'Courier Prime', 'Courier New', monospace" };

export async function loadFonts() {
  if (!document.fonts || !document.fonts.load) return;
  await Promise.all(['64px Shrikhand', '600 30px Jost', '700 26px Jost', '700 22px "Courier Prime"'].map((f) => document.fonts.load(f).catch(() => {})));
}

export async function drawCard(canvas, m) {
  await loadFonts();
  const ctx = canvas.getContext('2d');
  const W = canvas.width, H = canvas.height;
  const left = 110, right = W - 110, span = right - left;
  let over = 0;
  ctx.fillStyle = '#e8572a';
  ctx.fillRect(0, 0, W, H);
  ctx.fillStyle = '#faeacf';
  ctx.strokeStyle = '#2a0f0a';
  ctx.lineWidth = 8;
  roundRect(ctx, 50, 50, W - 100, H - 100, 36);
  ctx.fill();
  ctx.stroke();
  ctx.textBaseline = 'alphabetic';
  const measure = (t) => ctx.measureText(t).width;
  // text draws wrapped; a line wider than its box is counted, so the page can say so
  const para = (text, x, y, max, line) => {
    for (const l of wrapLines(measure, text, max)) {
      if (measure(l) > max + 0.5) over++;
      ctx.fillText(l, x, y);
      y += line;
    }
    return y;
  };
  ctx.fillStyle = '#7a1a1a';
  ctx.font = `66px ${FONTS.serif}`;
  ctx.fillText(m.title, left, 170);
  ctx.fillStyle = '#2a0f0a';
  ctx.font = `600 38px ${FONTS.sans}`;
  ctx.fillText(m.sub, left, 228);
  ctx.font = `84px ${FONTS.serif}`;
  ctx.fillStyle = '#3c7464';
  ctx.fillText(m.score, left, 345);
  let y = 392;
  if (m.detail) {
    ctx.fillStyle = '#2a0f0a';
    ctx.font = `600 32px ${FONTS.sans}`;
    ctx.fillText(m.detail, left, y);
  }
  // the rigging after the cut, laid out like the scene: green tags still stored, dark tags not found,
  // and a mark on each tag that was called or fell
  const picTop = 420, picBottom = H - 575;
  if (m.pic && m.pic.nodes.length) drawPic(ctx, m.pic, left, picTop, span, picBottom - picTop, measure);
  y = picBottom + 30;
  // the legend: one row for each mark, never squeezed
  ctx.font = `600 28px ${FONTS.sans}`;
  for (const [kind, words] of m.legend) {
    drawMark(ctx, kind, left + 16, y - 9, 15);
    ctx.fillStyle = '#2a0f0a';
    ctx.fillText(words, left + 48, y);
    y += 36;
  }
  ctx.fillStyle = '#2a0f0a';
  ctx.font = `600 24px ${FONTS.sans}`;
  ctx.fillText('Tag: green is still stored, dark is not found. Dashed rope: cut.', left, y);
  y += 46;
  ctx.fillStyle = '#2a0f0a';
  ctx.font = `600 30px ${FONTS.sans}`;
  y = para(m.rule, left, y, span, 38) + 8;
  ctx.font = `600 26px ${FONTS.sans}`;
  y = para(m.tx ? `${m.where} \u00B7 ${m.tx}` : m.where, left, y, span, 34);
  if (m.streak) {
    ctx.fillStyle = '#7a1a1a';
    ctx.font = `700 36px ${FONTS.sans}`;
    ctx.fillText(m.streak, left, H - 90);
    if (y > H - 130) over++;
  } else if (y > H - 100) over++;
  canvas.dataset.overflow = String(over);
  return over;
}

// a mark as the page draws it: tick, cross or ring
function drawMark(ctx, kind, x, y, r) {
  ctx.beginPath();
  ctx.arc(x, y, r, 0, Math.PI * 2);
  ctx.fillStyle = kind === 'right' ? '#9fd6b8' : kind === 'wrong' ? '#6e181a' : '#d8cdbb';
  ctx.fill();
  ctx.strokeStyle = '#2a0f0a';
  ctx.lineWidth = 3;
  ctx.setLineDash([]);
  ctx.stroke();
  ctx.lineCap = 'round';
  ctx.lineJoin = 'round';
  const g = r * 0.42;
  ctx.beginPath();
  if (kind === 'right') {
    ctx.strokeStyle = '#2a0f0a';
    ctx.lineWidth = 3.4;
    ctx.moveTo(x - g * 1.1, y + g * 0.1);
    ctx.lineTo(x - g * 0.2, y + g * 1.0);
    ctx.lineTo(x + g * 1.3, y - g * 0.9);
  } else if (kind === 'wrong') {
    ctx.strokeStyle = '#faeacf';
    ctx.lineWidth = 3.4;
    ctx.moveTo(x - g, y - g); ctx.lineTo(x + g, y + g);
    ctx.moveTo(x + g, y - g); ctx.lineTo(x - g, y + g);
  } else {
    ctx.strokeStyle = '#2a0f0a';
    ctx.lineWidth = 3;
    ctx.arc(x, y, g * 1.2, 0, Math.PI * 2);
  }
  ctx.stroke();
}

// the body of a thing, by kind, centred on x,y; `fill` and `stroke` say what the chain answered
function drawThing(ctx, kind, x, y, fill, stroke, dash) {
  ctx.beginPath();
  if (kind === 'barrel') ctx.ellipse(x, y, 26, 24, 0, 0, Math.PI * 2);
  else if (kind === 'keg') ctx.ellipse(x, y, 20, 17, 0, 0, Math.PI * 2);
  else if (kind === 'chandelier') { ctx.moveTo(x - 34, y + 12); ctx.lineTo(x - 18, y - 16); ctx.lineTo(x + 18, y - 16); ctx.lineTo(x + 34, y + 12); ctx.closePath(); }
  else if (kind === 'bell') { ctx.moveTo(x - 24, y + 16); ctx.quadraticCurveTo(x - 24, y - 22, x, y - 22); ctx.quadraticCurveTo(x + 24, y - 22, x + 24, y + 16); ctx.closePath(); }
  else if (kind === 'sign') { ctx.rect(x - 38, y - 15, 76, 30); }
  else { ctx.moveTo(x - 17, y - 20); ctx.lineTo(x + 17, y - 20); ctx.lineTo(x + 20, y + 18); ctx.lineTo(x - 20, y + 18); ctx.closePath(); }
  ctx.fillStyle = fill;
  ctx.fill();
  ctx.strokeStyle = stroke;
  ctx.lineWidth = 4;
  ctx.setLineDash(dash || []);
  ctx.stroke();
  ctx.setLineDash([]);
}

// drawPic paints the rigging into a box with the layout's own coordinates, scaled to fit and centred:
// ropes, then each thing with a tag that carries its name and, after an answer, its mark.
function drawPic(ctx, pic, bx, by, bw, bh, measure) {
  const xs = pic.nodes.map((n) => n.x), ys = pic.nodes.map((n) => n.y);
  const x0 = Math.min(...xs), x1 = Math.max(...xs), y0 = Math.min(...ys), y1 = Math.max(...ys);
  const padX = 80, padTop = 36, padBottom = 74; // the tags hang below the things
  const k = Math.min((bw - 2 * padX) / Math.max(1, x1 - x0), (bh - padTop - padBottom) / Math.max(1, y1 - y0), 1.7);
  const ox = bx + (bw - (x1 - x0) * k) / 2 - x0 * k, oy = by + padTop - y0 * k;
  const at = (n) => [ox + n.x * k, oy + n.y * k];
  // the tag text is as large as the neighbours allow, never under 20 px
  let fs = 26;
  const rows = {};
  for (const n of pic.nodes) if (!n.hook) (rows[Math.round(n.y)] ||= []).push(n);
  const fits = (size) => {
    ctx.font = `700 ${size}px ${FONTS.mono}`;
    return Object.values(rows).every((row) => {
      const sorted = row.slice().sort((a, b) => a.x - b.x);
      return sorted.every((n, i) => i === 0 || (n.x - sorted[i - 1].x) * k >= (measure(n.name) + measure(sorted[i - 1].name)) / 2 + 34);
    });
  };
  while (fs > 20 && !fits(fs)) fs -= 1;
  ctx.lineWidth = 4;
  for (const r of pic.ropes) {
    const [ax, ay] = at(pic.nodes[r.a]), [cx, cy] = at(pic.nodes[r.b]);
    ctx.strokeStyle = r.cut ? '#c23a22' : '#2a0f0a';
    ctx.setLineDash(r.cut ? [12, 9] : []);
    ctx.beginPath();
    ctx.moveTo(ax, ay);
    ctx.lineTo(cx, cy);
    ctx.stroke();
  }
  ctx.setLineDash([]);
  for (const n of pic.nodes) {
    const [x, y] = at(n);
    if (n.hook) {
      ctx.beginPath();
      ctx.fillStyle = '#2a0f0a';
      ctx.arc(x, y, 9, 0, Math.PI * 2);
      ctx.fill();
      continue;
    }
    // a thing the chain kept is solid; one it removed is hollow with a dashed edge
    if (n.fell) drawThing(ctx, n.kind, x, y, '#faeacf', '#c23a22', [6, 5]);
    else drawThing(ctx, n.kind, x, y, '#d9a441', '#2a0f0a');
    ctx.font = `700 ${fs}px ${FONTS.mono}`;
    const tw = measure(n.name) + 26, th = fs + 14, tx = x - tw / 2, ty = y + 36;
    roundRect(ctx, tx, ty, tw, th, th / 2);
    ctx.fillStyle = n.fell ? '#2a0f0a' : '#9fd6b8';
    ctx.fill();
    ctx.strokeStyle = '#2a0f0a';
    ctx.lineWidth = 3;
    ctx.stroke();
    ctx.fillStyle = n.fell ? '#faeacf' : '#2a0f0a';
    ctx.fillText(n.name, x - measure(n.name) / 2, ty + th * 0.72);
    if (n.mark) drawMark(ctx, n.mark, tx + tw - 4, ty + 2, 15);
  }
}

function roundRect(ctx, x, y, w, h, r) {
  ctx.beginPath();
  ctx.moveTo(x + r, y);
  ctx.arcTo(x + w, y, x + w, y + h, r);
  ctx.arcTo(x + w, y + h, x, y + h, r);
  ctx.arcTo(x, y + h, x, y, r);
  ctx.arcTo(x, y, x + w, y, r);
  ctx.closePath();
}

// saveCard hands the card to the share sheet where the device has one, and downloads the picture otherwise.
export async function saveCard(canvas, name = 'cut-loose-tonight.png') {
  const blob = await new Promise((res) => canvas.toBlob(res, 'image/png'));
  if (!blob) return false;
  const file = new File([blob], name, { type: 'image/png' });
  if (navigator.canShare && navigator.canShare({ files: [file] })) {
    try {
      await navigator.share({ files: [file], title: 'Cut Loose' });
      return true;
    } catch {
      /* cancelled or refused: fall through to the download */
    }
  }
  const a = document.createElement('a');
  a.href = URL.createObjectURL(blob);
  a.download = name;
  document.body.appendChild(a);
  a.click();
  a.remove();
  setTimeout(() => URL.revokeObjectURL(a.href), 4000);
  return true;
}
