// The result card for tonight's rigging: a picture to save or share with the
// score, a grid of the calls, the rule that fired, and the block and the start of
// the transaction hash. The model is plain data (and tested); drawCard paints it
// in the fonts the page itself loads, and reports whether anything ran off the card.

const dayText = (day) => new Date(day * 86400000).toISOString().slice(0, 10);

// cardModel gathers what the card says. `calls` is one entry per thing that was standing: its name and whether the call was right.
export function cardModel({ day, right, total, calls, rule, rope, height, hash, netLabel, streak, pic }) {
  return {
    pic: pic || null,
    title: 'Cut Loose',
    sub: `Tonight, ${dayText(day)}`,
    score: total ? `${right} of ${total} right` : 'Nothing fell, nothing called',
    calls: calls.map((c) => ({ name: c.name, ok: !!c.ok })),
    rule: rule || '',
    where: `Rope ${rope} was cut${height ? ' at block ' + Number(height).toLocaleString('en-US') : ''} on ${netLabel}`,
    tx: hash ? `tx ${hash.slice(0, 8)}…` : '',
    streak: streak && streak.count > 1 ? `${streak.count} nights in a row` : streak ? 'First night of a streak' : '',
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
  // the calls: a square for each thing, green when the call was right, red when wrong; the name wraps to two lines
  const cols = 3, cw = span / cols, rowH = 104;
  const calls = m.calls.slice(0, 15);
  calls.forEach((c, i) => {
    const x = left + (i % cols) * cw, y = 400 + Math.floor(i / cols) * rowH;
    ctx.fillStyle = c.ok ? '#3c7464' : '#c23a22';
    roundRect(ctx, x, y, 60, 60, 12);
    ctx.fill();
    ctx.fillStyle = '#faeacf';
    ctx.font = `700 42px ${FONTS.sans}`;
    ctx.fillText(c.ok ? '✓' : '✗', x + 13, y + 45);
    ctx.fillStyle = '#2a0f0a';
    ctx.font = `600 27px ${FONTS.sans}`;
    const lines = wrapLines(measure, c.name, cw - 84).slice(0, 2);
    lines.forEach((l, k) => {
      if (measure(l) > cw - 84 + 0.5) over++;
      ctx.fillText(l, x + 72, y + (lines.length === 1 ? 40 : 28) + k * 30);
    });
  });
  let y = 400 + Math.ceil(calls.length / cols) * rowH + 30;
  ctx.fillStyle = '#2a0f0a';
  ctx.font = `600 34px ${FONTS.sans}`;
  y = para(m.rule, left, y, span, 44) + 16;
  ctx.font = `600 30px ${FONTS.sans}`;
  y = para(m.where, left, y, span, 40);
  ctx.font = `700 26px ${FONTS.mono}`;
  if (m.tx) y = para(m.tx, left, y + 8, span, 34);
  if (m.streak) {
    ctx.fillStyle = '#7a1a1a';
    ctx.font = `700 36px ${FONTS.sans}`;
    ctx.fillText(m.streak, left, H - 110);
  }
  // the rigging after the cut, small: ropes, what fell (hollow, red) and what stayed (green)
  if (m.pic && m.pic.nodes.length) {
    const top = y + 26, bottom = H - 190;
    if (bottom - top >= 100) drawPic(ctx, m.pic, left, top, span, bottom - top);
    ctx.fillStyle = '#2a0f0a';
    ctx.font = `600 24px ${FONTS.sans}`;
    ctx.fillText('Green: still stored. Red, hollow: not found. Dashed: cut.', left, H - 148);
  } else if (y > H - 150) over++;
  canvas.dataset.overflow = String(over);
  return over;
}

// drawPic paints the rigging into a box, scaled to fit and centred
function drawPic(ctx, pic, bx, by, bw, bh) {
  const xs = pic.nodes.map((n) => n.x), ys = pic.nodes.map((n) => n.y);
  const x0 = Math.min(...xs), x1 = Math.max(...xs), y0 = Math.min(...ys), y1 = Math.max(...ys);
  const pad = 22;
  const k = Math.min((bw - 2 * pad) / Math.max(1, x1 - x0), (bh - 2 * pad) / Math.max(1, y1 - y0), 1.6);
  const ox = bx + (bw - (x1 - x0) * k) / 2 - x0 * k, oy = by + (bh - (y1 - y0) * k) / 2 - y0 * k;
  const at = (n) => [ox + n.x * k, oy + n.y * k];
  ctx.lineWidth = 4;
  for (const r of pic.ropes) {
    const [ax, ay] = at(pic.nodes[r.a]), [cx, cy] = at(pic.nodes[r.b]);
    ctx.strokeStyle = r.cut ? '#c23a22' : '#2a0f0a';
    ctx.setLineDash(r.cut ? [10, 8] : []);
    ctx.beginPath();
    ctx.moveTo(ax, ay);
    ctx.lineTo(cx, cy);
    ctx.stroke();
  }
  ctx.setLineDash([]);
  for (const n of pic.nodes) {
    const [x, y] = at(n);
    ctx.beginPath();
    if (n.hook) {
      ctx.fillStyle = '#2a0f0a';
      ctx.arc(x, y, 7, 0, Math.PI * 2);
      ctx.fill();
      continue;
    }
    ctx.arc(x, y, 15, 0, Math.PI * 2);
    if (n.fell) {
      ctx.fillStyle = '#faeacf';
      ctx.fill();
      ctx.strokeStyle = '#c23a22';
      ctx.lineWidth = 4;
      ctx.setLineDash([5, 4]);
      ctx.stroke();
      ctx.setLineDash([]);
    } else {
      ctx.fillStyle = '#3c7464';
      ctx.fill();
      ctx.strokeStyle = '#2a0f0a';
      ctx.lineWidth = 3;
      ctx.stroke();
    }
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
