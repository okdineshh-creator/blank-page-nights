// node words.cjs list.json : every entry {id, html, css, w, h, frames, mode} becomes words/id/0000.png ... (transparent, letters come one after another)
const fs = require("fs"), T = "/home/claude/trailer"; const pw = require("/opt/node-tools/node_modules/playwright");
(async () => {
  const list = JSON.parse(fs.readFileSync(process.argv[2])); const b = await pw.chromium.launch(); const page = await b.newPage({ viewport: { width: 1920, height: 1080 } });
  await page.goto("file://" + T + "/tools/words.html"); await page.evaluate(() => document.fonts.ready);
  await page.evaluate(async () => { await Promise.all([document.fonts.load("80px Grenze"), document.fonts.load("600 80px Oswald")]); });
  for (const w of list) {
    const dir = `${T}/words/${w.id}`; fs.rmSync(dir, { recursive: true, force: true }); fs.mkdirSync(dir, { recursive: true }); await page.evaluate((w) => window.setup(w), w);
    for (let n = 0; n < w.frames; n++) { await page.evaluate((n) => window.at(n), n); await page.screenshot({ path: `${dir}/${String(n).padStart(4, "0")}.png`, omitBackground: true, clip: { x: 0, y: w.y || 0, width: 1920, height: w.h || 1080 } }); }
    fs.writeFileSync(`${dir}/meta.json`, JSON.stringify({ y: w.y || 0, h: w.h || 1080, frames: w.frames }));
  }
  await b.close();
})();
