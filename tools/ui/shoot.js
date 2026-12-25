// node tools/ui/shoot.js scene.json out.jpg|png [scale]     one picture        node tools/ui/shoot.js scene.json out.mp4   a film
const path = require("path"), fs = require("fs"), os = require("os"), { spawn } = require("child_process");
let pw;
for (const p of ["playwright", "/opt/node-tools/node_modules/playwright", "playwright-core", "/opt/node-tools/node_modules/playwright-core"]) { try { pw = require(p); break; } catch {} }
if (!pw) { console.error("Playwright was not found"); process.exit(1); }
const dir = path.join(__dirname, "pictures");
const pictures = fs.existsSync(dir) ? fs.readdirSync(dir).filter((f) => /\.(png|jpg|svg)$/.test(f)) : [];

async function open(browser, scene) {
  const page = await browser.newPage({ viewport: { width: scene.size[0], height: scene.size[1] }, deviceScaleFactor: scene.sharp || (scene.size[0] < 900 ? 2 : 1) });
  page.on("pageerror", (e) => { console.error("page error:", e.message); process.exitCode = 1; });
  page.on("console", (m) => { if (m.type() === "error" && !/ERR_FILE_NOT_FOUND/.test(m.text())) console.error("page:", m.text()); });
  await page.goto("file://" + path.join(__dirname, "page.html"));
  await page.waitForFunction("window.ready");
  await page.evaluate((list) => { for (const f of list) window.pictures[f.replace(/\.\w+$/, "")] = "pictures/" + f; }, pictures);
  await page.evaluate((s) => { window.scene = JSON.parse(s); }, JSON.stringify(scene)); // as one text, a long film is too much otherwise
  return page;
}

// several browsers draw a film together, each one a part of it, and the parts are joined in the right order
async function film(scene, output) {
  const count = scene.frames.length, parts = Math.min(os.cpus().length, Math.ceil(count / 20)), each = Math.ceil(count / parts), shots = [];
  await Promise.all([...Array(parts).keys()].map(async (k) => {
    const browser = await pw.chromium.launch({ args: ["--allow-file-access-from-files"] });
    try {
      const mine = (list) => list && list.slice(k * each, (k + 1) * each);
      const page = await open(browser, { ...scene, frames: mine(scene.frames), backs: mine(scene.backs) });
      for (let i = k * each; i < Math.min(count, (k + 1) * each); i++) {
        await page.evaluate((n) => { window.show(window.scene, n); return Promise.all([...document.images].map((im) => im.decode().catch(() => 0))); }, i - k * each);
        shots[i] = await page.screenshot({ type: "jpeg", quality: 92 });
      }
    } finally { await browser.close(); }
  }));
  const a = ["-y", "-loglevel", "error", "-f", "image2pipe", "-framerate", String(scene.fps || 30), "-c:v", "mjpeg", "-i", "-"];
  if (output.endsWith(".gif")) a.push("-vf", "split[a][b];[a]palettegen=max_colors=128[p];[b][p]paletteuse=dither=bayer:bayer_scale=4", output); else a.push("-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "20", "-movflags", "+faststart", "-vf", "pad=ceil(iw/2)*2:ceil(ih/2)*2", output);
  const ff = spawn("ffmpeg", a, { stdio: ["pipe", "inherit", "inherit"] });
  for (const b of shots) if (!ff.stdin.write(b)) await new Promise((r) => ff.stdin.once("drain", r));
  ff.stdin.end(); await new Promise((r) => ff.on("close", r));
}

async function picture(browser, scene, output) {
  const page = await open(browser, scene);
  const out = await page.evaluate(() => window.show(window.scene, 0));
  await page.waitForFunction(() => [...document.images].every((i) => i.complete));
  await page.screenshot({ path: output, type: output.endsWith(".png") ? "png" : "jpeg", ...(output.endsWith(".png") ? {} : { quality: 90 }) });
  for (const p of out.problems) console.log(`${path.basename(output)}: ${p}`);
  if (scene.touch) for (const t of out.taps) if (Math.min(t.w, t.h) < 40) console.log(`${path.basename(output)}: small button ${t.name} ${Math.round(t.w)}x${Math.round(t.h)}`);
  await page.close();
}

module.exports = { open, chromium: pw.chromium };
if (require.main === module) (async () => {
  const jobs = [], args = process.argv.slice(2);
  for (let i = 0; i + 1 < args.length; i += 2) jobs.push([args[i], args[i + 1]]);
  const browser = await pw.chromium.launch({ args: ["--allow-file-access-from-files"] });
  try {
    for (const [input, output] of jobs) {
      const scene = JSON.parse(fs.readFileSync(input, "utf8"));
      if (/\.(mp4|gif)$/.test(output)) await film(scene, output); else await picture(browser, scene, output);
      console.log(output);
    }
  } finally { await browser.close(); }
})();
