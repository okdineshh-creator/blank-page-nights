// Draws a shot: node film.cjs name out-folder [W H] [--at 0,12,24 | --from a --to b] [--q .95]
// reads specs/name.json, shots/name.l (what stands there), shots/name.cams.json (the camera)
const path = require("path"), fs = require("fs"), T = "/home/claude/trailer";
const RGB = new Set(["#ff3050", "#28c8ff", "#78ff5a"]);
let pw; for (const p of ["playwright", "/opt/node-tools/node_modules/playwright"]) { try { pw = require(p); break; } catch {} }
const args = process.argv.slice(2), opt = {}; const pos = [];
for (let i = 0; i < args.length; i++) if (args[i].startsWith("--")) opt[args[i].slice(2)] = args[++i]; else pos.push(args[i]);
(async () => {
  const [name, out, W = 1920, H = 1080] = pos, spec = JSON.parse(fs.readFileSync(`${T}/specs/${name}.json`)), S = `${T}/shots/${spec.sim || name}`;
  const lines = fs.readFileSync(S + ".l", "utf8").split("\n"), cams = JSON.parse(fs.readFileSync(`${T}/shots/${name}.cams.json`));
  const world = JSON.parse(fs.readFileSync(spec.world ? path.resolve("/home/claude/bpn16/out/world", spec.world + ".json") : `/home/claude/bpn16/out/world/${spec.area}.json`));
  fs.mkdirSync(out, { recursive: true });
  let list = opt.at ? opt.at.split(",").map(Number) : []; if (!opt.at) for (let n = +(opt.from || 0); n < +(opt.to || lines.length); n += +(opt.step || 1)) list.push(n);
  if (opt.skip) list = list.filter((n) => !fs.existsSync(`${out}/${String(n).padStart(4, "0")}.jpg`));
  const browser = await pw.chromium.launch({ args: ["--use-angle=swiftshader", "--use-gl=angle", "--enable-unsafe-swiftshader", "--ignore-gpu-blocklist", "--allow-file-access-from-files", "--js-flags=--max-old-space-size=6000"] });
  try {
    const page = await browser.newPage({ viewport: { width: 640, height: 360 } }); page.setDefaultTimeout(300000);
    page.on("pageerror", (e) => { console.error("page error:", e.message); process.exitCode = 1; });
    page.on("console", (m) => { if (m.type() === "error") console.error("page:", m.text().slice(0, 600)); });
    await page.goto("file://" + path.join(__dirname, "lens.html")); await page.waitForFunction("window.ready3");
    if (spec.nofolk) { const go = new Set((world.frames[0]?.moved || []).map((m) => m[0])); world.shapes = world.shapes.filter((q, i) => !(go.has(i) && q[9] < 14 && q[10] > 20)); } // nobody in the town
    if (spec.clear) world.shapes = world.shapes.filter((s) => !spec.clear.some(([x, z, r, low = 0.6, high = 1e9]) => (s[8] - x) ** 2 + (s[10] - z) ** 2 < r * r && s[9] + Math.abs(s[6]) / 2 > low && s[9] < high));
    if (spec.veil) world.shapes = world.shapes.filter((s) => !(s[2] < 0.2 && s[6] > 15 && Math.hypot(s[8] - spec.veil[0], s[10] - spec.veil[1]) < spec.veil[2])); // shafts of light in which somebody stands: the game hides them too
    if (spec.nomist) world.mists = [];
    await page.evaluate((d) => window.open3(d), { world, size: [+W, +H], focus: spec.focus || [0, 0, 0], shadow: spec.shadow || 60, lamps: spec.lamps || 7, glows: spec.glows || 5, env: spec.env, sharp: spec.sharp });
    const walls = spec.walls ? JSON.parse(fs.readFileSync(`${T}/walls/${spec.area}.json`)) : null;
    const head = JSON.parse(fs.readFileSync(S + ".head.json")), B = head.base;
    for (const n of list) {
      const t0 = Date.now(), f = JSON.parse(lines[n]), c = cams[n];
      if (!spec.rgb) f.fx = f.fx.filter((x) => !(RGB.has(x.c) && x.k !== "box" && x.k !== "ball")); // the game's two-frame colour split would stand far too long at 30 pictures a second
      if (spec.drop) f.fx = f.fx.filter((x) => !spec.drop.includes(x.k + ":" + (x.t || x.m || "")));
      if (spec.norings) f.fx = f.fx.filter((x) => !(x.k === "ring" && Math.max(...[].concat(x.s || x.r || 0)) > spec.norings));
      if (spec.hide) f.fx = f.fx.filter((x) => !spec.hide.some((h) => x.c === h.c && (!h.k || x.k === h.k) && (!h.thin || (x.s && Math.abs(x.s[2] - h.thin) < 0.03))));
      if (spec.near) f.fx = f.fx.filter((x) => { if (x.k !== "ball" || x.o) return true; const z = Math.max(...[].concat(x.s)); return z < 1 || Math.hypot(x.p[0] - c.p[0], x.p[1] - c.p[1], x.p[2] - c.p[2]) > spec.near + z / 2; }); // balls of an effect that would fly right through the lens
      if (spec.recolor) for (const x of f.fx) if (spec.recolor[x.c]) [x.c, x.m] = spec.recolor[x.c];
      if (walls) for (const k in spec.walls) if (n < spec.walls[k]) f.fx.push(...walls[+k].pieces);
      if (spec.extra) f.fx.push(...require(path.join(__dirname, "extra.cjs"))(spec, n, head));
      const focus = spec.focus || [c.l[0], 0, c.l[2]];
      const url = await page.evaluate(([f, c, o]) => { window.paint(f, c, c.was, o); return window.take(o.q); }, [f, c, { focus, shadow: spec.shadow || 60, subject: c.subject, dof: c.dof, zoom: c.zoom, exposure: c.exposure, seed: n % 64, grass: spec.grass, q: +(opt.q || 0.95) }]);
      fs.writeFileSync(`${out}/${String(n).padStart(4, "0")}.jpg`, Buffer.from(url.split(",")[1], "base64"));
      if (opt.log || n === list[0]) console.log(name, n, `${((Date.now() - t0) / 1000).toFixed(1)}s`, f.fx.length, "pieces");
    }
  } finally { await browser.close(); }
})();
