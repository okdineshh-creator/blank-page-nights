// node tools/world/shoot.js scene.json out-folder [camera names...]     one picture for each camera in the scene
const path = require("path"), fs = require("fs");
let pw;
for (const p of ["playwright", "/opt/node-tools/node_modules/playwright", "playwright-core", "/opt/node-tools/node_modules/playwright-core"]) { try { pw = require(p); break; } catch {} }
if (!pw) { console.error("Playwright was not found"); process.exit(1); }
(async () => {
  const [, , input, out, ...only] = process.argv;
  const scene = JSON.parse(fs.readFileSync(input, "utf8"));
  fs.mkdirSync(out, { recursive: true });
  const browser = await pw.chromium.launch({ args: ["--use-angle=swiftshader", "--use-gl=angle", "--enable-unsafe-swiftshader", "--ignore-gpu-blocklist", "--allow-file-access-from-files"] });
  try {
    const page = await browser.newPage({ viewport: { width: scene.size[0], height: scene.size[1] } });
    page.setDefaultTimeout(240000);
    page.on("pageerror", (e) => { console.error("page error:", e.message); process.exitCode = 1; });
    page.on("console", (m) => { if (m.type() === "error") console.error("page:", m.text()); });
    await page.goto("file://" + path.join(__dirname, "view.html"));
    await page.waitForFunction("window.ready");
    await page.evaluate((s) => window.load(s), scene);
    for (const cam of scene.cams) {
      if (only.length && !only.includes(cam.name)) continue;
      const t = Date.now();
      const url = await page.evaluate((c) => window.shoot(c), cam);
      const file = path.join(out, `${scene.name}-${cam.name}.jpg`);
      fs.writeFileSync(file, Buffer.from(url.split(",")[1], "base64"));
      console.log(file, `${((Date.now() - t) / 1000).toFixed(1)}s`);
    }
  } finally { await browser.close(); }
})();
