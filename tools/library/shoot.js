// node tools/library/shoot.js scene.json out.jpg            a sheet of stills (scene.cells)
// node tools/library/shoot.js scene.json out.mp4 [jobs]     every frame as a film
const path = require("path"), fs = require("fs"), { spawn } = require("child_process");
const pw = require("/opt/node-tools/node_modules/playwright");
(async () => {
  const [, , input, output, jobs = "3"] = process.argv;
  const text = fs.readFileSync(input, "utf8"), scene = JSON.parse(text);
  const browser = await pw.chromium.launch({ args: ["--use-angle=swiftshader", "--use-gl=angle", "--enable-unsafe-swiftshader", "--ignore-gpu-blocklist", "--allow-file-access-from-files"] });
  const open = async () => {
    const page = await browser.newPage({ viewport: { width: scene.size[0], height: scene.size[1] } });
    page.setDefaultTimeout(240000); // a long film is a big file, and the machine may be busy
    page.on("pageerror", (e) => { console.error("page error:", e.message); process.exitCode = 1; });
    page.on("console", (m) => { if (m.type() === "error") console.error("page:", m.text()); });
    await page.goto("file://" + path.join(__dirname, "page.html") + (process.env.LAMP ? "?lamp=" + process.env.LAMP : ""));
    await page.waitForFunction("window.ready");
    await page.evaluate((s) => window.load(JSON.parse(s)), text); // waits for the fonts. As one piece of text: handing over a long film as an object takes minutes
    return page;
  };
  const bytes = (url) => Buffer.from(url.split(",")[1], "base64");
  try {
    if (output.endsWith(".mp4")) {
      const ff = spawn("ffmpeg", ["-y", "-loglevel", "error", "-f", "image2pipe", "-framerate", String(scene.fps), "-c:v", "mjpeg", "-i", "-", "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "21", "-movflags", "+faststart", "-vf", "pad=ceil(iw/2)*2:ceil(ih/2)*2", output], { stdio: ["pipe", "inherit", "inherit"] });
      const pages = await Promise.all(Array.from({ length: +jobs }, open));
      for (let i = 0; i < scene.frames.length; i += pages.length) {
        const urls = await Promise.all(pages.map((p, k) => (i + k < scene.frames.length ? p.evaluate((n) => { window.draw(n); return window.shot(0.93); }, i + k) : null)));
        for (const url of urls) if (url && !ff.stdin.write(bytes(url))) await new Promise((r) => ff.stdin.once("drain", r));
      }
      ff.stdin.end();
      await new Promise((r) => ff.on("close", r));
    } else {
      const page = await open();
      fs.writeFileSync(output, bytes(await page.evaluate(([c, n]) => window.sheet(c, n), [scene.cells, scene.columns])));
    }
    console.log(output);
  } finally { await browser.close(); }
})();
