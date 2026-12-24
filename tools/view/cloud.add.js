// Added to the world's viewer by tools/view/film.sh build: ribbons and particles, all in one sorted cloud. The same as in
// tools/duel/stage.add.js and tools/library/view.src.js; only the fog is this viewer's own.
// pictures that come close to the ones every Roblox player has: fire, smoke, spark, glow, core, ring, and plain white
const TILE = 128, TILES = ["fire", "smoke", "spark", "glow", "core", "ring", "flat"];
const atlas = (() => {
  const c = document.createElement("canvas"); c.width = TILE * TILES.length; c.height = TILE;
  const g = c.getContext("2d"), px = g.createImageData(c.width, c.height);
  const h2 = (x, y) => { const s = Math.sin(x * 127.1 + y * 311.7) * 43758.5453; return s - Math.floor(s); };
  const vn = (x, y) => { const i = Math.floor(x), j = Math.floor(y); let f = x - i, e = y - j; f = f * f * (3 - 2 * f); e = e * e * (3 - 2 * e); return (h2(i, j) * (1 - f) + h2(i + 1, j) * f) * (1 - e) + (h2(i, j + 1) * (1 - f) + h2(i + 1, j + 1) * f) * e; };
  const fb = (x, y) => vn(x, y) * 0.5 + vn(x * 2.1 + 5, y * 2.1) * 0.27 + vn(x * 4.3, y * 4.3 + 9) * 0.15 + vn(x * 8.7 + 2, y * 8.7) * 0.08;
  const sm = (a, b, x) => { const t = Math.max(0, Math.min(1, (x - a) / (b - a))); return t * t * (3 - 2 * t); };
  TILES.forEach((name, n) => {
    for (let j = 0; j < TILE; j++) for (let i = 0; i < TILE; i++) {
      const x = ((i + 0.5) / TILE) * 2 - 1, y = 1 - ((j + 0.5) / TILE) * 2, r = Math.hypot(x, y);
      let a = 0, v = 1; // how solid, how bright
      if (name === "fire") { // a soft lick: round below, torn above
        const w = fb(x * 2.2 + 3, y * 1.7 - 2), q = Math.hypot(x * (1.15 + 0.55 * Math.max(0, y)), y * 0.95 + 0.06);
        a = sm(1.0, 0.18, q + (w - 0.45) * 0.95) * sm(1, 0.84, r); v = 0.72 + 0.5 * w;
      } else if (name === "smoke") {
        const w = fb(x * 2.6 + 7, y * 2.6 + 1); a = sm(0.98, 0.2, r + (w - 0.45) * 0.8) * sm(1, 0.86, r); v = 0.62 + 0.7 * fb(x * 3.1 - 4, y * 3.1 + 8);
      } else if (name === "spark") {
        const star = Math.max(0, 1 - Math.abs(x) * 9 - Math.abs(y) * 1.15) + Math.max(0, 1 - Math.abs(y) * 9 - Math.abs(x) * 1.15); a = Math.min(1, sm(0.34, 0.04, r) + star * 0.8 + 0.25 * Math.pow(Math.max(0, 1 - r), 3));
      } else if (name === "glow") a = Math.pow(Math.max(0, 1 - r), 1.35);
      else if (name === "core") { const w = fb(x * 3.4, y * 3.4 + 4); a = sm(0.96, 0.5, r + (w - 0.45) * 0.6); v = 0.45 + 0.95 * fb(x * 4.2 + 9, y * 4.2); }
      else if (name === "ring") a = Math.pow(Math.max(0, 1 - Math.abs(r - 0.78) / 0.2), 1.6);
      else a = 1;
      const k = (j * c.width + n * TILE + i) * 4;
      px.data[k] = px.data[k + 1] = px.data[k + 2] = Math.max(0, Math.min(255, v * 200)); px.data[k + 3] = Math.max(0, Math.min(255, a * 255));
    }
  });
  g.putImageData(px, 0, 0);
  const t = new THREE.CanvasTexture(c); t.premultiplyAlpha = false; t.generateMipmaps = false; t.minFilter = THREE.LinearFilter; return t;
})();
const cloudMat = new THREE.ShaderMaterial({
  uniforms: { map: { value: atlas }, light: { value: new THREE.Color(1, 1, 1) }, fogc: { value: new THREE.Color() }, fogd: { value: 0 } },
  vertexShader: "attribute vec4 tint; attribute vec3 how; varying vec4 vT; varying vec2 vU; varying vec3 vH; varying float vD; void main(){ vT=tint; vU=uv; vH=how; vec4 p=viewMatrix*vec4(position,1.0); vD=-p.z; gl_Position=projectionMatrix*p; }",
  // how: glow (1 adds light), brightness, how much the world lights it
  fragmentShader: `uniform sampler2D map; uniform vec3 light,fogc; uniform float fogd; varying vec4 vT; varying vec2 vU; varying vec3 vH; varying float vD;
    void main(){ vec4 t=texture2D(map,vU); float a=t.a*vT.a; if(a<0.004) discard; vec3 c=vT.rgb*(t.rgb*1.275)*mix(vec3(vH.y),light,vH.z);
      float f=1.0-exp(-fogd*fogd*vD*vD); c=mix(c,fogc,f*(1.0-vH.x)); gl_FragColor=vec4(c*a,a*(1.0-vH.x)); }`,
  transparent: true, depthWrite: false, side: THREE.DoubleSide, blending: THREE.CustomBlending, blendSrc: THREE.OneFactor, blendDst: THREE.OneMinusSrcAlphaFactor, blendEquation: THREE.AddEquation,
});
const cloudGeo = new THREE.BufferGeometry();
const cloud = new THREE.Mesh(cloudGeo, cloudMat);
cloud.frustumCulled = false; cloud.renderOrder = 5;
function pour(list) {
  const eye = camera.position, R = new THREE.Vector3(), U = new THREE.Vector3(), F = new THREE.Vector3();
  camera.matrixWorld.extractBasis(R, U, F);
  const quads = []; // [depth, 12 numbers of corners, tile, uv v0 v1, colours of the two ends, how]
  const c = new THREE.Color();
  const lin = (r, g, b) => { c.setRGB(r, g, b, THREE.SRGBColorSpace); return [c.r, c.g, c.b]; };
  for (const x of list) {
    const tile = TILES.indexOf(x.t);
    if (x.k === "par") {
      const step = x.fly ? 13 : 10;
      for (let i = 0; i < x.q.length; i += step) {
        const q = x.q, w = q[i + 3] / 2, s = q[i + 4], wide = s >= 0 ? w / (1 + s * 0.6) : w * (1 - s), tall = s >= 0 ? w * (1 + s) : w / (1 - s * 1.4);
        let rx = R.x, ry = R.y, rz = R.z, ux = U.x, uy = U.y, uz = U.z;
        if (x.fly) { // lies along its way, turned to the camera around it
          const vx = q[i + 10], vy = q[i + 11], vz = q[i + 12], ex = eye.x - q[i], ey = eye.y - q[i + 1], ez = eye.z - q[i + 2];
          let sx = vy * ez - vz * ey, sy = vz * ex - vx * ez, sz = vx * ey - vy * ex; const n = Math.hypot(sx, sy, sz) || 1;
          rx = sx / n; ry = sy / n; rz = sz / n; ux = vx; uy = vy; uz = vz;
        } else if (q[i + 5]) {
          const a = (q[i + 5] * Math.PI) / 180, ca = Math.cos(a), sa = Math.sin(a);
          rx = R.x * ca + U.x * sa; ry = R.y * ca + U.y * sa; rz = R.z * ca + U.z * sa; ux = U.x * ca - R.x * sa; uy = U.y * ca - R.y * sa; uz = U.z * ca - R.z * sa;
        }
        const px = q[i], py = q[i + 1], pz = q[i + 2];
        const depth = (px - eye.x) * -F.x + (py - eye.y) * -F.y + (pz - eye.z) * -F.z;
        if (depth < 0.7) continue;
        const col = [...lin(q[i + 6], q[i + 7], q[i + 8]), q[i + 9] * Math.min(1, (depth - 0.7) / 3)];
        quads.push([depth - (x.z || 0), [px - rx * wide - ux * tall, py - ry * wide - uy * tall, pz - rz * wide - uz * tall, px + rx * wide - ux * tall, py + ry * wide - uy * tall, pz + rz * wide - uz * tall, px + rx * wide + ux * tall, py + ry * wide + uy * tall, pz + rz * wide + uz * tall, px - rx * wide + ux * tall, py - ry * wide + uy * tall, pz - rz * wide + uz * tall], tile, 0, 1, col, col, x]);
      }
    } else {
      const N = 10, P = x.q, pts = [], at = (l, t) => { for (let i = 0; i < l.length - 1; i++) if (t <= l[i + 1][0]) { const f = (t - l[i][0]) / (l[i + 1][0] - l[i][0] || 1); return l[i].slice(1).map((v, k) => v * (1 - f) + l[i + 1][k + 1] * f); } return l[l.length - 1].slice(1); };
      for (let i = 0; i <= N; i++) { const t = i / N, m = 1 - t, a = m * m * m, b = 3 * m * m * t, d = 3 * m * t * t, e = t * t * t; pts.push([0, 1, 2].map((k) => P[0][k] * a + P[1][k] * b + P[2][k] * d + P[3][k] * e)); }
      const side = pts.map((p, i) => { const a = pts[Math.max(0, i - 1)], b = pts[Math.min(N, i + 1)], v = [b[0] - a[0], b[1] - a[1], b[2] - a[2]], e = [eye.x - p[0], eye.y - p[1], eye.z - p[2]]; const s = [v[1] * e[2] - v[2] * e[1], v[2] * e[0] - v[0] * e[2], v[0] * e[1] - v[1] * e[0]], n = Math.hypot(...s) || 1, w = (x.w[0] + (x.w[1] - x.w[0]) * (i / N)) / 2; return s.map((q) => (q / n) * w); });
      const cols = pts.map((_, i) => [...lin(...at(x.c, i / N)), at(x.f, i / N)[0]]);
      const mid = pts[N >> 1], depth = (mid[0] - eye.x) * -F.x + (mid[1] - eye.y) * -F.y + (mid[2] - eye.z) * -F.z;
      for (let i = 0; i < N; i++) {
        const p = pts[i], q = pts[i + 1], a = side[i], b = side[i + 1];
        const near = Math.min((p[0] - eye.x) * -F.x + (p[1] - eye.y) * -F.y + (p[2] - eye.z) * -F.z, (q[0] - eye.x) * -F.x + (q[1] - eye.y) * -F.y + (q[2] - eye.z) * -F.z);
        if (near < 0.4) continue;
        quads.push([depth, [p[0] - a[0], p[1] - a[1], p[2] - a[2], p[0] + a[0], p[1] + a[1], p[2] + a[2], q[0] + b[0], q[1] + b[1], q[2] + b[2], q[0] - b[0], q[1] - b[1], q[2] - b[2]], tile, i / N, (i + 1) / N, cols[i], cols[i + 1], x]);
      }
    }
  }
  quads.sort((a, b) => b[0] - a[0]);
  const n = quads.length, pos = new Float32Array(n * 12), uv = new Float32Array(n * 8), tint = new Float32Array(n * 16), how = new Float32Array(n * 12), idx = new Uint32Array(n * 6);
  const T = TILES.length, e = 0.5 / (TILE * T);
  quads.forEach((q, i) => {
    pos.set(q[1], i * 12);
    const u0 = q[2] / T + e, u1 = (q[2] + 1) / T - e;
    uv.set([u0, q[3], u1, q[3], u1, q[4], u0, q[4]], i * 8);
    tint.set(q[5], i * 16); tint.set(q[5], i * 16 + 4); tint.set(q[6], i * 16 + 8); tint.set(q[6], i * 16 + 12);
    const h = [q[7].g, q[7].b, q[7].l || 0]; for (let k = 0; k < 4; k++) how.set(h, i * 12 + k * 3);
    idx.set([i * 4, i * 4 + 1, i * 4 + 2, i * 4, i * 4 + 2, i * 4 + 3], i * 6);
  });
  cloudGeo.setAttribute("position", new THREE.BufferAttribute(pos, 3));
  cloudGeo.setAttribute("uv", new THREE.BufferAttribute(uv, 2));
  cloudGeo.setAttribute("tint", new THREE.BufferAttribute(tint, 4));
  cloudGeo.setAttribute("how", new THREE.BufferAttribute(how, 3));
  cloudGeo.setIndex(new THREE.BufferAttribute(idx, 1));
  cloud.visible = n > 0;
  cloudMat.uniforms.light.value.copy(shade.color).multiplyScalar(shade.intensity * 0.32).add(sun.color.clone().multiplyScalar(sun.intensity * 0.16));
  if (scene.fog) cloudMat.uniforms.fogc.value.copy(scene.fog.color);
  cloudMat.uniforms.fogd.value = scene.fog ? scene.fog.density : 0;
}
scene.add(cloud);
