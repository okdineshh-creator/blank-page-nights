// Like shoot.js, but a frame may carry dim (0 to 1): the world's lights go down while glowing things stay bright.
// node tools/view/shootdim.js scene.json out.jpg | out.mp4 | out.gif
const path = require("path"), fs = require("fs"), { spawn } = require("child_process");
let pw;
for (const p of ["playwright", "/opt/node-tools/node_modules/playwright", "playwright-core", "/opt/node-tools/node_modules/playwright-core"]) { try { pw = require(p); break; } catch {} }
const mix = (hex, k) => "#" + [1, 3, 5].map((i) => Math.round(parseInt(hex.slice(i, i + 2), 16) * k).toString(16).padStart(2, "0")).join("");
(async () => {
  const [, , input, output] = process.argv;
  const scene = JSON.parse(fs.readFileSync(input, "utf8"));
  const browser = await pw.chromium.launch({ args: ["--use-angle=swiftshader", "--use-gl=angle", "--enable-unsafe-swiftshader", "--ignore-gpu-blocklist", "--allow-file-access-from-files"] });
  try {
    const page = await browser.newPage({ viewport: { width: scene.size[0], height: scene.size[1] } });
    page.on("pageerror", (e) => { console.error("page error:", e.message); process.exitCode = 1; });
    await page.goto("file://" + path.join(__dirname, "page.html"));
    await page.waitForFunction("window.ready");
    const { frames, cells, ...rest } = scene;
    const envOf = (dim) => {
      const e = JSON.parse(JSON.stringify(scene.env)), k = 1 - 0.86 * dim;
      e.sky = e.sky.map((c) => mix(c, k)); e.ambientPower *= k; e.sunPower *= k * k;
      if (e.floor) e.floor.color = mix(e.floor.color, 0.35 + 0.65 * k);
      return e;
    };
    let last = -1;
    const show = async (i, cam) => {
      const dim = frames[i].dim || 0;
      if (dim !== last) { await page.evaluate((s) => window.load(s), { ...rest, frames: [], env: envOf(dim) }); last = dim; }
      return page.evaluate(([f, c]) => { window.data1 = f; return 1; }, [frames[i], cam]).then(() => page.evaluate(([f, c, s]) => { window.push(f, c); return window.shot("image/jpeg", 0.92); }, [frames[i], cam || frames[i].cam, 0]));
    };
    // the viewer keeps its frames to itself, so hand it one frame at a time
    await page.evaluate(() => { window.push = (f, c) => { window.frameBox.length = 0; window.frameBox.push(f); window.draw(0, c); }; });
    const load0 = async (dim) => page.evaluate((s) => { window.frameBox = s.frames; window.load(s); }, { ...rest, frames: [], env: envOf(dim) });
    const draw = async (i, cam) => {
      const dim = frames[i].dim || 0;
      if (dim !== last) { await load0(dim); last = dim; }
      return page.evaluate(([f, c]) => {
        window.push(f, c);
        if (!f.ink) return window.shot("image/jpeg", 0.92);
        // one frame of ink on paper
        const from = document.querySelector("canvas"), o = document.createElement("canvas"); o.width = from.width; o.height = from.height;
        const g = o.getContext("2d"); g.filter = "grayscale(1) contrast(6) brightness(1.15)"; g.drawImage(from, 0, 0);
        return o.toDataURL("image/jpeg", 0.92);
      }, [frames[i], cam || frames[i].cam]);
    };
    const bytes = (url) => Buffer.from(url.split(",")[1], "base64");
    if (/\.(mp4|gif)$/.test(output)) {
      const args = ["-y", "-loglevel", "error", "-f", "image2pipe", "-framerate", String(scene.fps || 24), "-c:v", "mjpeg", "-i", "-", "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "20", "-movflags", "+faststart", "-vf", "pad=ceil(iw/2)*2:ceil(ih/2)*2", output];
      const ff = spawn("ffmpeg", args, { stdio: ["pipe", "inherit", "inherit"] });
      for (let i = 0; i < frames.length; i++) if (!ff.stdin.write(bytes(await draw(i)))) await new Promise((r) => ff.stdin.once("drain", r));
      ff.stdin.end();
      await new Promise((r) => ff.on("close", r));
    } else {
      const [w, h] = scene.size, columns = Math.min(cells.length, scene.columns || 4), rows = Math.ceil(cells.length / columns);
      await page.evaluate(([W, H]) => { const o = document.createElement("canvas"); o.width = W; o.height = H; window.out = o; }, [w * columns, h * rows]);
      for (let i = 0; i < cells.length; i++) {
        const url = await draw(cells[i].frame, cells[i].cam);
        await page.evaluate(async ([u, x, y, label]) => {
          const img = new Image(); img.src = u; await img.decode();
          const g = window.out.getContext("2d"); g.drawImage(img, x, y);
          if (label) { g.font = "600 17px sans-serif"; g.fillStyle = "rgba(20,18,26,.72)"; g.fillRect(x + 8, y + 8, g.measureText(label).width + 16, 26); g.fillStyle = "#F6EEDC"; g.fillText(label, x + 16, y + 27); }
        }, [url, (i % columns) * w, Math.floor(i / columns) * h, cells[i].label]);
      }
      fs.writeFileSync(output, bytes(await page.evaluate(() => window.out.toDataURL("image/jpeg", 0.92))));
    }
    console.log(output);
  } finally { await browser.close(); }
})();
