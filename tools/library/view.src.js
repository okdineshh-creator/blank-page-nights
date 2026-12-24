// Draws a scene written by tools/library/play.luau: the summon show, its light and its screen text.
// Not Roblox itself, but close enough to judge shape, colour, camera and motion.
import * as THREE from "three";
import { EffectComposer } from "three/examples/jsm/postprocessing/EffectComposer.js";
import { RenderPass } from "three/examples/jsm/postprocessing/RenderPass.js";
import { UnrealBloomPass } from "three/examples/jsm/postprocessing/UnrealBloomPass.js";
import { ShaderPass } from "three/examples/jsm/postprocessing/ShaderPass.js";
import { OutputPass } from "three/examples/jsm/postprocessing/OutputPass.js";

// Roblox lamps shine at full strength out to about 70% of their range and only then fall to nothing.
// The strength is matched to a picture of the game in Studio.
const LAMP = Number(new URLSearchParams(location.search).get("lamp") || 2.5);
THREE.ShaderChunk.lights_pars_begin = THREE.ShaderChunk.lights_pars_begin.replace(
  /float getDistanceAttenuation\([^)]*\) \{[\s\S]*?\n\}/,
  "float getDistanceAttenuation( const in float lightDistance, const in float cutoffDistance, const in float decayExponent ) {\n\treturn clamp( cutoffDistance * cutoffDistance / max( lightDistance * lightDistance, 0.01 ) - 1.0, 0.0, 1.0 );\n}",
);

const canvas = document.createElement("canvas");
const renderer = new THREE.WebGLRenderer({ canvas, antialias: true, preserveDrawingBuffer: true });
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFSoftShadowMap;
renderer.toneMapping = THREE.NoToneMapping;
const page = document.createElement("canvas"), pen = page.getContext("2d");
document.body.appendChild(page);

function flatGeo(points, tris) {
  const g = new THREE.BufferGeometry();
  g.setAttribute("position", new THREE.Float32BufferAttribute(tris.map((i) => points[i]).flat(), 3));
  g.computeVertexNormals();
  return g;
}
const h = 0.5;
const wedge = flatGeo([[-h, -h, -h], [h, -h, -h], [h, -h, h], [-h, -h, h], [-h, h, h], [h, h, h]], [0, 1, 2, 0, 2, 3, 3, 2, 5, 3, 5, 4, 0, 4, 5, 0, 5, 1, 0, 3, 4, 1, 5, 2]);
const corner = flatGeo([[-h, -h, -h], [h, -h, -h], [h, -h, h], [-h, -h, h], [h, h, -h]], [0, 1, 2, 0, 2, 3, 0, 4, 1, 1, 4, 2, 0, 3, 4, 3, 2, 4]);
const GEO = {
  box: new THREE.BoxGeometry(1, 1, 1), ball: new THREE.SphereGeometry(0.5, 20, 14), cyl: new THREE.CylinderGeometry(0.5, 0.5, 1, 20),
  wedge, corner, cone: new THREE.ConeGeometry(1, 1, 18).translate(0, 0.5, 0),
};
const rings = new Map();
function ringGeo(inner, arc) {
  const i = Math.round(inner * 100) / 100, a = Math.round(arc), key = i + ":" + a;
  if (!rings.has(key)) {
    const g = new THREE.RingGeometry(Math.max(i, 0.0001), 1, 48, 1, Math.PI / 2 - (a * Math.PI) / 360, (a * Math.PI) / 180);
    g.rotateX(-Math.PI / 2);
    rings.set(key, g);
  }
  return rings.get(key);
}

const LOOK = {
  smooth: [0.62, 0], metal: [0.34, 0.45], foil: [0.25, 0.7], cloth: [0.95, 0], wood: [0.8, 0], stone: [0.92, 0], sand: [1, 0], ice: [0.15, 0.05], glass: [0.08, 0.05],
};
const FRESNEL = {
  vertexShader: "varying vec3 vN; varying vec3 vV; void main(){ vec4 p = modelViewMatrix * vec4(position,1.0); vN = normalize(normalMatrix*normal); vV = normalize(-p.xyz); gl_Position = projectionMatrix*p; }",
  fragmentShader: "uniform vec3 c; uniform float a; varying vec3 vN; varying vec3 vV; void main(){ float f = pow(1.0-abs(dot(normalize(vN),normalize(vV))),2.2); gl_FragColor = vec4(c*(0.6+f*1.6), (0.10+f*0.95)*a); }",
};
const mats = new Map();
function material(name, color, alpha) {
  const key = name + color + alpha.toFixed(2);
  if (mats.has(key)) return mats.get(key);
  const c = new THREE.Color(color), see = alpha < 0.999;
  let m;
  if (name === "neon" || name === "flat") {
    if (name === "neon") c.multiplyScalar(1.55);
    m = new THREE.MeshBasicMaterial({ color: c, transparent: see, opacity: alpha, depthWrite: alpha > 0.6, side: name === "flat" ? THREE.DoubleSide : THREE.FrontSide });
  } else if (name === "field") {
    m = new THREE.ShaderMaterial({ ...FRESNEL, uniforms: { c: { value: c }, a: { value: alpha } }, transparent: true, depthWrite: false, side: THREE.DoubleSide });
  } else {
    const l = LOOK[name] || LOOK.smooth;
    m = new THREE.MeshStandardMaterial({ color: c, roughness: l[0], metalness: l[1], transparent: see, opacity: alpha, depthWrite: alpha > 0.6 });
  }
  if (mats.size > 6000) mats.clear();
  mats.set(key, m);
  return m;
}

const scene = new THREE.Scene(), back = new THREE.Color("#000000");
scene.background = back;
const camera = new THREE.PerspectiveCamera(50, 1, 0.1, 3000);
const hemi = new THREE.HemisphereLight(0xffffff, 0x888888, 1), sun = new THREE.DirectionalLight(0xffffff, 2);
sun.castShadow = true;
sun.shadow.mapSize.set(1024, 1024);
sun.shadow.bias = -0.0008;
sun.shadow.normalBias = 0.06;
sun.position.set(-30, 64, -52);
const sc = sun.shadow.camera;
sc.left = sc.bottom = -26; sc.right = sc.top = 26; sc.near = 1; sc.far = 160;
sc.updateProjectionMatrix();
scene.add(hemi, sun, sun.target);
const set = new THREE.Group(), movers = new THREE.Group(), fx = new THREE.Group();
scene.add(set, movers, fx);

let composer, bloom, grade, data, meshes = [], sets = [];
const GRADE = {
  uniforms: { tDiffuse: { value: null }, contrast: { value: 0 }, sat: { value: 0 }, tint: { value: new THREE.Color("#fff") }, flash: { value: new THREE.Vector4(0, 0, 0, 0) } },
  vertexShader: "varying vec2 vUv; void main(){ vUv=uv; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0); }",
  fragmentShader: `uniform sampler2D tDiffuse; uniform float contrast; uniform float sat; uniform vec3 tint; uniform vec4 flash; varying vec2 vUv;
    void main(){ vec3 c=clamp(texture2D(tDiffuse,vUv).rgb,0.0,1.0); c=mix(vec3(dot(c,vec3(0.299,0.587,0.114))),c,1.0+sat); c=(c-0.5)*(1.0+contrast)+0.5; c*=tint; gl_FragColor=vec4(mix(c,flash.rgb,flash.a),1.0); }`,
};

const M = new THREE.Matrix4(), S = new THREE.Matrix4();
const matrix = (c, o) => M.set(c[o + 3], c[o + 4], c[o + 5], c[o], c[o + 6], c[o + 7], c[o + 8], c[o + 1], c[o + 9], c[o + 10], c[o + 11], c[o + 2], 0, 0, 0, 1);
function place(mesh, c, o, sx, sy, sz) {
  const thin = v => Math.max(v, 0.01); // a part in Roblox is never thinner; a size of 0 would turn the whole picture black
  mesh.matrix.multiplyMatrices(matrix(c, o), S.makeScale(thin(sx), thin(sy), thin(sz)));
  mesh.matrixAutoUpdate = false;
  mesh.matrixWorldNeedsUpdate = true;
}

// one coat of paint of a rigid set piece, as a few instanced meshes
function coat(shapes, look, casts) {
  const node = new THREE.Group(), lots = new Map(), tmp = new THREE.Mesh();
  shapes.forEach((s, i) => {
    const [color, mat] = look[i], key = s.k + "|" + mat + "|" + (s.a ?? 1);
    if (!lots.has(key)) lots.set(key, []);
    lots.get(key).push([s, color, mat]);
  });
  for (const list of lots.values()) {
    const [s0, , m0] = list[0], a = s0.a ?? 1, mat = material(m0 === "field" ? "smooth" : m0, "#ffffff", a).clone();
    if (m0 === "neon") mat.color.setRGB(1.55, 1.55, 1.55); else mat.color.set("#ffffff");
    const mesh = new THREE.InstancedMesh(GEO[s0.k], mat, list.length);
    list.forEach(([s, color], i) => { place(tmp, s.p, 0, ...s.s); mesh.setMatrixAt(i, tmp.matrix); mesh.setColorAt(i, new THREE.Color(color)); });
    mesh.castShadow = casts && m0 !== "neon" && a > 0.5;
    mesh.receiveShadow = m0 !== "neon";
    mesh.frustumCulled = false;
    node.add(mesh);
  }
  node.matrixAutoUpdate = false;
  node.visible = false;
  return node;
}

window.load = async (d) => {
  data = d;
  const [w, hh] = d.size;
  page.width = w; page.height = hh;
  renderer.setPixelRatio(1);
  renderer.setSize(w, hh);
  camera.aspect = w / hh;
  composer = new EffectComposer(renderer, new THREE.WebGLRenderTarget(w, hh, { type: THREE.HalfFloatType, samples: 4 }));
  composer.addPass(new RenderPass(scene, camera));
  bloom = new UnrealBloomPass(new THREE.Vector2(w / 2, hh / 2), 0.5, 0.5, 1.0);
  composer.addPass(bloom);
  composer.addPass(new OutputPass());
  grade = new ShaderPass(GRADE);
  composer.addPass(grade);
  sets = d.groups.map((g, i) => {
    const coats = { "": coat(g.shapes, g.shapes.map((s) => [s.c, s.m || "smooth"]), i >= d.rings) };
    if (!Array.isArray(g.themes)) for (const [name, look] of Object.entries(g.themes || {})) coats[name] = coat(g.shapes, look, i >= d.rings);
    Object.values(coats).forEach((n) => set.add(n));
    return coats;
  });
  meshes = d.shapes.map((s) => {
    const mesh = new THREE.Mesh(GEO[s.k], material(s.m || "smooth", s.c, s.a ?? 1));
    mesh.userData = s;
    mesh.castShadow = s.m !== "neon" && s.m !== "field" && (s.a ?? 1) > 0.5;
    mesh.receiveShadow = s.m !== "neon";
    mesh.frustumCulled = false;
    movers.add(mesh);
    return mesh;
  });
  await Promise.all(["40px Title", "40px Label", "40px Body"].map((f) => document.fonts.load(f)));
};

const list = (x) => (Array.isArray(x) ? x : []);
function drawFx(items) {
  fx.clear();
  const lights = [];
  for (const f of list(items)) {
    let mesh;
    if (f.k === "ring") { mesh = new THREE.Mesh(ringGeo(f.i, f.arc || 360), material("flat", f.c, f.a)); place(mesh, f.p, 0, f.r, 1, f.r); }
    else if (f.k === "light") { lights.push(f); continue; }
    else { mesh = new THREE.Mesh(GEO[f.k], material(f.m || "neon", f.c, f.a)); place(mesh, f.p, 0, ...f.s); mesh.castShadow = !["neon", "flat", "field"].includes(f.m) && f.a > 0.6; }
    mesh.frustumCulled = false;
    fx.add(mesh);
  }
  // always the same number of lights, or every change would rebuild the shaders
  for (let i = 0; i < 8; i++) {
    const f = lights[i], l = new THREE.PointLight(f ? f.c : "#000", f ? f.power * LAMP * Math.PI : 0, f ? f.r : 1);
    if (f) l.position.set(...f.p);
    fx.add(l);
  }
}

const FONT = { title: "Title", label: "Label", body: "Body" };
const rgba = (hex, a) => { const n = parseInt(hex.slice(1), 16); return `rgba(${n >> 16},${(n >> 8) & 255},${n & 255},${a})`; };
function drawText(items, k) {
  for (const o of list(items)) {
    pen.save();
    pen.translate(o.x * k, o.y * k);
    pen.rotate(((o.rot || 0) * Math.PI) / 180);
    if (o.k === "box") {
      const w = o.w * k, hh = o.h * k;
      let fill = rgba(o.c, o.a);
      if (o.fade) {
        const across = o.fade === "left" || o.fade === "right" || o.fade === "both";
        const g = across ? pen.createLinearGradient(-w / 2, 0, w / 2, 0) : pen.createLinearGradient(0, -hh / 2, 0, hh / 2);
        const stops = { left: [0, 1], up: [0, 1], right: [1, 0], down: [1, 0], both: [0, 1, 0] }[o.fade];
        stops.forEach((s, i) => g.addColorStop(i / (stops.length - 1), rgba(o.c, o.a * s)));
        fill = g;
      }
      if (o.a > 0) { pen.fillStyle = fill; pen.fillRect(-w / 2, -hh / 2, w, hh); }
      if (o.line && o.lw) { pen.strokeStyle = rgba(o.line, o.la ?? 1); pen.lineWidth = o.lw * k; pen.strokeRect(-w / 2, -hh / 2, w, hh); }
    } else {
      pen.globalAlpha = o.a;
      pen.font = `${o.size * k}px ${FONT[o.font] || "Label"}`;
      pen.textBaseline = "middle";
      pen.textAlign = o.align < 0 ? "left" : o.align > 0 ? "right" : "center";
      pen.lineJoin = "round";
      let lines = [o.s];
      if (o.wrap) {
        lines = [""];
        for (const word of o.s.split(" ")) {
          const next = (lines[lines.length - 1] + " " + word).trim();
          if (pen.measureText(next).width > o.wrap * k) lines.push(word); else lines[lines.length - 1] = next;
        }
      }
      lines.forEach((s, i) => {
        const y = (i - (lines.length - 1) / 2) * o.size * k * 1.1 + o.size * k * 0.04;
        if (o.line && o.lw) { pen.strokeStyle = o.line; pen.lineWidth = o.lw * k * 2; pen.strokeText(s, 0, y); }
        pen.fillStyle = o.c;
        pen.fillText(s, 0, y);
      });
    }
    pen.restore();
  }
}

window.draw = (index) => {
  const frame = data.frames[index];
  sets.forEach((coats) => Object.values(coats).forEach((n) => { n.visible = false; }));
  for (const [i, cf, paint] of list(frame.g)) {
    const node = sets[i][paint || ""] || sets[i][""];
    node.visible = true;
    node.matrix.copy(matrix(cf, 0));
    node.matrixWorldNeedsUpdate = true;
  }
  const hidden = new Set(list(frame.hide));
  meshes.forEach((mesh, i) => { mesh.visible = !hidden.has(i); if (mesh.visible) place(mesh, frame.m, i * 12, ...mesh.userData.s); });
  for (const [i, c, a] of list(frame.col)) { const b = meshes[i].userData; meshes[i].material = material(b.m || "smooth", c || b.c, a ?? b.a ?? 1); }
  if (!list(frame.col).length) meshes.forEach((mesh) => { const b = mesh.userData; mesh.material = material(b.m || "smooth", b.c, b.a ?? 1); });
  drawFx(frame.fx);
  const e = frame.env, u = grade.uniforms;
  back.set(e.back);
  hemi.color.set(e.ambient); hemi.groundColor.set(e.ambient).multiplyScalar(0.8); hemi.intensity = 3;
  sun.color.set(e.sun); sun.intensity = e.sunPower * 1.1;
  bloom.strength = e.bloom;
  u.contrast.value = e.contrast; u.sat.value = e.saturation; u.tint.value.set(e.tint).convertLinearToSRGB();
  const f = list(frame.flash);
  if (f.length) { const c = new THREE.Color(f[0]).convertLinearToSRGB(); u.flash.value.set(c.r, c.g, c.b, f[1]); } else u.flash.value.set(0, 0, 0, 0);
  const c = frame.cam;
  camera.fov = c.f;
  camera.position.set(...c.p);
  camera.up.set(0, 1, 0);
  camera.lookAt(...c.l);
  if (c.roll) camera.rotateZ((c.roll * Math.PI) / 180);
  camera.updateProjectionMatrix();
  composer.render();
  pen.drawImage(canvas, 0, 0);
  if (data.words !== false) drawText(frame.ui, frame.uik);
};
window.shot = (q) => page.toDataURL("image/jpeg", q || 0.92);
window.sheet = (cells, columns) => {
  const [w, hh] = data.size, out = document.createElement("canvas"), g = out.getContext("2d");
  out.width = w * columns; out.height = hh * Math.ceil(cells.length / columns);
  cells.forEach((cell, i) => {
    window.draw(cell.frame);
    const x = (i % columns) * w, y = Math.floor(i / columns) * hh;
    g.drawImage(page, x, y);
    if (cell.label) { g.font = "600 15px sans-serif"; g.fillStyle = "rgba(20,18,26,.72)"; g.fillRect(x + 6, y + 6, g.measureText(cell.label).width + 14, 23); g.fillStyle = "#F6EEDC"; g.fillText(cell.label, x + 13, y + 23); }
  });
  return out.toDataURL("image/jpeg", 0.92);
};
window.ready = true;
