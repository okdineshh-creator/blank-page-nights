// Cuts the game's own 3D models out as pictures, to stand in for ViewportFrames in the previews.
// node tools/ui/models.js knight ringer [angle] [tier]    -> tools/ui/pictures/ringer.png
const path = require("path"), fs = require("fs"), os = require("os"), { execFileSync } = require("child_process");
const { chromium } = (() => { for (const p of ["playwright", "/opt/node-tools/node_modules/playwright", "/opt/node-tools/node_modules/playwright-core"]) { try { return require(p); } catch {} } throw new Error("Playwright was not found"); })();
const root = path.join(__dirname, "../.."), lune = path.join(root, "tools/bin/lune");
(async () => {
  const list = process.argv.slice(2).map((a) => a.split(":")); // knight:ringer:angle:tier
  execFileSync(path.join(root, "tools/bin/rojo"), ["build", "default.project.json", "-o", "dist/look.rbxl"], { cwd: root });
  fs.mkdirSync(path.join(__dirname, "pictures"), { recursive: true });
  const browser = await chromium.launch({ args: ["--use-angle=swiftshader", "--use-gl=angle", "--enable-unsafe-swiftshader", "--ignore-gpu-blocklist", "--allow-file-access-from-files"] });
  try {
    for (const [kind, id, angle = "24", tier = "0", clip = "idle", name = id] of list) {
      const file = path.join(os.tmpdir(), `look-${id}.json`);
      try { execFileSync(lune, ["run", "tools/lune/look", "--", kind, id, clip, file, tier], { cwd: root, stdio: ["ignore", "ignore", "inherit"] }); } catch { console.log(`no picture of ${id}`); continue; }
      const scene = JSON.parse(fs.readFileSync(file, "utf8"));
      const cell = scene.cells[clip === "idle" ? 0 : 3], c = cell.cam, r = Math.hypot(c.p[0], c.p[2]), a = (angle * Math.PI) / 180;
      const cam = { p: [Math.sin(a) * r, c.p[1], -Math.cos(a) * r], l: c.l, f: c.f };
      const page = await browser.newPage({ viewport: { width: 720, height: 720 } });
      await page.goto("file://" + path.join(root, "tools/view/page.html"));
      await page.waitForFunction("window.ready");
      const url = await page.evaluate(([scene, frame, cam]) => {
        scene.size = [720, 720];
        // the same model on black and on white gives its exact see-through parts
        const shot = (color) => { scene.env = { ...scene.env, sky: [color, color, color], floor: null, fog: null, bloom: 0.25 }; window.load(scene); window.draw(frame, cam); const c = document.createElement("canvas"); c.width = c.height = 720; const g = c.getContext("2d"); g.drawImage(document.querySelector("canvas"), 0, 0); return g.getImageData(0, 0, 720, 720); };
        const b = shot("#000000"), w = shot("#ffffff"), out = new ImageData(720, 720);
        let x0 = 720, y0 = 720, x1 = 0, y1 = 0;
        for (let i = 0; i < b.data.length; i += 4) {
          const d = (w.data[i] - b.data[i] + w.data[i + 1] - b.data[i + 1] + w.data[i + 2] - b.data[i + 2]) / 3, al = Math.max(0, Math.min(255, 255 - d));
          for (let k = 0; k < 3; k++) out.data[i + k] = al > 2 ? Math.min(255, (b.data[i + k] * 255) / al) : 0;
          out.data[i + 3] = al;
          if (al > 90) { const x = (i / 4) % 720, y = Math.floor(i / 4 / 720); x0 = Math.min(x0, x); x1 = Math.max(x1, x); y0 = Math.min(y0, y); y1 = Math.max(y1, y); }
        }
        const pad = 10; x0 = Math.max(0, x0 - pad); y0 = Math.max(0, y0 - pad); x1 = Math.min(720, x1 + pad); y1 = Math.min(720, y1 + 2);
        const full = document.createElement("canvas"); full.width = full.height = 720; full.getContext("2d").putImageData(out, 0, 0);
        const cut = document.createElement("canvas"); cut.width = x1 - x0; cut.height = y1 - y0; cut.getContext("2d").drawImage(full, -x0, -y0);
        return cut.toDataURL("image/png");
      }, [scene, cell.frame, cam]);
      fs.writeFileSync(path.join(__dirname, "pictures", name + ".png"), Buffer.from(url.split(",")[1], "base64"));
      console.log(`${name}.png`);
      await page.close();
    }
  } finally { await browser.close(); }
})();
