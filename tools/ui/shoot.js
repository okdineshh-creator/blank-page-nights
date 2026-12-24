// node tools/ui/shoot.js scene.json out.jpg|png [scale]     one picture        node tools/ui/shoot.js scene.json out.mp4   a film
const path = require("path"), fs = require("fs"), { spawn } = require("child_process");
let pw;
for (const p of ["playwright", "/opt/node-tools/node_modules/playwright", "playwright-core", "/opt/node-tools/node_modules/playwright-core"]) { try { pw = require(p); break; } catch {} }
if (!pw) { console.error("Playwright was not found"); process.exit(1); }
(async () => {
  const jobs = []; const args = process.argv.slice(2);
  for (let i = 0; i + 1 < args.length; i += 2) jobs.push([args[i], args[i + 1]]);
  const browser = await pw.chromium.launch({ args: ["--allow-file-access-from-files"] });
  try {
    for (const [input, output] of jobs) {
      const scene = JSON.parse(fs.readFileSync(input, "utf8"));
      const page = await browser.newPage({ viewport: { width: scene.size[0], height: scene.size[1] }, deviceScaleFactor: scene.sharp || (scene.size[0] < 900 ? 2 : 1) });
      page.on("pageerror", (e) => { console.error("page error:", e.message); process.exitCode = 1; });
      page.on("console", (m) => { if (m.type() === "error" && !/ERR_FILE_NOT_FOUND/.test(m.text())) console.error("page:", m.text()); });
      await page.goto("file://" + path.join(__dirname, "page.html"));
      await page.waitForFunction("window.ready");
      const dir = path.join(__dirname, "pictures");
      const pics = fs.existsSync(dir) ? fs.readdirSync(dir).filter((f) => /\.(png|jpg|svg)$/.test(f)) : [];
      await page.evaluate((list) => { for (const f of list) window.pictures[f.replace(/\.\w+$/, "")] = "pictures/" + f; }, pics);
      await page.evaluate((s) => { window.scene = s; }, scene);
      if (/\.(mp4|gif)$/.test(output)) {
        const fps = scene.fps || 30;
        const a = ["-y", "-loglevel", "error", "-f", "image2pipe", "-framerate", String(fps), "-c:v", "mjpeg", "-i", "-"];
        if (output.endsWith(".gif")) a.push("-vf", "split[a][b];[a]palettegen=max_colors=128[p];[b][p]paletteuse=dither=bayer:bayer_scale=4", output); else a.push("-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "20", "-movflags", "+faststart", "-vf", "pad=ceil(iw/2)*2:ceil(ih/2)*2", output);
        const ff = spawn("ffmpeg", a, { stdio: ["pipe", "inherit", "inherit"] });
        for (let i = 0; i < scene.frames.length; i++) { await page.evaluate((n) => { window.show(window.scene, n); }, i); const b = await page.screenshot({ type: "jpeg", quality: 92 }); if (!ff.stdin.write(b)) await new Promise((r) => ff.stdin.once("drain", r)); }
        ff.stdin.end(); await new Promise((r) => ff.on("close", r));
      } else {
        const out = await page.evaluate(() => window.show(window.scene, 0));
        await page.waitForFunction(() => [...document.images].every((i) => i.complete));
        await page.screenshot({ path: output, type: output.endsWith(".png") ? "png" : "jpeg", ...(output.endsWith(".png") ? {} : { quality: 90 }) });
        for (const p of out.problems) console.log(`${path.basename(output)}: ${p}`);
        if (scene.touch) for (const t of out.taps) if (Math.min(t.w, t.h) < 40) console.log(`${path.basename(output)}: small button ${t.name} ${Math.round(t.w)}x${Math.round(t.h)}`);
      }
      console.log(output);
      await page.close();
    }
  } finally { await browser.close(); }
})();
