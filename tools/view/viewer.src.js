// Draws a scene made by tools/lune/look.luau. Not Roblox itself, but close enough to judge shape, colour and motion.
import * as THREE from "three";
import { EffectComposer } from "three/examples/jsm/postprocessing/EffectComposer.js";
import { RenderPass } from "three/examples/jsm/postprocessing/RenderPass.js";
import { UnrealBloomPass } from "three/examples/jsm/postprocessing/UnrealBloomPass.js";
import { ShaderPass } from "three/examples/jsm/postprocessing/ShaderPass.js";
import { OutputPass } from "three/examples/jsm/postprocessing/OutputPass.js";

const canvas = document.createElement("canvas");
document.body.appendChild(canvas);
const renderer = new THREE.WebGLRenderer({ canvas, antialias: true, preserveDrawingBuffer: true });
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFSoftShadowMap;
renderer.toneMapping = THREE.NoToneMapping;

// ───── unit shapes, same orientation as Roblox parts ─────
function wedge() {
  // tall side at +z, slope faces up and toward -z
  const g = new THREE.BufferGeometry();
  const a = [-0.5, -0.5, -0.5], b = [0.5, -0.5, -0.5], c = [0.5, -0.5, 0.5], d = [-0.5, -0.5, 0.5], e = [-0.5, 0.5, 0.5], f = [0.5, 0.5, 0.5];
  const tris = [a, b, c, a, c, d, d, c, f, d, f, e, a, e, f, a, f, b, a, d, e, b, f, c];
  g.setAttribute("position", new THREE.Float32BufferAttribute(tris.flat(), 3));
  g.computeVertexNormals();
  return g;
}
function corner() {
  // tall corner at +x -z (as Roblox draws CornerWedgePart)
  const g = new THREE.BufferGeometry();
  const a = [-0.5, -0.5, -0.5], b = [0.5, -0.5, -0.5], c = [0.5, -0.5, 0.5], d = [-0.5, -0.5, 0.5], t = [0.5, 0.5, -0.5];
  const tris = [a, b, c, a, c, d, a, t, b, b, t, c, a, d, t, d, c, t];
  g.setAttribute("position", new THREE.Float32BufferAttribute(tris.flat(), 3));
  g.computeVertexNormals();
  return g;
}
const GEO = {
  box: new THREE.BoxGeometry(1, 1, 1),
  ball: new THREE.SphereGeometry(0.5, 28, 20),
  cyl: new THREE.CylinderGeometry(0.5, 0.5, 1, 28),
  wedge: wedge(),
  corner: corner(),
  cone: new THREE.ConeGeometry(1, 1, 24).translate(0, 0.5, 0),
};
const ringCache = new Map();
function ringGeo(inner, arc) {
  const i = Math.round(inner * 100) / 100, a = Math.round(arc);
  const key = i + ":" + a;
  if (!ringCache.has(key)) {
    // lies flat, arc centred on -z
    const g = new THREE.RingGeometry(Math.max(i, 0.0001), 1, 64, 1, Math.PI / 2 - (a * Math.PI) / 360, (a * Math.PI) / 180);
    g.rotateX(-Math.PI / 2);
    ringCache.set(key, g);
  }
  return ringCache.get(key);
}

// ───── materials ─────
const LOOK = {
  smooth: { roughness: 0.62, metalness: 0 }, metal: { roughness: 0.34, metalness: 0.45 }, foil: { roughness: 0.25, metalness: 0.7 },
  cloth: { roughness: 0.95, metalness: 0 }, wood: { roughness: 0.8, metalness: 0 }, stone: { roughness: 0.92, metalness: 0 },
  sand: { roughness: 1, metalness: 0 }, ice: { roughness: 0.15, metalness: 0.05 }, glass: { roughness: 0.08, metalness: 0.05 },
};
const matCache = new Map();
const FRESNEL = {
  vertexShader: "varying vec3 vN; varying vec3 vV; void main(){ vec4 p = modelViewMatrix * vec4(position,1.0); vN = normalize(normalMatrix*normal); vV = normalize(-p.xyz); gl_Position = projectionMatrix*p; }",
  fragmentShader: "uniform vec3 c; uniform float a; varying vec3 vN; varying vec3 vV; void main(){ float f = pow(1.0-abs(dot(normalize(vN),normalize(vV))),2.2); gl_FragColor = vec4(c*(0.6+f*1.6), (0.10+f*0.95)*a); }",
};
// A scene the game built itself (painted) has the colours of its parts, and those are corrected for Roblox: neon is darker,
// because Roblox draws it brighter, and cloth, stone and metal are lighter, because they swallow light. See Looks/Areas/Paint.luau.
// This turns them back into what a player sees
const KEEPS = { cloth: 0.165, fabric: 0.165, stone: 0.6, slate: 0.6, metal: 0.6, steel: 0.6, wood: 0.78, sand: 0.74, leather: 0.77, limestone: 0.83, basalt: 0.36, rock: 0.36, rust: 0.25, granite: 0.195, marble: 0.6, snow: 0.72, glacier: 0.79, mud: 0.26, concrete: 0.66, lava: 0.09 };
const lit = (v) => { const l = 13.286 * v ** 4 * Math.SQRT1_2; return (0.3 * l * l + 0.4 * l) / (0.3 * l * l + 0.38 * l + 0.12); };
function seen(name, c) {
  if (name === "neon") {
    const s = c.getRGB({}, THREE.SRGBColorSpace);
    return c.setRGB(lit(s.r), lit(s.g), lit(s.b), THREE.SRGBColorSpace);
  }
  return c.multiplyScalar(KEEPS[name] ?? 1);
}
let painted = false;
function material(name, color, alpha) {
  const key = name + color + alpha.toFixed(2) + painted;
  if (matCache.has(key)) return matCache.get(key);
  const c = new THREE.Color(color);
  if (painted) seen(name, c);
  let m;
  if (name === "neon" || name === "flat") {
    const v = c.clone();
    if (name === "neon") v.multiplyScalar(1.55);
    m = new THREE.MeshBasicMaterial({ color: v, transparent: alpha < 0.999, opacity: alpha, depthWrite: alpha > 0.6, side: name === "flat" ? THREE.DoubleSide : THREE.FrontSide, fog: name !== "neon" });
  } else if (name === "field") {
    m = new THREE.ShaderMaterial({ ...FRESNEL, uniforms: { c: { value: c }, a: { value: alpha } }, transparent: true, depthWrite: false, side: THREE.DoubleSide });
  } else {
    const l = LOOK[name] || LOOK.smooth;
    m = new THREE.MeshStandardMaterial({ color: c, roughness: l.roughness, metalness: l.metalness, transparent: alpha < 0.999, opacity: alpha, depthWrite: alpha > 0.6 });
  }
  if (matCache.size > 4000) matCache.clear();
  matCache.set(key, m);
  return m;
}

const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(50, 1, 0.1, 6000);
const hemi = new THREE.HemisphereLight(0xffffff, 0x888888, 1);
const sun = new THREE.DirectionalLight(0xffffff, 2);
sun.castShadow = true;
sun.shadow.mapSize.set(2048, 2048);
sun.shadow.bias = -0.0006;
sun.shadow.normalBias = 0.04;
scene.add(hemi, sun, sun.target);
const statics = new THREE.Group(), movers = new THREE.Group(), fx = new THREE.Group(), envGroup = new THREE.Group();
scene.add(statics, movers, fx, envGroup);

let composer, bloom, outline, skyMat, base = {}, size = [0, 0], data, meshes = [], maskTarget;
const maskMat = new THREE.MeshBasicMaterial({ color: 0xffffff });
const OUTLINE = {
  uniforms: { tDiffuse: { value: null }, tMask: { value: null }, px: { value: new THREE.Vector2() }, col: { value: new THREE.Color("#14121A") }, on: { value: 1 }, imp: { value: 0 } },
  vertexShader: "varying vec2 vUv; void main(){ vUv=uv; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0); }",
  fragmentShader: `uniform sampler2D tDiffuse; uniform sampler2D tMask; uniform vec2 px; uniform vec3 col; uniform float on; uniform float imp; varying vec2 vUv;
    void main(){ vec4 c=texture2D(tDiffuse,vUv); float me=texture2D(tMask,vUv).r; float m=0.0;
      for(int i=0;i<12;i++){ float a=float(i)*0.5236; m=max(m,texture2D(tMask,vUv+vec2(cos(a),sin(a))*px*2.2).r); }
      float e=clamp(m-me,0.0,1.0)*on; vec3 o=mix(c.rgb,col,e*0.92);
      if(imp>0.5){ float l=dot(o,vec3(0.3,0.59,0.11)); float k=smoothstep(0.16,0.2,l); if(imp>1.5) k=1.0-k; o=mix(vec3(0.02,0.015,0.03),vec3(1.0),k); }
      gl_FragColor=vec4(o,1.0); }`,
};

function setSize(w, h) {
  if (size[0] === w && size[1] === h) return;
  size = [w, h];
  renderer.setPixelRatio(1);
  renderer.setSize(w, h);
  camera.aspect = w / h;
  camera.updateProjectionMatrix();
  const rt = new THREE.WebGLRenderTarget(w, h, { type: THREE.HalfFloatType, samples: 4 });
  composer = new EffectComposer(renderer, rt);
  composer.addPass(new RenderPass(scene, camera));
  bloom = new UnrealBloomPass(new THREE.Vector2(w / 2, h / 2), 0.55, 0.5, 1.0);
  composer.addPass(bloom);
  outline = new ShaderPass(OUTLINE);
  composer.addPass(outline);
  composer.addPass(new OutputPass());
  maskTarget = new THREE.WebGLRenderTarget(w, h, { samples: 4 });
}

const M = new THREE.Matrix4(), S = new THREE.Matrix4();
function place(mesh, c, o, sx, sy, sz) {
  M.set(c[o + 3], c[o + 4], c[o + 5], c[o], c[o + 6], c[o + 7], c[o + 8], c[o + 1], c[o + 9], c[o + 10], c[o + 11], c[o + 2], 0, 0, 0, 1);
  S.makeScale(sx, sy, sz);
  mesh.matrix.multiplyMatrices(M, S);
  mesh.matrixAutoUpdate = false;
  mesh.matrixWorldNeedsUpdate = true;
}

function env(e) {
  envGroup.clear();
  const sky = e.sky || ["#5a4a7a", "#e9a46a", "#2a2230"];
  const g = new THREE.SphereGeometry(4000, 24, 16);
  const m = new THREE.ShaderMaterial({
    side: THREE.BackSide, depthWrite: false, fog: false,
    uniforms: { a: { value: new THREE.Color(sky[0]) }, b: { value: new THREE.Color(sky[1]) }, c: { value: new THREE.Color(sky[2]) }, k: { value: new THREE.Color(1, 1, 1) } },
    vertexShader: "varying vec3 p; void main(){ p=normalize(position); gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0); }",
    fragmentShader: "uniform vec3 a; uniform vec3 b; uniform vec3 c; uniform vec3 k; varying vec3 p; void main(){ float h=p.y; vec3 q = h>0.0 ? mix(b,a,pow(clamp(h*1.6,0.0,1.0),0.7)) : mix(b,c,clamp(-h*8.0,0.0,1.0)); gl_FragColor=vec4(q*k,1.0); }",
  });
  skyMat = m;
  envGroup.add(new THREE.Mesh(g, m));
  hemi.color.set(e.ambient || "#cfd4ff");
  hemi.groundColor.set(e.ground || "#8a7a90");
  hemi.intensity = e.ambientPower ?? 1.5;
  sun.color.set(e.sun || "#ffe2b8");
  sun.intensity = e.sunPower ?? 2.4;
  const d = e.sunDir || [0.45, 0.8, -0.5], r = e.shadow || 18, at = e.shadowAt || [0, 0, 0];
  sun.position.set(at[0] + d[0] * r * 3, at[1] + d[1] * r * 3, at[2] + d[2] * r * 3);
  sun.target.position.set(...at);
  const s = sun.shadow.camera;
  s.left = s.bottom = -r; s.right = s.top = r; s.near = 0.1; s.far = r * 8;
  s.updateProjectionMatrix();
  scene.fog = e.fog ? new THREE.Fog(e.fog[0], e.fog[1], e.fog[2]) : null;
  if (e.floor) {
    const f = new THREE.Mesh(new THREE.CylinderGeometry(e.floor.r, e.floor.r, 0.4, 64), new THREE.MeshStandardMaterial({ color: e.floor.color || "#d9c7a0", roughness: 0.95 }));
    f.position.y = -0.2;
    f.receiveShadow = true;
    envGroup.add(f);
  }
  bloom.strength = e.bloom ?? 0.55;
  base = { hemi: hemi.intensity, sun: sun.intensity, hemiColor: hemi.color.clone(), sunColor: sun.color.clone() };
}
// dim 0 to 1 darkens the world, tint colours it
function mood(f) {
  const dim = f.dim || 0, k = 1 - 0.8 * dim, t = new THREE.Color(f.tint || '#ffffff'), p = f.tintPower || 0;
  const mix = new THREE.Color(1, 1, 1).lerp(t, p);
  hemi.intensity = base.hemi * (1 - 0.68 * dim); sun.intensity = base.sun * k;
  hemi.color.copy(base.hemiColor).multiply(mix); sun.color.copy(base.sunColor).multiply(mix);
  skyMat.uniforms.k.value.copy(mix).multiplyScalar(k);
  outline.uniforms.imp.value = f.impact || 0;
}

window.load = (d) => {
  painted = d.painted === true;
  data = d;
  setSize(d.size[0], d.size[1]);
  env(d.env || {});
  statics.clear(); movers.clear(); fx.clear();
  meshes = [];
  // shapes that never change are merged by material so big worlds stay quick
  if (Array.isArray(d.world)) {
    const groups = new Map();
    for (const s of d.world) {
      const key = s.k + "|" + (s.m || "smooth") + "|" + (s.a ?? 1);
      if (!groups.has(key)) groups.set(key, []);
      groups.get(key).push(s);
    }
    for (const list of groups.values()) {
      const f = list[0], mat = material(f.m || "smooth", "#ffffff", f.a ?? 1).clone();
      if (f.m === "neon") mat.color.setRGB(1.55, 1.55, 1.55); else if (mat.color) mat.color.set("#ffffff");
      if (f.m === "field") { list.forEach((s) => { const x = new THREE.Mesh(GEO[s.k], material("field", s.c, s.a ?? 1)); place(x, s.p, 0, ...s.s); statics.add(x); }); continue; }
      const mesh = new THREE.InstancedMesh(GEO[f.k], mat, list.length);
      const tmp = new THREE.Mesh();
      list.forEach((s, i) => { place(tmp, s.p, 0, ...s.s); mesh.setMatrixAt(i, tmp.matrix); mesh.setColorAt(i, new THREE.Color(s.c)); });
      mesh.castShadow = f.m !== "neon" && (f.a ?? 1) > 0.5;
      mesh.receiveShadow = f.m !== "neon";
      mesh.frustumCulled = false;
      statics.add(mesh);
    }
    for (const l of Array.isArray(d.lights) ? d.lights : []) { const p = new THREE.PointLight(l.c, l.power * 7, l.r * 1.4, 1.4); p.position.set(...l.p); statics.add(p); }
  }
  for (const s of Array.isArray(d.shapes) ? d.shapes : []) {
    const mesh = new THREE.Mesh(GEO[s.k], material(s.m || "smooth", s.c, s.a ?? 1));
    mesh.userData = { s: s.s, outline: s.o !== 0 && (s.a ?? 1) > 0.6, base: s };
    mesh.castShadow = s.m !== "neon" && s.m !== "field" && (s.a ?? 1) > 0.5;
    mesh.receiveShadow = s.m !== "neon";
    mesh.frustumCulled = false;
    movers.add(mesh);
    meshes.push(mesh);
  }
};

function drawFx(list) {
  fx.clear();
  for (const f of Array.isArray(list) ? list : []) {
    let mesh;
    if (f.k === "rib" || f.k === "par") continue; // ribbons and particles are only drawn in front of a world, see film.add.js
    if (f.k === "ring") { mesh = new THREE.Mesh(ringGeo(f.i, f.arc || 360), material("flat", f.c, f.a)); place(mesh, f.p, 0, f.r, 1, f.r); }
    else if (f.k === "light") { mesh = new THREE.PointLight(f.c, f.power * 7, f.r * 1.4, 1.4); mesh.position.set(f.p[0], f.p[1], f.p[2]); }
    else { mesh = new THREE.Mesh(GEO[f.k], material(f.m || "neon", f.c, f.a)); place(mesh, f.p, 0, ...f.s); mesh.castShadow = f.m !== "neon" && f.m !== "flat" && f.m !== "field" && f.a > 0.6; }
    mesh.frustumCulled = false;
    fx.add(mesh);
  }
}

window.draw = (index, cam) => {
  window.last = index;
  const frame = data.frames[index];
  if (Array.isArray(frame.m) && frame.m.length) meshes.forEach((mesh, i) => place(mesh, frame.m, i * 12, ...mesh.userData.s));
  const hidden = new Set(Array.isArray(frame.hide) ? frame.hide : []);
  meshes.forEach((mesh, i) => { mesh.visible = !hidden.has(i); });
  if (window.dirty) meshes.forEach((m) => { const b = m.userData.base; m.material = material(b.m || "smooth", b.c, b.a ?? 1); });
  window.dirty = Array.isArray(frame.col) && frame.col.length > 0;
  if (window.dirty) for (const [i, c, a, m] of frame.col) { const b = meshes[i].userData.base; meshes[i].material = material(m || b.m || "smooth", c || b.c, a ?? b.a ?? 1); }
  drawFx(frame.fx);
  mood(frame);
  const c = cam || frame.cam || data.cam;
  camera.fov = c.f || 50;
  camera.position.set(...c.p);
  camera.up.set(0, 1, 0);
  camera.lookAt(...c.l);
  if (c.roll) camera.rotateZ((c.roll * Math.PI) / 180);
  camera.updateProjectionMatrix();
  // silhouette mask, like a Highlight outline
  const anyOutline = data.outline !== false && meshes.length > 0;
  if (anyOutline) {
    const keep = [statics.visible, fx.visible, envGroup.visible, scene.fog];
    statics.visible = fx.visible = envGroup.visible = false;
    const vis = meshes.map((m) => m.visible);
    meshes.forEach((m) => { if (!m.userData.outline) m.visible = false; });
    scene.overrideMaterial = maskMat;
    renderer.setRenderTarget(maskTarget);
    renderer.setClearColor(0x000000, 1);
    renderer.clear();
    renderer.shadowMap.autoUpdate = false;
    renderer.render(scene, camera);
    renderer.shadowMap.autoUpdate = true;
    renderer.shadowMap.needsUpdate = true;
    renderer.setRenderTarget(null);
    scene.overrideMaterial = null;
    meshes.forEach((m, i) => { m.visible = vis[i]; });
    [statics.visible, fx.visible, envGroup.visible, scene.fog] = keep;
  }
  outline.uniforms.tMask.value = maskTarget.texture;
  outline.uniforms.px.value.set(1 / size[0], 1 / size[1]);
  outline.uniforms.on.value = anyOutline ? 1 : 0;
  composer.render();
};
const over = document.createElement("canvas");
function overlay(frame) {
  const h = frame.hud;
  if (!h) return canvas;
  const [w, H] = size, g = over.getContext("2d");
  if (over.width !== w || over.height !== H) { over.width = w; over.height = H; }
  g.globalAlpha = 1;
  g.drawImage(canvas, 0, 0);
  if (h.flash > 0.01) { g.globalAlpha = h.flash; g.fillStyle = h.flashColor || "#ffffff"; g.fillRect(0, 0, w, H); g.globalAlpha = 1; }
  if (h.bars > 0.01) { g.fillStyle = "#0b0a10"; const b = H * 0.105 * h.bars; g.fillRect(0, 0, w, b); g.fillRect(0, H - b, w, b); }
  if (h.name && h.write > 0) {
    const px = Math.round(H * 0.15);
    g.save(); g.translate(w * 0.055, H * 0.8); g.rotate(-0.045);
    g.font = "italic 900 " + px + "px 'DejaVu Sans', sans-serif";
    const tw = g.measureText(h.name).width;
    g.beginPath(); g.rect(-px, -px * 1.4, px + (tw + px * 0.4) * Math.min(1, h.write), px * 2.2); g.clip();
    g.globalAlpha = h.nameAlpha ?? 1;
    g.lineJoin = "round"; g.lineWidth = px * 0.2; g.strokeStyle = "#14121A"; g.strokeText(h.name, 0, 0);
    g.fillStyle = "#FBF8F0"; g.fillText(h.name, 0, 0);
    if (h.sub) { g.font = "700 " + Math.round(px * 0.3) + "px 'DejaVu Sans', sans-serif"; g.lineWidth = px * 0.09; g.strokeText(h.sub, px * 0.06, px * 0.46); g.fillStyle = h.color || "#7FE0FF"; g.fillText(h.sub, px * 0.06, px * 0.46); }
    g.restore();
  }
  for (const n of Array.isArray(h.numbers) ? h.numbers : []) {
    const px = Math.round(H * n.size);
    g.save(); g.globalAlpha = n.a; g.translate(n.x * w, n.y * H); g.rotate(n.r || 0);
    g.font = "italic 900 " + px + "px 'DejaVu Sans', sans-serif"; g.textAlign = "center";
    g.lineJoin = "round"; g.lineWidth = px * 0.22; g.strokeStyle = "#14121A"; g.strokeText(n.t, 0, 0); g.fillStyle = n.c; g.fillText(n.t, 0, 0);
    g.restore();
  }
  return over;
}
window.shot = (type, q) => overlay(data.frames[window.last]).toDataURL(type || "image/jpeg", q || 0.92);

// contact sheet: many cells on one picture
window.sheet = (cells, columns, label) => {
  const [w, h] = size, rows = Math.ceil(cells.length / columns), out = document.createElement("canvas");
  out.width = w * columns; out.height = h * rows;
  const g = out.getContext("2d");
  cells.forEach((cell, i) => {
    window.draw(cell.frame, cell.cam);
    const x = (i % columns) * w, y = Math.floor(i / columns) * h;
    g.drawImage(overlay(data.frames[cell.frame]), x, y);
    if (cell.label) { g.font = "600 17px sans-serif"; g.fillStyle = "rgba(20,18,26,.72)"; g.fillRect(x + 8, y + 8, g.measureText(cell.label).width + 16, 26); g.fillStyle = "#F6EEDC"; g.fillText(cell.label, x + 16, y + 27); }
  });
  return out.toDataURL("image/jpeg", 0.92);
};
window.ready = true;
