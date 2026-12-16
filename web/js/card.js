// The result card for tonight's rigging: a picture to save or share with the
// score, a grid of the calls, the rule that fired, and the block and the
// transaction. The model is plain data (and tested); drawCard paints it.

const dayText = (day) => new Date(day * 86400000).toISOString().slice(0, 10);

// cardModel gathers what the card says. `calls` is one entry per thing that was standing: its short name and whether the call was right.
export function cardModel({ day, right, total, calls, rule, rope, height, link, netLabel, streak }) {
  return {
    title: 'Cut Loose',
    sub: `Tonight, ${dayText(day)}`,
    score: `${right} of ${total} right`,
    calls: calls.map((c) => ({ name: c.name, ok: !!c.ok })),
    rule: rule || '',
    where: `Rope ${rope} was cut${height ? ' at block ' + Number(height).toLocaleString('en-US') : ''} on ${netLabel}`,
    link: link || '',
    streak: streak && streak.count > 1 ? `${streak.count} nights in a row` : streak ? 'First night of a streak' : '',
  };
}

export function drawCard(canvas, m) {
  const ctx = canvas.getContext('2d');
  const W = canvas.width, H = canvas.height;
  ctx.fillStyle = '#e8572a';
  ctx.fillRect(0, 0, W, H);
  ctx.fillStyle = '#faeacf';
  ctx.strokeStyle = '#2a0f0a';
  ctx.lineWidth = 8;
  roundRect(ctx, 50, 50, W - 100, H - 100, 36);
  ctx.fill();
  ctx.stroke();
  const serif = '"Alfa Slab One", "Rockwell", Georgia, serif';
  const sans = '"Jost", "Helvetica Neue", Arial, sans-serif';
  const mono = '"JetBrains Mono", "Courier New", monospace';
  ctx.textBaseline = 'alphabetic';
  ctx.fillStyle = '#7a1a1a';
  ctx.font = `64px ${serif}`;
  ctx.fillText(m.title, 100, 160);
  ctx.fillStyle = '#2a0f0a';
  ctx.font = `600 36px ${sans}`;
  ctx.fillText(m.sub, 100, 215);
  ctx.font = `84px ${serif}`;
  ctx.fillStyle = '#3c7464';
  ctx.fillText(m.score, 100, 330);
  // the calls: a square for each thing, green when the call was right, red when wrong
  const cols = 3;
  const cw = (W - 200) / cols;
  m.calls.slice(0, 12).forEach((c, i) => {
    const x = 100 + (i % cols) * cw, y = 380 + Math.floor(i / cols) * 92;
    ctx.fillStyle = c.ok ? '#3c7464' : '#c23a22';
    roundRect(ctx, x, y, 64, 64, 12);
    ctx.fill();
    ctx.fillStyle = '#faeacf';
    ctx.font = `700 44px ${sans}`;
    ctx.fillText(c.ok ? '✓' : '✗', x + 14, y + 47);
    ctx.fillStyle = '#2a0f0a';
    ctx.font = `600 30px ${sans}`;
    ctx.fillText(fit(ctx, c.name, cw - 96), x + 80, y + 45);
  });
  const rows = Math.ceil(Math.min(m.calls.length, 12) / cols);
  let y = 380 + rows * 92 + 40;
  ctx.fillStyle = '#2a0f0a';
  ctx.font = `600 34px ${sans}`;
  y = wrap(ctx, m.rule, 100, y, W - 200, 44);
  y += 24;
  ctx.font = `600 30px ${sans}`;
  y = wrap(ctx, m.where, 100, y, W - 200, 40);
  if (m.streak) {
    ctx.fillStyle = '#7a1a1a';
    ctx.font = `700 34px ${sans}`;
    ctx.fillText(m.streak, 100, H - 170);
  }
  ctx.fillStyle = '#2a0f0a';
  ctx.font = `600 22px ${mono}`;
  wrap(ctx, m.link, 100, H - 120, W - 200, 28);
}

function fit(ctx, text, max) {
  if (ctx.measureText(text).width <= max) return text;
  let t = text;
  while (t.length > 3 && ctx.measureText(t + '…').width > max) t = t.slice(0, -1);
  return t + '…';
}

function wrap(ctx, text, x, y, max, line) {
  const words = String(text).split(/(?<=[ /])/);
  let row = '';
  for (const w of words) {
    if (row && ctx.measureText(row + w).width > max) {
      ctx.fillText(row, x, y);
      y += line;
      row = w;
    } else row += w;
  }
  if (row) {
    ctx.fillText(row, x, y);
    y += line;
  }
  return y;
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
