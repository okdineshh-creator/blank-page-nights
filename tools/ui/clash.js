// node tools/ui/clash.js scene.json scene.json ...     looks at drawn screens for words that lie over other words, under something,
// outside the screen or under Roblox's own buttons, and for words that are too small on a phone. Prints one line for each.
const fs = require("fs"), path = require("path");
const { open, chromium } = require("./shoot.js");

function look(small) {
  const [W, H] = window.scene.size, out = [], seen = [];
  document.querySelectorAll(".screen *").forEach((e) => { e.style.pointerEvents = e.className === "words" || e.className === "paint" ? "auto" : "none"; });
  const see = (e) => { let a = 1; for (let x = e; x && x.style; x = x.parentElement) a *= x.style.opacity === "" ? 1 : +x.style.opacity; return a; };
  const alpha = (c) => { const m = /rgba\(([^)]+)\)/.exec(c); return m ? +m[1].split(",")[3] : 1; };
  const turned = (e) => { for (let x = e; x && x.style; x = x.parentElement) if (x.style.transform) return true; return false; };
  for (const e of document.querySelectorAll(".words")) {
    const text = e.textContent.trim(), light = see(e) * (e.style.webkitBackgroundClip === "text" ? 1 : alpha(getComputedStyle(e).color));
    if (!text || light < 0.35 || turned(e)) continue;
    const range = document.createRange(); range.selectNodeContents(e);
    const em = parseFloat(e.style.fontSize), rows = [...range.getClientRects()].filter((r) => r.width > 1);
    let hidden = 0, points = 0, by = "";
    const lines = rows.map((r) => ({ l: r.left, r: r.right, t: (r.top + r.bottom) / 2 - em * 0.36, b: (r.top + r.bottom) / 2 + em * 0.36 }));
    for (const r of lines) for (const k of [0.04, 0.27, 0.5, 0.73, 0.96]) {
      const x = r.l + (r.r - r.l) * k, y = (r.t + r.b) / 2;
      if (x < 0 || y < 0 || x > W || y > H) continue;
      const stack = document.elementsFromPoint(x, y);
      if (!stack.some((o) => o === e || e.contains(o))) continue;
      points++;
      for (const o of stack) {
        if (o === e || e.contains(o)) break;
        if (o.className === "paint" && see(o) > 0.5 && !/rgba\([^)]*, ?0?\.[0-5]\d*\)/.test(o.style.background)) { hidden++; by = o.title; break; }
      }
    }
    if (hidden === points) continue; // a page lies over it, or all of it waits outside the screen
    const short = `"${text.slice(0, 36)}"`;
    if (hidden) out.push(`${short} is partly under ${by}`);
    if (points && lines.some((r) => r.l < -1 || r.r > W + 1 || r.t < -1 || r.b > H + 1)) out.push(`${short} leaves the screen`);
    if (small && +e.lang < 13) out.push(`${short} is small, ${(+e.lang).toFixed(1)}`);
    const d = window.scene.device;
    if (d) for (const i of [0, 1]) { const x = (d.left || 0) + 16 + i * 52; if (lines.some((r) => r.l < x + 42 && r.r > x + 2 && r.t < 49 && r.b > 9)) { out.push(`${short} lies under Roblox's buttons`); break; } }
    for (const o of seen) for (const a of o.lines) for (const b of lines) {
      if (Math.min(a.r, b.r) - Math.max(a.l, b.l) > 2 && Math.min(a.b, b.b) - Math.max(a.t, b.t) > 2 && o.text !== text) out.push(`${short} lies over "${o.text.slice(0, 36)}"`);
    }
    seen.push({ text, lines });
  }
  return [...new Set(out)];
}

(async () => {
  const list = process.argv.slice(2), browser = await chromium.launch({ args: ["--allow-file-access-from-files"] });
  let next = 0, bad = 0;
  await Promise.all([...Array(4)].map(async () => {
    while (next < list.length) {
      const file = list[next++], scene = JSON.parse(fs.readFileSync(file, "utf8")), page = await open(browser, { ...scene, sharp: 1 });
      const drawn = await page.evaluate(() => window.show(window.scene, 0).problems), found = [...drawn, ...(await page.evaluate(look, scene.touch))];
      if (found.length) { bad++; console.log(`${path.basename(file, ".json")}\n   ${found.join("\n   ")}`); }
      await page.close();
    }
  }));
  console.log(`${list.length} screens, ${bad} with something to look at`);
  await browser.close();
})();
