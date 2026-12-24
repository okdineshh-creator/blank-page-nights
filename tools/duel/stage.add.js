// Films the game's own moving parts, ribbons and particles inside a finished area. Glued behind the world's view.src.js,
// so it has the same stone, sky, mist and light. Rebuild: tools/duel/build.sh
const FG = {
  box: GEO[0], ball: new THREE.SphereGeometry(0.5, 24, 16), cyl: new THREE.CylinderGeometry(0.5, 0.5, 1, 24), wedge: GEO[3], corner: GEO[4],
  cone: new THREE.ConeGeometry(1, 1, 24).translate(0, 0.5, 0),
};
const LAMP = 1.06 * Math.PI; // how bright the world's viewer draws a lamp of strength 1
const rings = new Map();
function ringGeo(inner, arc) {
  const i = Math.round(inner * 100) / 100, a = Math.round(arc), key = i + ":" + a;
  if (!rings.has(key)) {
    const g = new THREE.RingGeometry(Math.max(i, 0.0001), 1, 64, 1, Math.PI / 2 - (a * Math.PI) / 360, (a * Math.PI) / 180);
    g.rotateX(-Math.PI / 2);
    rings.set(key, g);
  }
  return rings.get(key);
}
const FRESNEL = {
  vertexShader: "varying vec3 vN; varying vec3 vV; void main(){ vec4 p = modelViewMatrix * vec4(position,1.0); vN = normalize(normalMatrix*normal); vV = normalize(-p.xyz); gl_Position = projectionMatrix*p; }",
  fragmentShader: "uniform vec3 c; uniform float a; varying vec3 vN; varying vec3 vV; void main(){ float f = pow(1.0-abs(dot(normalize(vN),normalize(vV))),2.2); gl_FragColor = vec4(c*(0.6+f*1.6), (0.10+f*0.95)*a); }",
};
MATS.steel = [18, 0.42, 0.45, 0.6];
// solid pieces are drawn many at a time: one row of copies for each shape and material
const SHADE = {};
function solid(name) {
  if (SHADE[name]) return SHADE[name];
  let m;
  if (name === "neon") m = new THREE.MeshBasicMaterial(); // Roblox draws neon far brighter than its colour, the world's neon() knows how much
  else {
    const base = matOf(name, 1);
    m = base.clone(); m.color.set(1, 1, 1);
    // the grain stays where it is while the piece moves
    m.onBeforeCompile = (s) => { base.onBeforeCompile(s); s.vertexShader = s.vertexShader.replace(/vSeed=fract\([^;]*;/, "vSeed=0.37;"); };
    m.customProgramCacheKey = () => "piece" + name;
  }
  return (SHADE[name] = m);
}
const mats = new Map();
function material(name, color, alpha) { // the see-through ones
  const key = name + color + alpha.toFixed(2);
  let m = mats.get(key);
  if (m) return m;
  const c = new THREE.Color(color);
  if (name === "neon" || name === "flat") {
    if (name === "neon") c.copy(neon("#" + new THREE.Color(color).getHexString()));
    m = new THREE.MeshBasicMaterial({ color: c, transparent: alpha < 0.999, opacity: alpha, depthWrite: alpha > 0.6, side: name === "flat" ? THREE.DoubleSide : THREE.FrontSide });
  } else if (name === "field") {
    m = new THREE.ShaderMaterial({ ...FRESNEL, uniforms: { c: { value: c }, a: { value: alpha } }, transparent: true, depthWrite: false, side: THREE.FrontSide });
  } else {
    const [, rough, metal, env] = MATS[name] || MATS.smooth;
    m = new THREE.MeshStandardMaterial({ roughness: rough, metalness: metal, envMapIntensity: env, color: c, transparent: alpha < 0.999, opacity: alpha, depthWrite: alpha > 0.6 });
  }
  if (mats.size > 6000) mats.clear();
  mats.set(key, m);
  return m;
}
const PAPER = new THREE.MeshBasicMaterial({ color: "#E9DDC2", side: THREE.BackSide });
function sheet(x) {
  const g = new THREE.BufferGeometry(), at = [], col = [], tri = [], c = new THREE.Color();
  const stops = x.g.length > 1 ? x.g : [x.g[0], [1, x.g[0][1]]];
  stops.forEach(([t, h], i) => {
    c.set(h);
    for (const side of [0.5, -0.5]) { at.push(side * x.w, (0.5 - t) * x.h, -0.1); col.push(c.r, c.g, c.b); }
    if (i) { const k = i * 2; tri.push(k - 2, k, k - 1, k - 1, k, k + 1); }
  });
  g.setAttribute("position", new THREE.Float32BufferAttribute(at, 3));
  g.setAttribute("color", new THREE.Float32BufferAttribute(col, 3));
  g.setIndex(tri);
  const front = new THREE.Mesh(g, new THREE.MeshBasicMaterial({ vertexColors: true, side: THREE.FrontSide, transparent: x.a < 0.999, opacity: x.a, depthWrite: true }));
  front.add(new THREE.Mesh(g, PAPER));
  front.userData.own = true;
  return front;
}

// ───────── ribbons and particles, all in one sorted cloud ─────────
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
  if (scene.fog) { cloudMat.uniforms.fogc.value.copy(scene.fog.color); cloudMat.uniforms.fogd.value = scene.fog.density; }
}

// what stands inside the painted circle is gone for now, like Controllers/Stage does it
let stood = null, was = "";
function swallow(gone) {
  const key = JSON.stringify(gone || 0);
  if (key === was) return;
  was = key;
  if (!stood) {
    stood = [];
    const m = new THREE.Matrix4();
    world.children.forEach((mesh) => {
      if (!mesh.isInstancedMesh) return;
      for (let i = 0; i < mesh.count; i++) {
        mesh.getMatrixAt(i, m);
        const e = m.elements;
        const tall = Math.abs(e[1]) + Math.abs(e[5]) + Math.abs(e[9]);
        if (e[13] + tall / 2 > 0.17) stood.push({ mesh, i, m: m.clone(), x: e[12], z: e[14], gone: false });
      }
    });
  }
  const none = new THREE.Matrix4().makeScale(0, 0, 0);
  for (const s of stood) {
    const now = !!gone && (s.x - gone[0]) ** 2 + (s.z - gone[1]) ** 2 < gone[2] ** 2;
    if (now !== s.gone) { s.gone = now; s.mesh.setMatrixAt(s.i, now ? none : s.m); s.mesh.instanceMatrix.needsUpdate = true; }
  }
  world.children.forEach((m) => { if (m.isSprite) m.visible = !(gone && (m.position.x - gone[0]) ** 2 + (m.position.z - gone[1]) ** 2 < (gone[2] + 14) ** 2); });
}
const live = new THREE.Group(), glows = new THREE.Group();
scene.add(live, glows, cloud);
for (let i = 0; i < 4; i++) glows.add(new THREE.PointLight(0xffffff, 0, 10, 1.4));

const maskMats = [0,1,2,3,4,5,6,7].map((i) => { const m = new THREE.MeshBasicMaterial(); m.color.setRGB(1, i / 8, 0, THREE.LinearSRGBColorSpace); return m; }), blackMat = new THREE.MeshBasicMaterial({ color: 0x000000 });
const INK = {
  uniforms: { tDiffuse: { value: null }, tMask: { value: null }, line: { value: [0,1,2,3,4,5,6,7].map(() => new THREE.Vector4(0.078, 0.07, 0.1, 0.9)) }, px: { value: new THREE.Vector2() }, k: { value: [new THREE.Vector3(), new THREE.Vector3(), new THREE.Vector3()] }, t: { value: [new THREE.Color(1, 1, 1), new THREE.Color(1, 1, 1), new THREE.Color(1, 1, 1)] } },
  vertexShader: QUAD,
  // the ink outline, then Roblox's colour correction on the finished picture
  fragmentShader: `uniform sampler2D tDiffuse, tMask; uniform vec2 px; uniform vec4 line[8]; uniform vec3 k[3]; uniform vec3 t[3]; varying vec2 vUv;
    void main(){ vec3 o=texture2D(tDiffuse,vUv).rgb; vec4 q=texture2D(tMask,vUv); float me=q.r, m=0.0, w=0.0;
      for(int i=0;i<12;i++){ float a=float(i)*0.5236; vec4 s=texture2D(tMask,vUv+vec2(cos(a),sin(a))*px*1.7); if(s.r>m){ m=s.r; w=s.g/max(s.r,0.01); } }
      vec4 L=line[int(clamp(floor(w*8.0+0.5),0.0,7.0))];
      o=mix(o,L.rgb,clamp(m-me,0.0,1.0)*L.a);
      for(int i=0;i<3;i++){ o=(o-0.5)*(1.0+k[i].y)+0.5+k[i].x; float l=dot(o,vec3(0.3,0.59,0.11)); o=clamp(mix(vec3(l),o,1.0+k[i].z)*t[i],0.0,1.0); }
      gl_FragColor=vec4(o,1.0); }`,
};
let ink, mask, film;
window.loadFilm = (d) => {
  film = d;
  d.world.size = d.size;
  while (lamps.children.length > 7) lamps.remove(lamps.children[lamps.children.length - 1]);
  sun.shadow.mapSize.set(2048, 2048);
  window.load(d.world);
  mask = new THREE.WebGLRenderTarget(size[0], size[1], { samples: 4 });
  ink = new ShaderPass(INK);
  composer.addPass(ink);
  return document.fonts.load("600 40px 'Grenze Gotisch'").then(() => document.fonts.load("600 40px Oswald")).then(() => true);
};
const PM = new THREE.Matrix4(), PS = new THREE.Matrix4();
function whole(p, sx, sy, sz) {
  PM.set(p[3], p[4], p[5], p[0], p[6], p[7], p[8], p[1], p[9], p[10], p[11], p[2], 0, 0, 0, 1);
  return PM.multiply(PS.makeScale(sx, sy, sz));
}
function put(mesh, p, sx, sy, sz) {
  mesh.matrix.copy(whole(p, sx, sy, sz));
  mesh.matrixAutoUpdate = false;
  mesh.matrixWorldNeedsUpdate = true;
}
window.draw = (index, cam) => {
  window.last = index;
  const f = film.frames[index], c = cam || f.cam;
  live.children.forEach((m) => { if (m.userData.own) { m.geometry.dispose(); m.material.dispose(); } if (m.isInstancedMesh) m.dispose(); });
  live.clear();
  swallow(f.gone);
  camera.fov = c.f || 70;
  camera.position.set(...c.p);
  camera.up.set(0, 1, 0);
  camera.lookAt(...c.l);
  if (c.roll) camera.rotateZ((c.roll * Math.PI) / 180);
  camera.updateProjectionMatrix();
  camera.updateMatrixWorld();
  sky.position.copy(camera.position);
  let light = 0;
  const rows = new Map(), soft = [], col = new THREE.Color();
  for (const x of Array.isArray(f.fx) ? f.fx : []) {
    if (x.k === "light") {
      const g = glows.children[light++];
      if (g) { g.color.set(x.c); g.intensity = x.power * LAMP; g.distance = x.r; g.position.set(...x.p); }
      continue;
    }
    if (x.k === "par" || x.k === "rib") { soft.push(x); continue; }
    if (x.k !== "sheet" && x.k !== "ring" && x.a > 0.995 && x.m !== "field" && x.m !== "flat") {
      const key = x.k + "|" + (x.m || "neon") + "|" + (x.o || "");
      if (!rows.has(key)) rows.set(key, []);
      rows.get(key).push(x);
      continue;
    }
    let mesh;
    if (x.k === "sheet") { mesh = sheet(x); put(mesh, x.p, 1, 1, 1); }
    else if (x.k === "ring") { mesh = new THREE.Mesh(ringGeo(x.i, x.arc || 360), material("flat", x.c, x.a)); put(mesh, x.p, x.r, 1, x.r); }
    else { mesh = new THREE.Mesh(FG[x.k], material(x.m || "neon", x.c, x.a)); put(mesh, x.p, ...x.s); mesh.castShadow = x.m !== "neon" && x.m !== "flat" && x.m !== "field" && x.a > 0.7; mesh.receiveShadow = x.a > 0.5; }
    mesh.frustumCulled = false;
    mesh.userData.o = x.o;
    live.add(mesh);
  }
  for (const [key, list] of rows) {
    const [k, m, o] = key.split("|"), mesh = new THREE.InstancedMesh(FG[k], solid(m), list.length);
    list.forEach((x, i) => { mesh.setMatrixAt(i, whole(x.p, ...x.s)); mesh.setColorAt(i, m === "neon" ? neon(x.c) : col.set(x.c)); });
    mesh.castShadow = m !== "neon"; mesh.receiveShadow = m !== "neon"; mesh.frustumCulled = false; mesh.userData.o = o;
    live.add(mesh);
  }
  for (let i = light; i < glows.children.length; i++) glows.children[i].intensity = 0;
  pour(soft);
  const at = film.focus || [0, 0, 0], r = film.shadow || 90;
  sun.target.position.set(...at); sun.position.set(...at).addScaledVector(sun.userData.d, 500); sun.target.updateMatrixWorld();
  const s = sun.shadow.camera; s.left = s.bottom = -r; s.right = s.top = r; s.near = 1; s.far = 1200; s.updateProjectionMatrix();
  const dir = new THREE.Vector3(), v = new THREE.Vector3(); camera.getWorldDirection(dir);
  const near = f.gone ? [] : (data.lights || []).map((l) => { v.set(l.p[0], l.p[1], l.p[2]).sub(camera.position); const dist = v.length(); const front = v.dot(dir) > -l.r ? 1 : 6; return [dist * front / (l.r * 0.5 + 10), l]; }).sort((a, b) => a[0] - b[0]);
  lamps.children.forEach((p, i) => { const l = near[i] && near[i][1]; if (l) { p.color.copy(sq(l.c)); p.intensity = l.power * LAMP; p.distance = l.r; p.position.set(...l.p); } else p.intensity = 0; });
  const d = sun.userData.d, sunAt = d.clone().multiplyScalar(4000).add(camera.position).project(camera), fu = finish.uniforms, tan = Math.tan((camera.fov * Math.PI) / 360);
  fu.rays.value = f.gone ? 0 : Math.min(Math.max(d.y * 10, 0), 1) * Math.max(d.dot(dir), 0) * sun.userData.rays * 0.05;
  fu.at.value.set(sunAt.x * 0.5 + 0.5, sunAt.y * 0.5 + 0.5); fu.look.value.set(tan * camera.aspect, tan, 0, 0); fu.sunView.value.copy(d).transformDirection(camera.matrixWorldInverse);
  // the outline mask: everything solid in black first, then the outlined models in white where nothing covers them
  const fog = scene.fog, seen = sky.visible, drawn = cloud.visible;
  const u = ink.uniforms;
  const lined = live.children.some((m) => m.userData.o), lines = [...new Set(live.children.map((m) => String(m.userData.o || "")).filter(Boolean))].slice(0, 8);
  sky.visible = false; scene.fog = null; cloud.visible = false;
  renderer.shadowMap.autoUpdate = false; renderer.shadowMap.needsUpdate = false;
  renderer.setRenderTarget(mask); renderer.setClearColor(0x000000, 1); renderer.clear();
  if (lined) {
    renderer.autoClear = false;
    live.children.forEach((m) => { m.visible = !m.userData.o && m.material.depthWrite; });
    scene.overrideMaterial = blackMat; renderer.render(scene, camera);
    world.visible = false; ground.visible = false;
    lines.forEach((name, i) => {
      if (name !== "1") { const q = new THREE.Color(name).convertLinearToSRGB(); u.line.value[i].set(q.r, q.g, q.b, 0.75); }
      else u.line.value[i].set(0.078, 0.07, 0.1, 0.9);
      live.children.forEach((m) => { m.visible = String(m.userData.o || "") === name; });
      scene.overrideMaterial = maskMats[i]; renderer.render(scene, camera);
    });
    renderer.autoClear = true;
  }
  renderer.setRenderTarget(null);
  renderer.shadowMap.autoUpdate = true; renderer.shadowMap.needsUpdate = true;
  scene.overrideMaterial = null; world.visible = true; ground.visible = true; sky.visible = seen; scene.fog = fog; cloud.visible = drawn;
  live.children.forEach((m) => { m.visible = true; });
  const gs = Array.isArray(f.grades) ? f.grades : [];
  u.tMask.value = mask.texture; u.px.value.set(1 / size[0], 1 / size[1]);
  for (let i = 0; i < 3; i++) { const g = gs[i] || { b: 0, c: 0, s: 0, t: "#ffffff" }; u.k.value[i].set(g.b, g.c, g.s); u.t.value[i].set(g.t).convertLinearToSRGB(); }
  composer.render();
};
const over = document.createElement("canvas");
const TITLE = "'Grenze Gotisch', serif", LABEL = "Oswald, sans-serif";
function overlay(frame) {
  const h = frame.hud;
  if (!h) return canvas;
  const [w, H] = size, g = over.getContext("2d");
  if (over.width !== w || over.height !== H) { over.width = w; over.height = H; }
  g.globalAlpha = 1;
  g.drawImage(canvas, 0, 0);
  const words = (text, font, px, x, y, color, line, write, alpha, turn) => {
    g.save(); g.translate(x, y); if (turn) g.rotate(turn);
    g.font = `700 ${px}px ${font}`;
    const wide = g.measureText(text).width;
    if (write < 1) { g.beginPath(); g.rect(-px, -px * 1.4, px + (wide + px * 0.4) * Math.max(0, write), px * 2.2); g.clip(); }
    g.globalAlpha = alpha; g.lineJoin = "round"; g.lineWidth = line; g.strokeStyle = "#14121A"; g.strokeText(text, 0, 0); g.fillStyle = color; g.fillText(text, 0, 0);
    g.restore();
  };
  for (const n of Array.isArray(h.numbers) ? h.numbers : []) {
    const px = Math.round(H * n.size);
    g.save(); g.globalAlpha = n.a; g.translate(n.x * w, n.y * H); g.rotate(n.r || 0);
    g.font = `700 ${px}px ${LABEL}`; g.textAlign = "center"; g.textBaseline = "middle"; g.lineJoin = "round"; g.lineWidth = px * 0.2; g.strokeStyle = "#14121A"; if (n.line !== false) g.strokeText(n.t, 0, 0); g.fillStyle = n.c; g.fillText(n.t, 0, 0);
    g.restore();
  }
  for (const p of Array.isArray(h.plates) ? h.plates : []) { // health bars and other plain boxes: x y w h in shares of the screen
    g.save(); g.globalAlpha = p.a ?? 1; g.translate((p.x + p.w / 2) * w, (p.y + p.h / 2) * H); g.rotate(p.r || 0);
    g.fillStyle = p.c;
    if (Array.isArray(p.g)) {
      const a = ((p.gr || 0) * Math.PI) / 180, X = (Math.cos(a) * p.w * w) / 2, Y = (Math.sin(a) * p.h * H) / 2, q = g.createLinearGradient(-X, -Y, X, Y);
      p.g.forEach((v, i) => q.addColorStop(i / (p.g.length - 1), p.c + Math.round(v * 255).toString(16).padStart(2, "0")));
      g.fillStyle = q;
    }
    g.fillRect((-p.w / 2) * w, (-p.h / 2) * H, p.w * w, p.h * H); g.restore();
  }
  for (const t of Array.isArray(h.texts) ? h.texts : []) words(t.t, t.title ? TITLE : LABEL, Math.round(H * t.size), t.x * w, t.y * H, t.c || "#F6EEDC", H * t.size * 0.16, 1, t.a ?? 1);
  if (h.flash > 0.01) { g.globalAlpha = h.flash; g.fillStyle = h.flashColor || "#ffffff"; g.fillRect(0, 0, w, H); g.globalAlpha = 1; }
  if (h.bars > 0.01) {
    const b = H * 0.12 * h.bars;
    g.fillStyle = "#14121A"; g.fillRect(0, 0, w, b); g.fillRect(0, H - b, w, b);
    g.fillStyle = "#E2B04A"; g.fillRect(0, b - 6, w, 1.6); g.fillRect(0, H - b + 5, w, 1.6);
  }
  if (h.name && h.write > 0) {
    words(h.name, TITLE, Math.round(H * 0.18), w * 0.06, H * 0.8, "#FBF8F0", H * 0.022, h.write, h.nameAlpha ?? 1);
    if (h.sub) words(h.sub, LABEL, Math.round(H * 0.05), w * 0.065, H * 0.625, h.color || "#A6E6FF", H * 0.012, h.write, h.nameAlpha ?? 1);
  }
  return over;
}
window.shot = (type, q) => overlay(film.frames[window.last]).toDataURL(type || "image/jpeg", q || 0.92);
window.sheet = (cells, columns) => {
  const [w, h] = size, rows = Math.ceil(cells.length / columns), out = document.createElement("canvas");
  out.width = w * columns; out.height = h * rows;
  const g = out.getContext("2d");
  cells.forEach((cell, i) => {
    window.draw(cell.frame, cell.cam);
    const x = (i % columns) * w, y = Math.floor(i / columns) * h;
    g.drawImage(overlay(film.frames[cell.frame]), x, y);
    if (cell.label) { g.font = "600 17px sans-serif"; g.fillStyle = "rgba(20,18,26,.72)"; g.fillRect(x + 8, y + 8, g.measureText(cell.label).width + 16, 26); g.fillStyle = "#F6EEDC"; g.fillText(cell.label, x + 16, y + 27); }
  });
  return out.toDataURL("image/jpeg", 0.92);
};
