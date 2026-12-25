// Works out the camera of a shot, picture by picture: node cams.mjs spec.json out/name   (reads out/name.head.json, writes out/name.cams.json)
import fs from "node:fs";
export function build(spec, head) {
  const B = head.base, inv = (w) => { const x = w[0] - B[0], y = w[1] - B[1], z = w[2] - B[2]; return [B[3] * x + B[6] * y + B[9] * z, B[4] * x + B[7] * y + B[10] * z, B[5] * x + B[8] * y + B[11] * z]; };
  const out = (p) => [0, 1, 2].map((i) => B[i] + B[3 + i * 3] * p[0] + B[4 + i * 3] * p[1] + B[5 + i * 3] * p[2]);
  const N = spec.frames, T = head.tracks;
  // where a followed thing is at a fraction of a picture; soft = smoothed over so many pictures
  const memo = new Map();
  const track = (i, bone, soft) => {
    const key = `${i}|${bone}|${soft}`; if (memo.has(key)) return memo.get(key);
    let raw = T.map((r) => (r[i - 1] ? inv(r[i - 1][bone] || r[i - 1].root) : null));
    let last = raw.find(Boolean) || [0, 0, 0]; raw = raw.map((p) => (last = p || last));
    if (soft) raw = raw.map((_, n) => { let w = 0, s = [0, 0, 0]; for (let k = -soft * 2; k <= soft * 2; k++) { const q = Math.exp(-((k / soft) ** 2)), p = raw[Math.min(N - 1, Math.max(0, n + k))]; w += q; for (let j = 0; j < 3; j++) s[j] += p[j] * q; } return s.map((v) => v / w); });
    memo.set(key, raw); return raw;
  };
  const at = (list, n) => { const m = Math.max(0, Math.min(N - 1, n)), a = Math.floor(m), b = Math.min(N - 1, a + 1), f = m - a; return list[a].map((v, j) => v + (list[b][j] - v) * f); };
  const spot = (q, n) => { if (Array.isArray(q)) return q; const p = at(track(q.on, q.bone || "root", q.soft ?? 4), n); const o = q.off || [0, 0, 0], k = q.keep || [1, 1, 1], h = q.home || [0, 0, 0]; return p.map((v, j) => v * k[j] + h[j] * (1 - k[j]) + o[j]); };
  const keys = spec.cam.keys || [{ n: 0, l: [0, 0, 0], p: [0, 0, 1] }], groups = [];
  keys.forEach((k, i) => { if (!i || k.cut) groups.push([]); groups[groups.length - 1].push(k); });
  const EASE = { lin: (x) => x, in: (x) => x * x, in3: (x) => x ** 3, out: (x) => 1 - (1 - x) ** 2, out3: (x) => 1 - (1 - x) ** 3, out5: (x) => 1 - (1 - x) ** 5, in5: (x) => x ** 5, smooth: (x) => x * x * (3 - 2 * x), snap: (x) => (x < 0.5 ? 16 * x ** 5 : 1 - (-2 * x + 2) ** 5 / 2), back: (x) => 1 + 2.4 * (x - 1) ** 3 + 1.4 * (x - 1) ** 2 };
  // one number along the keys of a group, as a smooth curve through all of them, or by the ease a key asks for
  const curve = (g, get, n) => {
    if (g.length === 1) return get(g[0]);
    let i = 0; while (i < g.length - 2 && n > g[i + 1].n) i++;
    const a = g[i], b = g[i + 1], long = b.n - a.n, x = Math.max(0, Math.min(1, (n - a.n) / long)), A = get(a), Bv = get(b);
    if (a.e && EASE[a.e]) return A + (Bv - A) * EASE[a.e](x);
    const slope = (k) => { const l = g[Math.max(0, k - 1)], r = g[Math.min(g.length - 1, k + 1)]; if (g[k].still) return 0; return l === r ? 0 : (get(r) - get(l)) / (r.n - l.n); };
    const m0 = slope(i) * long, m1 = slope(i + 1) * long, y = n < a.n ? 0 : n > b.n ? 1 : x;
    let v = A * (2 * y ** 3 - 3 * y ** 2 + 1) + m0 * (y ** 3 - 2 * y ** 2 + y) + Bv * (3 * y ** 2 - 2 * y ** 3) + m1 * (y ** 3 - y ** 2);
    if (n > b.n) v += (m1 / long) * (n - b.n); else if (n < a.n) v += (m0 / long) * (n - a.n);
    return v;
  };
  const noise = (s, x) => { const h = (i) => { const q = Math.sin(i * 127.1 + s * 311.7) * 43758.5453; return (q - Math.floor(q)) * 2 - 1; }; const i = Math.floor(x), f = x - i, u = f * f * (3 - 2 * f); return h(i) * (1 - u) + h(i + 1) * u; };
  const R = Math.PI / 180;
  // the camera of an ultimate as the game moves it, with a little more of everything: cam.game { roll:[[n,deg]], push:[[n,studs]], zoom:[[n,factor]] }
  const G = spec.cam.game && head.game, jump = (a, b) => { const d = Math.hypot(...a.p.map((v, j) => v - b.p[j])), da = a.l.map((v, j) => v - a.p[j]), db = b.l.map((v, j) => v - b.p[j]), dot = da.reduce((q, v, j) => q + v * db[j], 0) / (Math.hypot(...da) * Math.hypot(...db)); return d > (spec.cam.game.cut || 9) || dot < 0.9; };
  const cuts = new Set([0]); if (G) for (let n = 1; n < N; n++) if (jump(G[n - 1], G[n])) cuts.add(n);
  const played = (n) => {
    const a = Math.max(0, Math.min(N - 1, Math.floor(n + 1e-6))), b = Math.min(N - 1, a + 1), x = b === a || cuts.has(b) ? 0 : n - a, mix = (k, j) => G[a][k][j] + (G[b][k][j] - G[a][k][j]) * x, num = (k) => G[a][k] + (G[b][k] - G[a][k]) * x;
    const p = [0, 1, 2].map((j) => mix("p", j)), l = [0, 1, 2].map((j) => mix("l", j)), g = spec.cam.game, d = l.map((v, j) => v - p[j]), long = Math.hypot(...d) || 1, push = line(g.push, n);
    let roll = num("roll") + line(g.roll, n), yaw = 0, pitch = 0;
    for (const [n0, amp, decay, freq] of spec.cam.shake || []) if (n >= n0) { const q = amp * Math.exp(-(n - n0) / decay), y = (n - n0) * (freq || 0.7); yaw += q * noise(n0 + 1, y); pitch += q * noise(n0 + 2, y); roll += q * 1.2 * noise(n0 + 3, y); }
    const flat = Math.hypot(d[0], d[2]) || 1, side = [-d[2] / flat, 0, d[0] / flat]; for (let j = 0; j < 3; j++) { p[j] += d[j] / long * push; l[j] += d[j] / long * push + side[j] * yaw * R * long; } l[1] += pitch * R * long;
    return { p: p.map((v) => +v.toFixed(4)), l: l.map((v) => +v.toFixed(4)), f: +(num("f") * (g.zoom ? line(g.zoom, n) : 1)).toFixed(3), roll: +roll.toFixed(3) };
  };
  const line = (list, n) => { if (!list) return 0; let i = 0; while (i < list.length - 1 && n >= list[i + 1][0]) i++; const a = list[i], b = list[i + 1]; if (!b || n <= a[0]) return a[1]; return a[1] + (b[1] - a[1]) * ((n - a[0]) / (b[0] - a[0])); };
  const cam = (n) => {
    if (G) return played(n);
    let g = groups[0]; for (const q of groups) if (q[0].n <= n + 1e-6) g = q;
    if (n < g[0].n && g !== groups[0]) n = g[0].n;
    const L = [0, 1, 2].map((j) => curve(g, (k) => spot(k.l, n)[j], n));
    let P;
    if (g.some((k) => k.o)) {
      const polar = (k) => { if (k.o) return k.o; const p = spot(k.p, n), l = spot(k.l, n), x = p[0] - l[0], z = p[2] - l[2]; return [Math.atan2(x, z) / R, Math.hypot(x, z), p[1] - l[1]]; };
      const a = curve(g, (k) => polar(k)[0], n) * R, d = curve(g, (k) => polar(k)[1], n), h = curve(g, (k) => polar(k)[2], n);
      P = [L[0] + Math.sin(a) * d, L[1] + h, L[2] + Math.cos(a) * d];
    } else P = [0, 1, 2].map((j) => curve(g, (k) => spot(k.p, n)[j], n));
    let f = curve(g, (k) => k.f ?? 50, n), roll = curve(g, (k) => k.r ?? 0, n);
    let yaw = 0, pitch = 0;
    for (const [n0, amp, decay, freq] of spec.cam.shake || []) if (n >= n0) { const a = amp * Math.exp(-(n - n0) / decay), x = (n - n0) * (freq || 0.7); yaw += a * noise(n0 + 1, x); pitch += a * noise(n0 + 2, x); roll += a * 1.2 * noise(n0 + 3, x); }
    if (spec.cam.sway) { const a = spec.cam.sway; yaw += a * noise(5, n * 0.045); pitch += a * noise(6, n * 0.05); roll += a * 0.8 * noise(7, n * 0.04); }
    if (yaw || pitch) { const d = L.map((v, j) => v - P[j]), long = Math.hypot(...d) || 1, flat = Math.hypot(d[0], d[2]) || 1, ry = yaw * R, rp = pitch * R, side = [-d[2] / flat, 0, d[0] / flat]; for (let j = 0; j < 3; j++) L[j] += side[j] * ry * long; L[1] += rp * long; }
    if (spec.cam.floor !== false && P[1] < (spec.cam.floor || 0.5)) P[1] = spec.cam.floor || 0.5;
    return { p: out(P).map((v) => +v.toFixed(4)), l: out(L).map((v) => +v.toFixed(4)), f: +f.toFixed(3), roll: +roll.toFixed(3) };
  };
  const rows = [], shutter = spec.shutter ?? 0.6;
  for (let n = 0; n < N; n++) {
    const c = cam(n), first = G ? cuts.has(n) : groups.some((g) => g[0].n === n), old = first ? (() => { const b = cam(n + shutter), m = (k, j) => 2 * c[k][j] - b[k][j]; return { p: [0, 1, 2].map((j) => m("p", j)), l: [0, 1, 2].map((j) => m("l", j)), f: 2 * c.f - b.f, roll: 2 * c.roll - b.roll }; })() : cam(n - shutter);
    const row = { ...c, was: old };
    if (spec.subject) { const s = track(spec.subject, spec.subjectBone || "root", 0), a = out(at(s, n)), b = out(at(s, n - shutter)); row.subject = a.map((v, j) => +(v - b[j]).toFixed(4)); }
    if (spec.dof) {
      let i = 0; while (i < spec.dof.length - 1 && n >= spec.dof[i + 1].n) i++;
      const a = spec.dof[i], b = spec.dof[i + 1] || a, x = b === a ? 0 : (n - a.n) / (b.n - a.n), far = (k) => { if (k.z) return k.z; const w = out(spot(k.at, n)), d = c.l.map((v, j) => v - c.p[j]), long = Math.hypot(...d); return Math.max(1, w.reduce((s, v, j) => s + (v - c.p[j]) * d[j] / long, 0)); };
      const z = far(a) + (far(b) - far(a)) * x, power = a.power + (b.power - a.power) * x;
      if (power > 0.02) row.dof = [+z.toFixed(2), +power.toFixed(3), a.most || 16];
    }
    if (spec.zoom || spec.split) row.zoom = [0.5, 0.5, line(spec.zoom, n), line(spec.split, n)];
    if (spec.exposure) row.exposure = line(spec.exposure, n);
    rows.push(row);
  }
  if (G) rows.cuts = [...cuts];
  return rows;
}
if (process.argv[1].endsWith("cams.mjs")) {
  const [, , s, o] = process.argv, spec = JSON.parse(fs.readFileSync(s)), head = JSON.parse(fs.readFileSync(o + ".head.json"));
  fs.writeFileSync(o + ".cams.json", JSON.stringify(build(spec, head)));
}
