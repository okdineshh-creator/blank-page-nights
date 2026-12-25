// node forge.cjs scene.json out-folder "0,10,20" | from-to  : draws pictures of a forge film (the game's own film tool), skipping those that exist
const path = require("path"), fs = require("fs"), L = "/home/claude/bpn16/tools/library";
const pw = require("/opt/node-tools/node_modules/playwright");
(async () => {
  const [, , input, out, which] = process.argv; fs.mkdirSync(out, { recursive: true });
  let list = which.includes("-") ? (() => { const [a, b] = which.split("-").map(Number); return Array.from({ length: b - a }, (_, i) => a + i); })() : which.split(",").map(Number);
  const name = (n) => `${out}/${String(n).padStart(4, "0")}.jpg`; list = list.filter((n) => !fs.existsSync(name(n)));
  const text = fs.readFileSync(input, "utf8"), scene = JSON.parse(text);
  const browser = await pw.chromium.launch({ args: ["--use-angle=swiftshader", "--use-gl=angle", "--enable-unsafe-swiftshader", "--ignore-gpu-blocklist", "--allow-file-access-from-files"] });
  try {
    const page = await browser.newPage({ viewport: { width: scene.size[0], height: scene.size[1] } }); page.setDefaultTimeout(240000);
    page.on("pageerror", (e) => { console.error("page error:", e.message); process.exitCode = 1; });
    await page.goto("file://" + path.join(L, "page.html")); await page.waitForFunction("window.ready"); await page.evaluate((s) => window.load(JSON.parse(s)), text);
    for (const n of list) { const t = Date.now(); const url = await page.evaluate((n) => { window.draw(n); return window.shot(0.94); }, n); fs.writeFileSync(name(n), Buffer.from(url.split(",")[1], "base64")); if (n === list[0] || process.env.LOG) console.log(n, Date.now() - t, "ms"); }
  } finally { await browser.close(); }
})();
