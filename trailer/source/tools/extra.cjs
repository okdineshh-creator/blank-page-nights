// things in the air that are not part of a game effect: embers, dust and loose pages, which hang there while time stands still
// spec.extra: { embers: { n, box:[x,y,z], at:[x,y,z], rise, size, c:[...], b }, pages: { n, at, box, spin }, lights: [{ at | on, bone, off, c, r, power, keys }] }
const hash = (i, k) => { const s = Math.sin(i * 127.1 + k * 311.7 + 17.3) * 43758.5453; return s - Math.floor(s); };
module.exports = (spec, n, head) => {
  const e = spec.extra, B = head.base, T = head.times[n], out = [], R = Math.PI / 180;
  const world = (p) => [0, 1, 2].map((i) => B[i] + B[3 + i * 3] * p[0] + B[4 + i * 3] * p[1] + B[5 + i * 3] * p[2]);
  const rgb = (c) => { const v = parseInt(c.slice(1), 16); return [(v >> 16) / 255, ((v >> 8) & 255) / 255, (v & 255) / 255]; };
  for (const m of [].concat(e.embers || [])) {
    const q = [];
    for (let i = 0; i < m.n; i++) {
      const s = i + (m.seed || 0) * 1000, t = T + 40, rise = (m.rise || 2) * (0.5 + hash(s, 1)), box = m.box, y0 = hash(s, 3) * box[1];
      let y = (y0 + rise * t) % box[1]; if (y < 0) y += box[1];
      const x = (hash(s, 2) - 0.5) * box[0] + Math.sin(t * (0.6 + hash(s, 5)) + i) * 0.6 + (m.wind ? m.wind[0] * T : 0), z = (hash(s, 4) - 0.5) * box[2] + Math.cos(t * (0.5 + hash(s, 6)) + i) * 0.6 + (m.wind ? m.wind[1] * T : 0);
      const c = rgb(m.c[Math.floor(hash(s, 7) * m.c.length)]), edge = Math.min(1, y / 2, (box[1] - y) / 3), size = m.size * (0.35 + 1.2 * hash(s, 8) ** 3), p = world([m.at[0] + x, m.at[1] + y, m.at[2] + z]);
      q.push(...p.map((v) => +v.toFixed(3)), +size.toFixed(3), 0, +(hash(s, 9) * 360).toFixed(0), ...c, +(edge * (m.a || 0.9) * (0.6 + 0.4 * Math.sin(t * 9 + i))).toFixed(3));
    }
    out.push({ k: "par", t: m.t || "glow", g: m.g ?? 1, b: m.b || 3, l: m.l || 0, z: 0, fly: false, q });
  }
  for (const m of [].concat(e.pages || [])) for (let i = 0; i < m.n; i++) {
    const s = i + 7000 + (m.seed || 0) * 100, t = T * (m.speed || 1), p = [0, 1, 2].map((k) => m.at[k] + (hash(s, k) - 0.5) * m.box[k] + (m.drift ? m.drift[k] * t : 0)), a = [0, 1, 2].map((k) => (hash(s, k + 5) * 360 + t * 200 * (hash(s, k + 9) - 0.5)) * R);
    const [ca, sa, cb, sb, cc, sc] = [Math.cos(a[0]), Math.sin(a[0]), Math.cos(a[1]), Math.sin(a[1]), Math.cos(a[2]), Math.sin(a[2])], k = (m.size || 1) * (0.7 + 0.6 * hash(s, 20));
    const r = [cb * cc, -cb * sc, sb, sa * sb * cc + ca * sc, -sa * sb * sc + ca * cc, -sa * cb, -ca * sb * cc + sa * sc, ca * sb * sc + sa * cc, ca * cb];
    out.push({ k: "box", p: [...world(p), ...r].map((v) => +v.toFixed(4)), s: [0.9 * k, 0.03, 1.25 * k], c: m.c || "#E9DDC2", a: 1, m: "smooth", o: m.line === false ? undefined : 1 });
  }
  for (const l of e.lights || []) {
    let p = l.at && world(l.at); if (l.on) { const row = head.tracks[n][l.on - 1]; if (!row) continue; const b = row[l.bone] || row.root, o = l.off || [0, 0, 0]; const w = world(o); p = b.map((v, i) => v + w[i] - B[i]); }
    let power = l.power; if (l.keys) { let i = 0; while (i < l.keys.length - 1 && n >= l.keys[i + 1][0]) i++; const a = l.keys[i], b = l.keys[i + 1] || a, x = b === a ? 0 : Math.max(0, (n - a[0]) / (b[0] - a[0])); power = a[1] + (b[1] - a[1]) * x; }
    if (power > 0.01) out.unshift({ k: "light", p, c: l.c, r: l.r, power });
  }
  return out;
};
