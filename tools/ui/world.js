// A stand-in for the game world behind the screens: a village at dusk, partly drained of colour, with the real models in it.
window.world = (root, w, W, H) => {
  // w.backdrop = a picture of the real place, drawn by another tool. Its path starts at the project
  if (w.backdrop) { const im = document.createElement("img"); im.src = "../../" + w.backdrop; im.onerror = () => im.remove(); Object.assign(im.style, { position: "absolute", left: 0, top: 0, width: W + "px", height: H + "px", objectFit: "cover" }); root.appendChild(im); return; }
  const c = document.createElement("canvas"); c.width = W * 2; c.height = H * 2; c.style.width = W + "px"; c.style.height = H + "px"; root.appendChild(c);
  const x = c.getContext("2d"); x.scale(2, 2);
  const hz = H * 0.4, col = w.colour === undefined ? 0.6 : w.colour;
  let seed = 11; const rnd = () => ((seed = (seed * 16807) % 2147483647) / 2147483647);
  const mix = (a, b, k, al) => `rgba(${a.map((v, i) => Math.round(v + (b[i] - v) * k)).join(",")},${al === undefined ? 1 : al})`;
  const paper = [248, 244, 234];
  const P = {
    sound: { top: [74, 62, 128], low: [250, 178, 112], far: [150, 116, 150], mid: [112, 84, 128], near: [82, 60, 98], ground: [206, 170, 124], lamp: [255, 214, 120] },
    glass: { top: [52, 22, 58], low: [255, 126, 92], far: [150, 70, 96], mid: [104, 46, 76], near: [70, 30, 56], ground: [150, 104, 104], lamp: [255, 180, 90] },
    water: { top: [40, 88, 146], low: [168, 222, 226], far: [112, 156, 176], mid: [76, 116, 144], near: [50, 82, 112], ground: [150, 170, 172], lamp: [255, 236, 170] },
    paper: { top: [196, 176, 150], low: [250, 232, 204], far: [214, 190, 168], mid: [190, 150, 136], near: [160, 110, 110], ground: [226, 206, 176], lamp: [255, 240, 200] },
  }[w.element || "sound"];
  const sky = x.createLinearGradient(0, 0, 0, hz); sky.addColorStop(0, mix(paper, P.top, col)); sky.addColorStop(1, mix(paper, P.low, col)); x.fillStyle = sky; x.fillRect(0, 0, W, hz + 2);
  const sun = x.createRadialGradient(W * 0.62, hz, 0, W * 0.62, hz, H * 0.55); sun.addColorStop(0, mix(paper, [255, 236, 190], col, 0.9)); sun.addColorStop(1, mix(paper, [255, 236, 190], col, 0)); x.fillStyle = sun; x.fillRect(0, 0, W, hz + 2);
  const row = (color, size, gap, lamps) => {
    for (let px = -gap; px < W + gap; px += gap * (0.7 + rnd() * 0.6)) {
      const s = H * size * (0.75 + rnd() * 0.6), b = hz + H * 0.02, wd = s * (0.55 + rnd() * 0.3);
      x.fillStyle = color; x.beginPath(); x.rect(px - wd / 2, b - s * 0.6, wd, s * 0.62); x.fill();
      x.beginPath(); x.moveTo(px - wd * 0.72, b - s * 0.56); x.quadraticCurveTo(px - wd * 0.1, b - s * 0.7, px, b - s * (1.05 + rnd() * 0.3)); x.quadraticCurveTo(px + wd * 0.1, b - s * 0.7, px + wd * 0.72, b - s * 0.56); x.closePath(); x.fill();
      if (lamps && rnd() > 0.35) { x.fillStyle = mix(paper, P.lamp, col, 0.95); x.fillRect(px - wd * 0.09, b - s * 0.4, wd * 0.16, s * 0.15); }
    }
  };
  row(mix(paper, P.far, col, 0.75), 0.17, W / 13); row(mix(paper, P.mid, col), 0.2, W / 9, true); row(mix(paper, P.near, col), 0.13, W / 6, true);
  const g = x.createLinearGradient(0, hz, 0, H); g.addColorStop(0, mix(paper, P.ground.map((v) => v * 0.86), col)); g.addColorStop(1, mix(paper, P.ground, col)); x.fillStyle = g; x.fillRect(0, hz + H * 0.02, W, H);
  // round paving, wider as it comes closer
  x.strokeStyle = mix(paper, P.near, col, 0.2); x.lineWidth = 1.2;
  for (let i = 1; i < 12; i++) { const r = Math.pow(i / 11, 1.7); x.beginPath(); x.ellipse(W / 2, H * 0.62, W * 0.95 * r, H * 0.46 * r, 0, 0, 7); x.stroke(); }
  for (let i = 0; i < 26; i++) { const a = (i / 26) * Math.PI * 2; x.beginPath(); x.moveTo(W / 2 + Math.cos(a) * W * 0.07, H * 0.62 + Math.sin(a) * H * 0.035); x.lineTo(W / 2 + Math.cos(a) * W, H * 0.62 + Math.sin(a) * H * 0.48); x.stroke(); }
  // who is standing there. pic = a cut-out made by tools/ui/models.js
  for (const e of [...(w.foes || [])].sort((a, b) => a.y - b.y)) {
    x.fillStyle = "rgba(20,18,26,.28)"; x.beginPath(); x.ellipse(e.x, e.y, e.s * 0.42, e.s * 0.1, 0, 0, 7); x.fill();
    const src = e.pic && window.pictures[e.pic];
    if (src) { const im = document.createElement("img"); im.src = src; Object.assign(im.style, { position: "absolute", height: e.s * (e.grow || 1.16) + "px", left: e.x + "px", top: e.y + e.s * 0.06 + "px", transform: "translate(-50%,-100%)", filter: e.drained ? "grayscale(1) brightness(1.5) contrast(.9)" : "" }); root.appendChild(im); }
    else { x.fillStyle = "#2a2230"; x.beginPath(); x.moveTo(e.x - e.s * 0.24, e.y); x.quadraticCurveTo(e.x - e.s * 0.3, e.y - e.s * 0.55, e.x, e.y - e.s * 0.66); x.quadraticCurveTo(e.x + e.s * 0.3, e.y - e.s * 0.55, e.x + e.s * 0.24, e.y); x.fill(); x.beginPath(); x.arc(e.x, e.y - e.s * 0.76, e.s * 0.17, 0, 7); x.fill(); }
  }
};
