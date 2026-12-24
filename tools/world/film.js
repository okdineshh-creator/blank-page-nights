// node tools/world/film.js scene.json clip.mp4 [width, 960] [height, 540]     a short clip of an area, see tools/world/look.luau
const path = require("path"), fs = require("fs"), { spawnSync } = require("child_process");
let pw;
for (const p of ["playwright", "/opt/node-tools/node_modules/playwright", "playwright-core", "/opt/node-tools/node_modules/playwright-core"]) { try { pw = require(p); break; } catch {} }
if (!pw) { console.error("Playwright was not found"); process.exit(1); }
(async () => {
  const [, , input, clip, wide, high] = process.argv;
  const scene = JSON.parse(fs.readFileSync(input, "utf8"));
  scene.size = [Number(wide) || 960, Number(high) || 540];
  const shots = clip.replace(/\.\w+$/, "-frames");
  fs.rmSync(shots, { recursive: true, force: true });
  fs.mkdirSync(shots, { recursive: true });
  const browser = await pw.chromium.launch({ args: ["--use-angle=swiftshader", "--use-gl=angle", "--enable-unsafe-swiftshader", "--ignore-gpu-blocklist", "--allow-file-access-from-files"] });
  try {
    const page = await browser.newPage({ viewport: { width: scene.size[0], height: scene.size[1] } });
    page.setDefaultTimeout(240000);
    page.on("pageerror", (e) => { console.error("page error:", e.message); process.exitCode = 1; });
    await page.goto("file://" + path.join(__dirname, "view.html"));
    await page.waitForFunction("window.ready");
    await page.evaluate((s) => { window.film = s; }, scene);
    const t = Date.now();
    for (let f = 0; f < scene.frames.length; f++) {
      const url = await page.evaluate((f) => {
        const { moved, cam } = window.film.frames[f];
        for (const m of moved) for (let k = 0; k < 12; k++) window.film.shapes[m[0]][8 + k] = m[1 + k];
        window.load(window.film);
        return window.shoot(cam, 0.92);
      }, f);
      fs.writeFileSync(path.join(shots, String(f).padStart(4, "0") + ".jpg"), Buffer.from(url.split(",")[1], "base64"));
      if (f % 12 === 0) console.log(`${f} of ${scene.frames.length}, ${((Date.now() - t) / 1000 / (f + 1)).toFixed(1)} s each`);
    }
  } finally { await browser.close(); }
  const made = spawnSync("ffmpeg", ["-y", "-loglevel", "error", "-framerate", String(scene.rate), "-i", path.join(shots, "%04d.jpg"), "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "20", "-movflags", "+faststart", clip], { stdio: "inherit" });
  process.exitCode = made.status || process.exitCode;
  console.log(clip);
})();
