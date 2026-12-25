// node tools/view/shoot.js scene.json out.jpg          one contact sheet (scene.cells) or the first frame
// node tools/view/shoot.js scene.json out.mp4 | out.gif every frame as a film
const path = require("path"), fs = require("fs"), { spawn } = require("child_process");
let pw;
for (const p of ["playwright", "/opt/node-tools/node_modules/playwright", "playwright-core", "/opt/node-tools/node_modules/playwright-core"]) { try { pw = require(p); break; } catch {} }
if (!pw) { console.error("Playwright was not found"); process.exit(1); }
(async () => {
  const [, , input, output] = process.argv;
  const scene = JSON.parse(fs.readFileSync(input, "utf8"));
  // long films keep their frames in a file of their own, one line each, and hand them over one at a time
  let lines = null;
  if (typeof scene.frames === "string") {
    // a long film is more than one text can hold, so the lines stay as they lie in the file until they are drawn
    const all = fs.readFileSync(path.join(path.dirname(input), scene.frames));
    lines = [];
    for (let from = 0; from < all.length;) {
      let to = all.indexOf(10, from);
      if (to < 0) to = all.length;
      if (to > from) lines.push(all.subarray(from, to));
      from = to + 1;
    }
    scene.frames = lines;
  }
  // several browsers can share one film: each loads and draws only its own frames
  if (process.env.TO) scene.frames = scene.frames.slice(Number(process.env.FROM || 0), Number(process.env.TO));
  if (lines && scene.cells) { scene.frames = lines.map((l) => JSON.parse(l.toString())); lines = null; }
  else if (lines) { lines = scene.frames; scene.frames = lines.map(() => null); }
  const browser = await pw.chromium.launch({ args: ["--use-angle=swiftshader", "--use-gl=angle", "--enable-unsafe-swiftshader", "--ignore-gpu-blocklist", "--allow-file-access-from-files"] });
  try {
    const page = await browser.newPage({ viewport: { width: scene.size[0], height: scene.size[1] } });
    page.setDefaultTimeout(180000);
    page.on("pageerror", (e) => { console.error("page error:", e.message); process.exitCode = 1; });
    page.on("console", (m) => { if (m.type() === "error") console.error("page:", m.text()); });
    // a scene with a world in it goes to the film viewer
    if (scene.world && !Array.isArray(scene.world)) {
      await page.goto("file://" + path.join(__dirname, "stage.html"));
      await page.waitForFunction("window.ready");
      await page.evaluate((s) => { window.reel = s; return window.loadFilm(s); }, scene);
    } else {
      await page.goto("file://" + path.join(__dirname, "../view/page.html"));
      await page.waitForFunction("window.ready");
      await page.evaluate((s) => window.load(s), scene);
    }
    const save = (url, file) => fs.writeFileSync(file, Buffer.from(url.split(",")[1], "base64"));
    if (/\.(mp4|gif)$/.test(output)) {
      const fps = scene.fps || 20;
      const args = ["-y", "-loglevel", "error", "-f", "image2pipe", "-framerate", String(fps), "-c:v", "mjpeg", "-i", "-"];
      if (output.endsWith(".gif")) args.push("-vf", "split[a][b];[a]palettegen=max_colors=160[p];[b][p]paletteuse=dither=bayer:bayer_scale=4", output);
      else args.push("-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "20", "-movflags", "+faststart", "-vf", "pad=ceil(iw/2)*2:ceil(ih/2)*2", output);
      const ff = spawn("ffmpeg", args, { stdio: ["pipe", "inherit", "inherit"] });
      for (let i = 0; i < scene.frames.length; i++) {
        const url = await page.evaluate(([n, line]) => {
          if (line) window.reel.frames[n] = JSON.parse(line);
          window.draw(n);
          const url = window.shot("image/jpeg", 0.93);
          if (line) window.reel.frames[n] = null;
          return url;
        }, [i, lines && lines[i].toString()]);
        if (!ff.stdin.write(Buffer.from(url.split(",")[1], "base64"))) await new Promise((r) => ff.stdin.once("drain", r));
      }
      ff.stdin.end();
      await new Promise((r) => ff.on("close", r));
    } else {
      const cells = scene.cells || [{ frame: 0 }];
      save(await page.evaluate(([c, n]) => window.sheet(c, n), [cells, scene.columns || Math.min(cells.length, 4)]), output);
    }
    console.log(output);
  } finally { await browser.close(); }
})();
