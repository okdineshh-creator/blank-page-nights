// Draws a dump of Roblox screens (made by stage.luau) with the browser's own text and shapes.
// The layout rules here copy Roblox: scale + offset, anchor points, lists, grids, padding, limits, automatic size.
// It is a close stand-in, not Roblox itself.

const RATIO = { Oswald: 1.482, GrenzeGotisch: 1.48, BuilderSans: 1.2 };
const CSS = { Oswald: "Oswald", GrenzeGotisch: "Grenze", BuilderSans: "Figtree" };
const WEIGHT = { Thin: 100, ExtraLight: 200, Light: 300, Regular: 400, Medium: 500, SemiBold: 600, Bold: 700, ExtraBold: 800, Heavy: 900 };

const el = (tag, style, parent) => { const e = document.createElement(tag); Object.assign(e.style, style || {}); if (parent) parent.appendChild(e); return e; };
const rgba = (c, a) => `rgba(${c.map((v) => Math.round(v * 255)).join(",")},${Math.max(0, Math.min(1, a))})`;
const get = (n, k, d) => (n.p[k] === undefined ? d : n.p[k]);
const kid = (n, c) => (n.k || []).find((x) => x.c === c);
const isGui = (n) => GUI.has(n.c);
const GUI = new Set(["Frame", "TextLabel", "TextButton", "TextBox", "ImageLabel", "ImageButton", "ScrollingFrame", "CanvasGroup", "ViewportFrame"]);
const isText = (n) => n.c === "TextLabel" || n.c === "TextButton" || n.c === "TextBox";

// ───── text ─────
const ruler = el("div", { position: "absolute", visibility: "hidden", left: "-9999px", top: "0" }, document.body);
function fontOf(n) {
  const f = get(n, "FontFace", ["BuilderSans", "Medium"]);
  const size = get(n, "TextSize", 14) * n.s;
  return { family: CSS[f[0]] || "Figtree", weight: WEIGHT[f[1]] || 400, em: size / (RATIO[f[0]] || 1.2), line: size * get(n, "LineHeight", 1), raw: f[0] };
}
function richHtml(t, n) {
  return t
    .replace(/<font([^>]*)>/g, (_, a) => {
      const s = [];
      const c = /color="([^"]+)"/.exec(a), z = /size="([^"]+)"/.exec(a), w = /weight="([^"]+)"/.exec(a), tr = /transparency="([^"]+)"/.exec(a);
      if (c) s.push("color:" + c[1]);
      if (z) s.push("font-size:" + (z[1] * n.s) / (RATIO[fontOf(n).raw] || 1.2) + "px");
      if (w) s.push("font-weight:" + (isNaN(w[1]) ? { bold: 700, semibold: 600, medium: 500 }[w[1].toLowerCase()] || 400 : w[1]));
      if (tr) s.push("opacity:" + (1 - tr[1]));
      return `<span style="${s.join(";")}">`;
    })
    .replace(/<\/font>/g, "</span>");
}
function styleText(e, n) {
  const f = fontOf(n);
  Object.assign(e.style, { fontFamily: f.family, fontWeight: f.weight, fontSize: f.em + "px", lineHeight: f.line + "px", whiteSpace: get(n, "TextWrapped", false) ? "pre-wrap" : "pre", overflowWrap: "break-word" });
}
function textOf(n) {
  let t = String(get(n, "Text", ""));
  if (n.c === "TextBox" && t === "") t = String(get(n, "PlaceholderText", ""));
  const m = get(n, "MaxVisibleGraphemes", -1);
  if (m >= 0) t = [...t].slice(0, m).join("");
  return t.replace(/\uE002/g, "\u2B22"); // Roblox's own Robux sign, shown here as a hexagon
}
const measured = new Map();
function measure(n, width) {
  const f = fontOf(n), t = textOf(n), wrap = get(n, "TextWrapped", false);
  const key = [f.family, f.weight, f.em.toFixed(2), f.line.toFixed(2), wrap ? Math.round(width) : "-", get(n, "RichText", false), t].join("|");
  if (measured.has(key)) return measured.get(key);
  styleText(ruler, n);
  ruler.style.width = wrap ? Math.max(1, width) + "px" : "auto";
  ruler.style.display = "inline-block";
  if (get(n, "RichText", false)) ruler.innerHTML = richHtml(t, n); else ruler.textContent = t;
  let w = ruler.getBoundingClientRect().width;
  if (wrap) { const r = document.createRange(); r.selectNodeContents(ruler); w = r.getBoundingClientRect().width; }
  const out = [Math.ceil(w), Math.round(ruler.getBoundingClientRect().height)];
  measured.set(key, out);
  return out;
}

// ───── layout ─────
// every node gets: x y w h (screen pixels, before rotation), s (scale for its children's offsets)
function padding(n) {
  const p = kid(n, "UIPadding");
  if (!p) return [0, 0, 0, 0];
  const u = (k, side) => { const v = get(p, k, [0, 0]); return v[0] * side + v[1] * n.s; };
  return [u("PaddingLeft", n.w), u("PaddingTop", n.h), u("PaddingRight", n.w), u("PaddingBottom", n.h)];
}
function sizeOf(n, pw, ph, ps) {
  const sc = kid(n, "UIScale");
  const k = sc ? get(sc, "Scale", 1) : 1;
  n.s = ps * k;
  const v = get(n, "Size", [0, 0, 0, 0]);
  const con = get(n, "SizeConstraint", "RelativeXY");
  const bw = con === "RelativeYY" ? ph : pw, bh = con === "RelativeXX" ? pw : ph;
  let w = (v[0] * bw + v[1] * ps) * k, h = (v[2] * bh + v[3] * ps) * k;
  const lim = kid(n, "UISizeConstraint");
  if (lim) {
    const a = get(lim, "MinSize", [0, 0]), b = get(lim, "MaxSize", [1e9, 1e9]);
    w = Math.min(Math.max(w, a[0] * n.s), b[0] * n.s); h = Math.min(Math.max(h, a[1] * n.s), b[1] * n.s);
  }
  const asp = kid(n, "UIAspectRatioConstraint");
  if (asp) { const r = get(asp, "AspectRatio", 1); if (w / h > r) w = h * r; else h = w / r; }
  n.w = w; n.h = h;
  const auto = get(n, "AutomaticSize", "None");
  if (auto !== "None") {
    let cw = 0, ch = 0;
    const pad = padding(n);
    if (isText(n)) { const m = measure(n, auto === "Y" ? w - pad[0] - pad[2] : 1e5); cw = m[0] + 1; ch = m[1]; }
    const c = content(n, auto);
    cw = Math.max(cw, c[0]); ch = Math.max(ch, c[1]);
    if (auto !== "Y") n.w = Math.max(w, cw + pad[0] + pad[2]);
    if (auto !== "X") n.h = Math.max(h, ch + pad[1] + pad[3]);
    if (lim) { const b = get(lim, "MaxSize", [1e9, 1e9]); n.w = Math.min(n.w, b[0] * n.s); n.h = Math.min(n.h, b[1] * n.s); }
  }
}
const guiKids = (n) => (n.k || []).filter((c) => isGui(c) && get(c, "Visible", true));
const inOrder = (list) => list.map((c, i) => [c, i]).sort((a, b) => get(a[0], "LayoutOrder", 0) - get(b[0], "LayoutOrder", 0) || a[1] - b[1]).map((x) => x[0]);
// size of what is inside, for AutomaticSize
function content(n) {
  const pad = padding(n), iw = n.w - pad[0] - pad[2], ih = n.h - pad[1] - pad[3];
  const kids = guiKids(n);
  if (!kids.length) return [0, 0];
  const list = kid(n, "UIListLayout"), grid = kid(n, "UIGridLayout");
  if (list || grid) { const r = arrange(n, 0, 0, iw, ih); return [r[0], r[1]]; }
  let w = 0, h = 0;
  for (const c of kids) {
    sizeOf(c, iw, ih, n.s);
    const p = get(c, "Position", [0, 0, 0, 0]);
    w = Math.max(w, p[1] * n.s + c.w); h = Math.max(h, p[3] * n.s + c.h);
  }
  return [w, h];
}
function arrange(n, ox, oy, iw, ih) {
  const kids = inOrder(guiKids(n));
  const list = kid(n, "UIListLayout"), grid = kid(n, "UIGridLayout");
  if (list) {
    const across = get(list, "FillDirection", "Vertical") === "Horizontal";
    const pd = get(list, "Padding", [0, 0]);
    let gap = pd[0] * (across ? iw : ih) + pd[1] * n.s;
    for (const c of kids) sizeOf(c, iw, ih, n.s);
    const main = across ? "w" : "h", cross = across ? "h" : "w";
    const mainRoom = across ? iw : ih, crossRoom = across ? ih : iw;
    const lines = [[]];
    if (get(list, "Wraps", false)) {
      let run = 0;
      for (const c of kids) { if (lines.at(-1).length && run + c[main] > mainRoom + 0.5) { lines.push([]); run = 0; } lines.at(-1).push(c); run += c[main] + gap; }
    } else lines[0] = kids;
    const flex = get(list, across ? "HorizontalFlex" : "VerticalFlex", "None");
    const crossFlex = get(list, across ? "VerticalFlex" : "HorizontalFlex", "None");
    let total = 0, most = 0; const sizes = [];
    for (const line of lines) {
      let sum = line.reduce((a, c) => a + c[main], 0) + gap * Math.max(0, line.length - 1);
      const growers = line.map((c) => { const f = kid(c, "UIFlexItem"); const m = f && get(f, "FlexMode", "None"); return m === "Fill" || m === "Grow" ? 1 : m === "Custom" ? get(f, "GrowRatio", 0) : flex === "Fill" ? 1 : 0; });
      const all = growers.reduce((a, b) => a + b, 0), room = mainRoom - sum;
      if (all > 0 && room > 0) { line.forEach((c, i) => { c[main] += (room * growers[i]) / all; }); sum = mainRoom; }
      else if (all > 0 && room < 0) { const shr = line.map((c) => { const f = kid(c, "UIFlexItem"); return f && get(f, "FlexMode", "None") === "Fill" ? 1 : 0; }); const t = shr.reduce((a, b) => a + b, 0); if (t) { line.forEach((c, i) => { c[main] += (room * shr[i]) / t; }); sum = mainRoom; } }
      const tall = line.reduce((a, c) => Math.max(a, c[cross]), 0);
      sizes.push([sum, tall]); total += tall; most = Math.max(most, sum);
    }
    total += gap * (lines.length - 1);
    const ha = get(list, "HorizontalAlignment", "Left"), va = get(list, "VerticalAlignment", "Top");
    const mainAl = across ? ha : va, crossAl = across ? va : ha;
    const at = (al, room, size) => (al === "Center" ? (room - size) / 2 : al === "Right" || al === "Bottom" ? room - size : 0);
    let cy = at(crossAl, crossRoom, total);
    lines.forEach((line, li) => {
      let g = gap, start = at(mainAl, mainRoom, sizes[li][0]);
      const free = mainRoom - sizes[li][0];
      if (flex === "SpaceBetween" && line.length > 1 && free > 0) { g += free / (line.length - 1); start = 0; }
      if ((flex === "SpaceAround" || flex === "SpaceEvenly") && free > 0) { const d = flex === "SpaceAround" ? free / line.length : free / (line.length + 1); start = flex === "SpaceAround" ? d / 2 : d; g += d; }
      for (const c of line) {
        const f = kid(c, "UIFlexItem");
        let ca = f ? get(f, "ItemLineAlignment", "Automatic") : "Automatic";
        if (ca === "Automatic") ca = get(list, "ItemLineAlignment", "Automatic");
        if (ca === "Stretch" || crossFlex === "Fill") c[cross] = lines.length > 1 ? sizes[li][1] : crossRoom;
        const lineRoom = lines.length > 1 ? sizes[li][1] : crossRoom, base = lines.length > 1 ? cy : 0;
        const o = base + (ca === "Automatic" || ca === "Stretch" ? at(crossAl, lineRoom, c[cross]) : at({ Start: "Left", Center: "Center", End: "Right" }[ca], lineRoom, c[cross]));
        c.x = ox + (across ? start : o); c.y = oy + (across ? o : start);
        start += c[main] + g;
      }
      cy += sizes[li][1] + gap;
    });
    return across ? [most, total] : [total, most];
  }
  if (grid) {
    const cs = get(grid, "CellSize", [0, 100, 0, 100]), cp = get(grid, "CellPadding", [0, 5, 0, 5]);
    const cw = cs[0] * iw + cs[1] * n.s, ch = cs[2] * ih + cs[3] * n.s, px = cp[0] * iw + cp[1] * n.s, py = cp[2] * ih + cp[3] * n.s;
    const max = get(grid, "FillDirectionMaxCells", 0);
    let cols = Math.max(1, Math.floor((iw + px + 0.5) / (cw + px)));
    if (max > 0) cols = Math.min(cols, max);
    const rows = Math.ceil(kids.length / cols);
    const tw = Math.min(kids.length, cols) * (cw + px) - px, th = rows * (ch + py) - py;
    const ha = get(grid, "HorizontalAlignment", "Left"), va = get(grid, "VerticalAlignment", "Top");
    const sx = ha === "Center" ? (iw - tw) / 2 : ha === "Right" ? iw - tw : 0, sy = va === "Center" ? (ih - th) / 2 : va === "Bottom" ? ih - th : 0;
    kids.forEach((c, i) => {
      sizeOf(c, iw, ih, n.s); c.w = cw; c.h = ch;
      c.x = ox + sx + (i % cols) * (cw + px); c.y = oy + sy + Math.floor(i / cols) * (ch + py);
    });
    return [tw, th];
  }
  return [0, 0];
}
function layout(n) {
  const pad = padding(n);
  let ox = n.x + pad[0], oy = n.y + pad[1], iw = n.w - pad[0] - pad[2], ih = n.h - pad[1] - pad[3];
  if (n.c === "ScrollingFrame") {
    const cs = get(n, "CanvasSize", [0, 0, 0, 0]), auto = get(n, "AutomaticCanvasSize", "None"), cp = get(n, "CanvasPosition", [0, 0]);
    let cw = cs[0] * n.w + cs[1] * n.s, ch = cs[2] * n.h + cs[3] * n.s;
    const inner = [Math.max(cw - pad[0] - pad[2], iw), Math.max(ch - pad[1] - pad[3], ih)];
    if (auto !== "None") { const c = content(n); if (auto !== "Y") cw = Math.max(cw, c[0] + pad[0] + pad[2]); if (auto !== "X") ch = Math.max(ch, c[1] + pad[1] + pad[3]); }
    n.canvas = [Math.max(cw, n.w), Math.max(ch, n.h)];
    ox -= Math.min(cp[0], Math.max(0, n.canvas[0] - n.w)); oy -= Math.min(cp[1], Math.max(0, n.canvas[1] - n.h));
    iw = inner[0]; ih = inner[1];
  }
  const kids = guiKids(n);
  if (kid(n, "UIListLayout") || kid(n, "UIGridLayout")) arrange(n, ox, oy, iw, ih);
  else
    for (const c of kids) {
      sizeOf(c, iw, ih, n.s);
      const p = get(c, "Position", [0, 0, 0, 0]), a = get(c, "AnchorPoint", [0, 0]);
      c.x = ox + p[0] * iw + p[1] * n.s - a[0] * c.w; c.y = oy + p[2] * ih + p[3] * n.s - a[1] * c.h;
    }
  for (const c of kids) layout(c);
}

// ───── gradients ─────
function lerpSeq(seq, t) {
  if (t <= seq[0][0]) return seq[0][1];
  for (let i = 1; i < seq.length; i++) if (t <= seq[i][0]) { const a = seq[i - 1], b = seq[i], k = (t - a[0]) / Math.max(1e-9, b[0] - a[0]); return Array.isArray(a[1]) ? a[1].map((v, j) => v + (b[1][j] - v) * k) : a[1] + (b[1] - a[1]) * k; }
  return seq.at(-1)[1];
}
function stops(g, base, alpha) {
  const cs = get(g, "Color", [[0, [1, 1, 1]], [1, [1, 1, 1]]]), ts = get(g, "Transparency", [[0, 0], [1, 0]]);
  const at = [...new Set([...cs.map((k) => k[0]), ...ts.map((k) => k[0])])].sort((a, b) => a - b);
  return at.map((t) => { const c = lerpSeq(cs, t); return [t, rgba(base.map((v, i) => v * c[i]), alpha * (1 - lerpSeq(ts, t)))]; });
}
function cssGradient(g, base, alpha, w, h) {
  const st = stops(g, base, alpha), rot = get(g, "Rotation", 0), off = get(g, "Offset", [0, 0]), type = get(g, "Type", "Linear"), k = get(g, "Scale", 1);
  const rep = get(g, "TileMode", "Clamp") !== "Clamp" ? "repeating-" : "";
  if (type === "Conical") return `${rep}conic-gradient(from ${rot + 90}deg at ${(0.5 + off[0]) * 100}% ${(0.5 + off[1]) * 100}%, ${st.map((s) => `${s[1]} ${s[0] * 360 * k}deg`).join(",")})`;
  if (type === "Radial" || type === "Elliptical") {
    const rx = type === "Radial" ? ((w + h) / 4) * k : (w / 2) * k, ry = type === "Radial" ? rx : (h / 2) * k;
    return `${rep}radial-gradient(${rx}px ${ry}px at ${(0.5 + off[0]) * 100}% ${(0.5 + off[1]) * 100}%, ${st.map((s) => `${s[1]} ${s[0] * 100}%`).join(",")})`;
  }
  const a = (rot * Math.PI) / 180, L = Math.abs(w * Math.cos(a)) + Math.abs(h * Math.sin(a)) || 1;
  const shift = (off[0] * w * Math.cos(a) + off[1] * h * Math.sin(a)) / L;
  return `${rep}linear-gradient(${rot + 90}deg, ${st.map((s) => `${s[1]} ${((s[0] - 0.5) * k + 0.5 + shift) * 100}%`).join(",")})`;
}
const gradientOf = (n) => { const g = kid(n, "UIGradient"); return g && get(g, "Enabled", true) ? g : null; };

// ───── drawing ─────
const pictures = {}; // name -> url, for ViewportFrames and pictures
window.pictures = pictures;
function radiusOf(n) {
  const c = kid(n, "UICorner");
  if (!c) return 0;
  const r = get(c, "CornerRadius", [0, 8]), m = Math.min(n.w, n.h);
  return Math.min(r[0] * m + r[1] * n.s, m / 2);
}
function strokeBox(e, n, s, r) {
  const T = get(s, "Thickness", 1), a = 1 - get(s, "Transparency", 0), col = get(s, "Color", [0, 0, 0]);
  if (a <= 0.003 || T <= 0) return;
  const g = gradientOf(s);
  const miter = get(s, "LineJoinMode", "Round") === "Miter";
  const R = miter ? 0 : r + T; // sharp joints are square outside in Roblox, also around a circle
  if (miter && r > 1.5) problems.push(`a line with sharp joints around the round "${n.n}"`);
  if (!g) { el("div", { position: "absolute", left: -T + "px", top: -T + "px", width: n.w + 2 * T + "px", height: n.h + 2 * T + "px", boxSizing: "border-box", border: `${T}px solid ${rgba(col, a)}`, borderRadius: R + "px", pointerEvents: "none" }, e); return; }
  // gradient stroke: paint the ring on a canvas mask
  const W = n.w + 2 * T, H = n.h + 2 * T, q = window.devicePixelRatio || 1;
  const c = el("canvas", {}); c.width = Math.ceil(W * q); c.height = Math.ceil(H * q);
  const x = c.getContext("2d"); x.scale(q, q); x.beginPath(); x.roundRect(0, 0, W, H, R); x.roundRect(T, T, n.w, n.h, r); x.fill("evenodd");
  const url = c.toDataURL();
  el("div", { position: "absolute", left: -T + "px", top: -T + "px", width: W + "px", height: H + "px", background: cssGradient(g, col, a, W, H), webkitMaskImage: `url(${url})`, webkitMaskSize: "100% 100%", pointerEvents: "none" }, e);
}
function draw(n, parent, px, py) {
  if (!get(n, "Visible", true)) return;
  const group = n.c === "CanvasGroup";
  const alphaAll = group ? 1 - get(n, "GroupTransparency", 0) : 1;
  if (alphaAll <= 0.003) return;
  const rot = get(n, "Rotation", 0), r = radiusOf(n);
  const e = el("div", { position: "absolute", left: n.x - px + "px", top: n.y - py + "px", width: n.w + "px", height: n.h + "px" }, parent);
  if (rot) e.style.transform = `rotate(${rot}deg)`;
  if (group && alphaAll < 1) e.style.opacity = alphaAll;
  const bgA = 1 - get(n, "BackgroundTransparency", 0), base = get(n, "BackgroundColor3", [0.64, 0.64, 0.65]);
  const g = gradientOf(n);
  if (bgA > 0.003) {
    const b = el("div", { position: "absolute", inset: "0", borderRadius: r + "px" }, e);
    b.className = "paint"; b.title = n.n; // clash.js looks for these two
    b.style.background = g && !group ? cssGradient(g, base, bgA, n.w, n.h) : rgba(base, bgA);
  }
  if (group && g) { e.style.webkitMaskImage = cssGradient(g, [1, 1, 1], 1, n.w, n.h); }
  const strokes = (n.k || []).filter((c) => c.c === "UIStroke" && get(c, "Enabled", true));
  const textStroke = strokes.filter((s) => isText(n) && get(s, "ApplyStrokeMode", "Contextual") === "Contextual");
  const clip = group || get(n, "ClipsDescendants", n.c === "ScrollingFrame") || n.c === "ScrollingFrame";
  const box = clip ? el("div", { position: "absolute", inset: "0", overflow: "hidden", borderRadius: group ? r + "px" : "0" }, e) : e;
  for (const s of strokes) if (!textStroke.includes(s)) strokeBox(e, n, s, r);
  if (n.c === "ImageLabel" || n.c === "ImageButton" || n.c === "ViewportFrame") {
    const name = (n.a && n.a.Preview) || (n.c === "ViewportFrame" && n.n), link = get(n, "Image", ""), src = pictures[name] || (name && pictures[name.replace(/_\d+$/, "")]) || pictures[link] || (link.startsWith("rbxthumb://type=Avatar") ? pictures.player : null);
    const a = 1 - get(n, "ImageTransparency", 0);
    if (src && a > 0) { const im = el("img", { position: "absolute", inset: "0", width: "100%", height: "100%", objectFit: get(n, "ScaleType", "Stretch") === "Crop" ? "cover" : "contain", opacity: a, borderRadius: r + "px" }, box); im.src = src; const t = get(n, "ImageColor3", [1, 1, 1]); if (t[0] + t[1] + t[2] < 0.6) im.style.filter = "brightness(0)"; }
  }
  if (isText(n)) {
    const pad = padding(n), t = textOf(n), f = fontOf(n);
    const xa = get(n, "TextXAlignment", "Center"), ya = get(n, "TextYAlignment", "Center");
    const holder = el("div", { position: "absolute", left: pad[0] + "px", top: pad[1] + "px", width: n.w - pad[0] - pad[2] + "px", height: n.h - pad[1] - pad[3] + "px", display: "flex", justifyContent: { Left: "flex-start", Center: "center", Right: "flex-end" }[xa], alignItems: { Top: "flex-start", Center: "center", Bottom: "flex-end" }[ya] }, box);
    const s = el("div", { textAlign: xa.toLowerCase(), color: rgba(n.c === "TextBox" && get(n, "Text", "") === "" ? get(n, "PlaceholderColor3", [0.5, 0.5, 0.5]) : get(n, "TextColor3", [0, 0, 0]), 1 - get(n, "TextTransparency", 0)), flexShrink: "0" }, holder);
    s.className = "words"; s.title = n.n; s.lang = String(get(n, "TextSize", 14));
    styleText(s, n);
    if (get(n, "TextWrapped", false)) { s.style.maxWidth = "100%"; s.style.flexShrink = "1"; }
    if (get(n, "TextTruncate", "None") !== "None") { s.style.overflow = "hidden"; s.style.textOverflow = "ellipsis"; s.style.maxWidth = "100%"; s.style.flexShrink = "1"; }
    if (get(n, "RichText", false)) s.innerHTML = richHtml(t, n); else s.textContent = t;
    if (textStroke[0]) { const k = textStroke[0]; s.style.webkitTextStroke = `${get(k, "Thickness", 1) * 2}px ${rgba(get(k, "Color", [0, 0, 0]), 1 - get(k, "Transparency", 0))}`; s.style.paintOrder = "stroke fill"; s.style.strokeLinejoin = "round"; }
    if (g) { const m = measure(n, n.w); s.style.background = cssGradient(g, get(n, "TextColor3", [0, 0, 0]), 1 - get(n, "TextTransparency", 0), n.w, n.h); s.style.webkitBackgroundClip = "text"; s.style.color = "transparent"; if (textStroke[0]) { s.style.webkitTextStroke = "0"; } void m; }
    const room = [n.w - pad[0] - pad[2], n.h - pad[1] - pad[3]], m = measure(n, room[0]);
    const open = get(n, "TextTruncate", "None") === "None";
    if (t && (1 - get(n, "TextTransparency", 0)) > 0.05 && open && (m[0] > room[0] + 2.5 || m[1] > room[1] + Math.max(6, f.line * 0.35))) problems.push(`text does not fit: "${t.slice(0, 40)}" needs ${m[0]}x${m[1]}, has ${Math.round(room[0])}x${Math.round(room[1])}`);
  }
  const kids = (n.k || []).filter(isGui).map((c, i) => [c, i]).sort((a, b) => get(a[0], "ZIndex", 1) - get(b[0], "ZIndex", 1) || a[1] - b[1]);
  for (const [c] of kids) draw(c, box, n.x, n.y);
  if (n.c === "ScrollingFrame" && n.canvas) {
    const bar = get(n, "ScrollBarThickness", 12), a = 1 - get(n, "ScrollBarImageTransparency", 0), col = rgba(get(n, "ScrollBarImageColor3", [0, 0, 0]), a);
    if (bar > 0 && n.canvas[1] > n.h + 1) el("div", { position: "absolute", right: "0", top: "0", width: bar + "px", height: (n.h * n.h) / n.canvas[1] + "px", background: col }, box);
    if (bar > 0 && n.canvas[0] > n.w + 1) el("div", { position: "absolute", left: "0", bottom: "0", height: bar + "px", width: (n.w * n.w) / n.canvas[0] + "px", background: col }, box);
  }
  if (get(n, "Active", false) || n.c.endsWith("Button")) taps.push({ x: n.x, y: n.y, w: n.w, h: n.h, name: n.n });
}
let problems = [], taps = [];

window.show = (scene, frame) => {
  document.querySelectorAll(".screen").forEach((e) => e.remove());
  problems = []; taps = [];
  const [W, H] = scene.size;
  const root = el("div", { position: "absolute", left: "0", top: "0", width: W + "px", height: H + "px", overflow: "hidden" }, document.body);
  root.className = "screen";
  const world = scene.backs ? { backdrop: scene.backs[frame || 0] } : scene.world; // backs = a picture of the real place for every frame
  if (world && window.world) window.world(root, world, W, H);
  for (const g of scene.frames[frame || 0]) {
    g.s = 1; [g.x, g.y, g.w, g.h] = g.r;
    layout(g);
    const box = el("div", { position: "absolute", inset: "0" }, root);
    for (const c of (g.k || []).filter(isGui).map((c, i) => [c, i]).sort((a, b) => get(a[0], "ZIndex", 1) - get(b[0], "ZIndex", 1) || a[1] - b[1])) draw(c[0], box, 0, 0);
  }
  if (scene.device) window.device(root, scene, W, H);
  return { problems, taps };
};
// Roblox's own buttons and the phone's notch, so nothing hides under them
window.device = (root, scene, W, H) => {
  const d = scene.device, x = d.left || 0;
  for (let i = 0; i < 2; i++) {
    const b = el("div", { position: "absolute", left: x + 16 + i * 52 + "px", top: "7px", width: "44px", height: "44px", borderRadius: "22px", background: "rgba(18,18,21,.82)" }, root);
    if (i === 0) el("div", { position: "absolute", left: "13px", top: "13px", width: "18px", height: "18px", border: "4px solid #fff", boxSizing: "border-box", transform: "rotate(14deg)" }, b);
    else el("div", { position: "absolute", left: "12px", top: "13px", width: "20px", height: "15px", borderRadius: "4px", border: "2px solid #fff", boxSizing: "border-box" }, b);
  }
  // the chat, open at the start on computers and tablets
  if (W > 900 && !d.noChat) {
    const chat = el("div", { position: "absolute", left: "8px", top: "66px", width: Math.min(475, W * 0.4) * (W < 1100 ? 0.6 : 0.7) + "px", height: Math.min(275, H * 0.4) * 0.7 + "px", borderRadius: "8px", background: "rgba(25,27,29,.35)", color: "#fff", font: "500 14px Figtree", padding: "10px", boxSizing: "border-box", textShadow: "0 0 2px #000" }, root);
    chat.textContent = "Chat '/?' or '/help' for a list of chat commands.";
  }
  if (d.left) el("div", { position: "absolute", left: "-14px", top: H / 2 - 80 + "px", width: "42px", height: "160px", borderRadius: "0 20px 20px 0", background: "#000" }, root);
  if (d.bottom) el("div", { position: "absolute", left: W / 2 - 70 + "px", bottom: "7px", width: "140px", height: "5px", borderRadius: "3px", background: "rgba(0,0,0,.55)" }, root);
};
document.fonts.load("16px Oswald").then(() => Promise.all(["400 16px Oswald", "600 16px Oswald", "400 16px Grenze", "700 16px Grenze", "500 16px Figtree", "700 16px Figtree"].map((f) => document.fonts.load(f)))).then(() => { window.ready = true; });
