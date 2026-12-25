// Films the game's own parts inside a finished area. This file is glued behind tools/world/view.src.js, so it has the
// same sky, light and houses. Rebuild both: tools/view/film.sh build
const FG = {
  box: GEO[0], ball: new THREE.SphereGeometry(0.5, 24, 16), cyl: new THREE.CylinderGeometry(0.5, 0.5, 1, 24), wedge: GEO[3], corner: GEO[4],
  cone: new THREE.ConeGeometry(1, 1, 24).translate(0, 0.5, 0),
};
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
// the surfaces of the houses on parts that move: the pattern sits still on the part, whatever its size
const NAMES = { stone: "slate", cloth: "fabric", steel: "metal", ball: "smooth" }; // what Controllers/Painter makes of the words of the kit
function surface(name, options) {
  const base = matOf(NAMES[name] || name, 1);
  const m = new THREE.MeshStandardMaterial({ roughness: base.roughness, metalness: base.metalness, envMapIntensity: base.envMapIntensity, ...options });
  m.onBeforeCompile = (s) => {
    base.onBeforeCompile(s);
    s.vertexShader = s.vertexShader.replaceAll("instanceMatrix[3].xyz", "sc").replaceAll("instanceMatrix", "modelMatrix");
  };
  m.customProgramCacheKey = () => "live " + name;
  return m;
}
const mats = new Map();
function material(name, color, alpha) {
  const key = name + color + alpha.toFixed(2);
  let m = mats.get(key);
  if (m) return m;
  const c = new THREE.Color(color);
  if (name === "neon" || name === "flat") {
    if (name === "neon") c.copy(neon("#" + c.getHexString())); // the game darkens what glows (Paint.glow), because Roblox draws it so much brighter
    m = new THREE.MeshBasicMaterial({ color: c, transparent: alpha < 0.999, opacity: alpha, depthWrite: alpha > 0.6, side: name === "flat" ? THREE.DoubleSide : THREE.FrontSide });
  } else if (name === "field") {
    m = new THREE.ShaderMaterial({ ...FRESNEL, uniforms: { c: { value: c }, a: { value: alpha } }, transparent: true, depthWrite: false, side: THREE.FrontSide });
  } else {
    m = surface(name, { color: sq(color, KEEPS[NAMES[name] || name]), transparent: alpha < 0.999, opacity: alpha, depthWrite: alpha > 0.6 }); // as dark as the material makes it in Studio
  }
  if (mats.size > 6000) mats.clear();
  mats.set(key, m);
  return m;
}
// painted paper: its colours run from top to bottom and no light changes them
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
  front.userData.sheet = true;
  return front;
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
        const e = m.elements; // the columns already hold the sizes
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
}
// Roblox lamps shine at full strength out to about 70% of their range and only then fall to nothing
THREE.ShaderChunk.lights_pars_begin = THREE.ShaderChunk.lights_pars_begin.replace(
  /float getDistanceAttenuation\([^)]*\) \{[\s\S]*?\n\}/,
  "float getDistanceAttenuation( const in float lightDistance, const in float cutoffDistance, const in float decayExponent ) {\n\treturn clamp( cutoffDistance * cutoffDistance / max( lightDistance * lightDistance, 0.01 ) - 1.0, 0.0, 1.0 );\n}",
);
const live = new THREE.Group(), glows = new THREE.Group();
scene.add(live, glows);
for (let i = 0; i < 4; i++) glows.add(new THREE.PointLight(0xffffff, 0, 10, 1.4));

const maskMat = new THREE.MeshBasicMaterial({ color: 0xffffff }), blackMat = new THREE.MeshBasicMaterial({ color: 0x000000 });
const INK = {
  uniforms: { tDiffuse: { value: null }, tMask: { value: null }, px: { value: new THREE.Vector2() }, k: { value: [new THREE.Vector3(), new THREE.Vector3(), new THREE.Vector3()] }, t: { value: [new THREE.Color(1, 1, 1), new THREE.Color(1, 1, 1), new THREE.Color(1, 1, 1)] } },
  vertexShader: FINISH.vertexShader,
  // the ink outline, then Roblox's colour correction on the finished picture
  fragmentShader: `uniform sampler2D tDiffuse, tMask; uniform vec2 px; uniform vec3 k[3]; uniform vec3 t[3]; varying vec2 vUv;
    void main(){ vec3 o=texture2D(tDiffuse,vUv).rgb; float me=texture2D(tMask,vUv).r, m=0.0;
      for(int i=0;i<12;i++){ float a=float(i)*0.5236; m=max(m,texture2D(tMask,vUv+vec2(cos(a),sin(a))*px*1.7).r); }
      o=mix(o,vec3(0.078,0.07,0.1),clamp(m-me,0.0,1.0)*0.9);
      for(int i=0;i<3;i++){ o=(o-0.5)*(1.0+k[i].y)+0.5+k[i].x; float l=dot(o,vec3(0.3,0.59,0.11)); o=clamp(mix(vec3(l),o,1.0+k[i].z)*t[i],0.0,1.0); }
      gl_FragColor=vec4(o,1.0); }`,
};
let ink, mask;
window.loadFilm = (d) => {
  window.load(d.world);
  setSize(d.size[0], d.size[1]);
  window.setEnv(d.world.env);
  film = d;
  mask = new THREE.WebGLRenderTarget(size[0], size[1], { samples: 4 });
  ink = new ShaderPass(INK);
  composer.addPass(ink);
  lamps.visible = false;
  sun.shadow.mapSize.set(2048, 2048);
  return document.fonts.load("600 40px 'Grenze Gotisch'").then(() => document.fonts.load("600 40px Oswald")).then(() => true);
};
let film;
function put(mesh, p, sx, sy, sz) {
  M.set(p[3], p[4], p[5], p[0], p[6], p[7], p[8], p[1], p[9], p[10], p[11], p[2], 0, 0, 0, 1);
  mesh.matrix.multiplyMatrices(M, S.makeScale(sx, sy, sz));
  mesh.matrixAutoUpdate = false;
  mesh.matrixWorldNeedsUpdate = true;
}
window.draw = (index, cam) => {
  window.last = index;
  const f = film.frames[index], c = cam || f.cam;
  live.children.forEach((m) => { if (m.userData.sheet) { m.geometry.dispose(); m.material.dispose(); } });
  live.clear();
  swallow(f.gone);
  let light = 0;
  const soft = []; // particles and ribbons, drawn together from back to front
  for (const x of Array.isArray(f.fx) ? f.fx : []) {
    if (x.k === "par" || x.k === "rib") { soft.push(x); continue; }
    if (x.k === "light") {
      const g = glows.children[light++];
      if (g) { g.color.set(x.c); g.intensity = x.power * 1.06 * Math.PI; g.distance = x.r; g.position.set(...x.p); }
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
  for (let i = light; i < glows.children.length; i++) glows.children[i].intensity = 0;
  camera.fov = c.f || 70;
  camera.position.set(...c.p);
  camera.up.set(0, 1, 0);
  camera.lookAt(...c.l);
  if (c.roll) camera.rotateZ((c.roll * Math.PI) / 180);
  camera.updateProjectionMatrix();
  camera.updateMatrixWorld();
  pour(soft);
  sky.position.copy(camera.position);
  const at = film.focus || [0, 0, 0], r = film.shadow || 90;
  sun.target.position.set(...at); sun.position.set(...at).addScaledVector(sun.userData.d, 500); sun.target.updateMatrixWorld();
  const s = sun.shadow.camera; s.left = s.bottom = -r; s.right = s.top = r; s.near = 1; s.far = 1200; s.updateProjectionMatrix();
  // the outline mask: everything solid in black first, then the outlined models in white where nothing covers them
  const fog = scene.fog, seen = sky.visible;
  sky.visible = false; scene.fog = null; cloud.visible = false;
  renderer.shadowMap.autoUpdate = false; renderer.shadowMap.needsUpdate = false;
  renderer.setRenderTarget(mask); renderer.setClearColor(0x000000, 1); renderer.clear();
  renderer.autoClear = false;
  live.children.forEach((m) => { m.visible = !m.userData.o && m.material.depthWrite; });
  scene.overrideMaterial = blackMat; renderer.render(scene, camera);
  world.visible = false;
  live.children.forEach((m) => { m.visible = !!m.userData.o; });
  scene.overrideMaterial = maskMat; renderer.render(scene, camera);
  renderer.autoClear = true;
  renderer.setRenderTarget(null);
  renderer.shadowMap.autoUpdate = true; renderer.shadowMap.needsUpdate = true;
  scene.overrideMaterial = null; world.visible = true; sky.visible = seen; scene.fog = fog; cloud.visible = soft.length > 0;
  live.children.forEach((m) => { m.visible = true; });
  const u = ink.uniforms, gs = Array.isArray(f.grades) ? f.grades : [];
  u.tMask.value = mask.texture; u.px.value.set(1 / size[0], 1 / size[1]);
  for (let i = 0; i < 3; i++) { const g = gs[i] || { b: 0, c: 0, s: 0, t: "#ffffff" }; u.k.value[i].set(g.b, g.c, g.s); u.t.value[i].set(g.t).convertLinearToSRGB(); }
  // the sun for the last step of the world's own picture, as window.shoot sets it
  const to = new THREE.Vector3(); camera.getWorldDirection(to);
  const d = sun.userData.d, spot = d.clone().multiplyScalar(4000).add(camera.position).project(camera), v = finish.uniforms, tan = Math.tan((camera.fov * Math.PI) / 360);
  v.rays.value = Math.min(Math.max(d.y * 10, 0), 1) * Math.max(d.dot(to), 0) * sun.userData.rays * 0.05;
  v.at.value.set(spot.x * 0.5 + 0.5, spot.y * 0.5 + 0.5); v.look.value.set(tan * camera.aspect, tan, 0, 0); v.sunView.value.copy(d).transformDirection(camera.matrixWorldInverse);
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
