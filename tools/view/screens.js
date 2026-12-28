// node tools/view/screens.js scene.json picture.jpg|film.mp4 out.jpg|out.mp4
// Lays the game's own screens over a finished picture or film. The screens are drawn by the screens' preview tool (tools/ui).
const path = require("path"), fs = require("fs"), { spawn } = require("child_process");
let pw;
for (const p of ["playwright", "/opt/node-tools/node_modules/playwright", "playwright-core", "/opt/node-tools/node_modules/playwright-core"]) { try { pw = require(p); break; } catch {} }
if (!pw) { console.error("Playwright was not found"); process.exit(1); }
(async () => {
  const [, , input, under, output] = process.argv;
  // input: the scene of tools/lune/fight.luau. The screens lie beside it, one line for each picture
  const scene = JSON.parse(fs.readFileSync(input, "utf8"));
  const lines = fs.readFileSync(input.replace(/\.json$/, ".screens"), "utf8").split("\n").filter(Boolean);
  const [W, H] = scene.size;
  const browser = await pw.chromium.launch({ args: ["--allow-file-access-from-files"] });
  try {
    const page = await browser.newPage({ viewport: { width: W, height: H } });
    page.on("pageerror", (e) => { console.error("page error:", e.message); process.exitCode = 1; });
    const ui = path.join(__dirname, "..", "ui");
    await page.goto("file://" + path.join(ui, "page.html"));
    await page.waitForFunction("window.ready");
    const dir = path.join(ui, "pictures"), pics = fs.existsSync(dir) ? fs.readdirSync(dir).filter((f) => /\.(png|jpg|svg)$/.test(f)) : [];
    await page.evaluate((list) => { document.documentElement.style.background = document.body.style.background = "transparent"; for (const f of list) window.pictures[f.replace(/\.\w+$/, "")] = "pictures/" + f; }, pics);
    const shot = async (line) => {
      await page.evaluate(([size, l]) => { window.show({ size, frames: [JSON.parse(l)] }, 0); return Promise.all([...document.images].map((im) => im.decode().catch(() => {}))); }, [scene.size, line]);
      return page.screenshot({ type: "png", omitBackground: true });
    };
    if (/\.mp4$/.test(output)) {
      const ff = spawn("ffmpeg", ["-y", "-loglevel", "error", "-i", under, "-f", "image2pipe", "-framerate", String(scene.fps), "-c:v", "png", "-i", "-", "-filter_complex", "[0][1]overlay=format=auto:shortest=1,format=yuv420p", "-c:v", "libx264", "-crf", "20", "-movflags", "+faststart", output], { stdio: ["pipe", "inherit", "inherit"] });
      ff.stdin.on("error", () => {});
      for (const l of lines) { const b = await shot(l); if (!ff.stdin.write(b)) await new Promise((r) => ff.stdin.once("drain", r)); }
      ff.stdin.end();
      await new Promise((r) => ff.on("close", r));
    } else { // the cells of a contact sheet
      const files = [];
      for (let i = 0; i < lines.length; i++) { files.push(`${output}.${i}.png`); fs.writeFileSync(files[i], await shot(lines[i])); }
      const args = ["-y", "-loglevel", "error", "-i", under];
      files.forEach((f) => args.push("-i", f));
      const wide = scene.columns || 2;
      const chain = files.map((_, i) => `[${i ? "v" + i : "0"}][${i + 1}]overlay=${(i % wide) * W}:${Math.floor(i / wide) * H}[v${i + 1}]`).join(";");
      args.push("-filter_complex", chain, "-map", `[v${files.length}]`, "-frames:v", "1", "-q:v", "3", output);
      await new Promise((r) => spawn("ffmpeg", args, { stdio: "inherit" }).on("close", r));
      files.forEach((f) => fs.unlinkSync(f));
    }
    console.log(output);
  } finally { await browser.close(); }
})();
