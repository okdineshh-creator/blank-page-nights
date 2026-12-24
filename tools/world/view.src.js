// Draws an area made by tools/world/look.luau. Not Roblox itself: shapes, places and colours are exact, light is close.
// Rebuild after a change: npx esbuild view.src.js --bundle --minify --outfile=view.js   (needs npm package three)
import * as THREE from "three";
import { EffectComposer } from "three/examples/jsm/postprocessing/EffectComposer.js";
import { RenderPass } from "three/examples/jsm/postprocessing/RenderPass.js";
import { UnrealBloomPass } from "three/examples/jsm/postprocessing/UnrealBloomPass.js";
import { ShaderPass } from "three/examples/jsm/postprocessing/ShaderPass.js";
import { OutputPass } from "three/examples/jsm/postprocessing/OutputPass.js";

// Roblox lamps shine at full strength out to about 70% of their range and only then fall to nothing. The strength is
// matched to a picture of the game in Studio.
const LAMP = 2.5;
THREE.ShaderChunk.lights_pars_begin = THREE.ShaderChunk.lights_pars_begin.replace(
  /float getDistanceAttenuation\([^)]*\) \{[\s\S]*?\n\}/,
  "float getDistanceAttenuation( const in float lightDistance, const in float cutoffDistance, const in float decayExponent ) {\n\treturn clamp( cutoffDistance * cutoffDistance / max( lightDistance * lightDistance, 0.01 ) - 1.0, 0.0, 1.0 );\n}",
);

const canvas = document.createElement("canvas");
document.body.appendChild(canvas);
const renderer = new THREE.WebGLRenderer({ canvas, antialias: false, preserveDrawingBuffer: true });
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFShadowMap;
renderer.toneMapping = THREE.NoToneMapping;

function tris(list) {
  const g = new THREE.BufferGeometry();
  g.setAttribute("position", new THREE.Float32BufferAttribute(list.flat(), 3));
  g.computeVertexNormals();
  return g;
}
function wedge() {
  const a = [-0.5, -0.5, -0.5], b = [0.5, -0.5, -0.5], c = [0.5, -0.5, 0.5], d = [-0.5, -0.5, 0.5], e = [-0.5, 0.5, 0.5], f = [0.5, 0.5, 0.5];
  return tris([a, b, c, a, c, d, d, c, f, d, f, e, a, e, f, a, f, b, a, d, e, b, f, c]);
}
function corner() {
  const a = [-0.5, -0.5, -0.5], b = [0.5, -0.5, -0.5], c = [0.5, -0.5, 0.5], d = [-0.5, -0.5, 0.5], t = [0.5, 0.5, -0.5];
  return tris([a, b, c, a, c, d, a, t, b, b, t, c, a, d, t, d, c, t]);
}
const GEO = [new THREE.BoxGeometry(1, 1, 1), new THREE.SphereGeometry(0.5, 20, 14), new THREE.CylinderGeometry(0.5, 0.5, 1, 20), wedge(), corner()];
const MATS = {
  smooth: { roughness: 0.75, metalness: 0, envMapIntensity: 0.25 }, metal: { roughness: 0.32, metalness: 0.55, envMapIntensity: 0.9 }, foil: { roughness: 0.22, metalness: 0.75, envMapIntensity: 1 },
  cloth: { roughness: 1, metalness: 0, envMapIntensity: 0.1 }, wood: { roughness: 0.85, metalness: 0, envMapIntensity: 0.15 }, stone: { roughness: 0.95, metalness: 0, envMapIntensity: 0.1 },
  sand: { roughness: 1, metalness: 0, envMapIntensity: 0.1 }, ice: { roughness: 0.18, metalness: 0.05, envMapIntensity: 0.9 }, glass: { roughness: 0.06, metalness: 0.1, envMapIntensity: 1 },
  gloss: { roughness: 0.08, metalness: 0.35, envMapIntensity: 1 },
};

const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(70, 1, 0.3, 9000);
const hemi = new THREE.HemisphereLight(0xffffff, 0x888888, 1);
const sun = new THREE.DirectionalLight(0xffffff, 2);
sun.castShadow = true;
sun.shadow.mapSize.set(4096, 4096);
sun.shadow.bias = -0.0004;
sun.shadow.normalBias = 0.12;
scene.add(hemi, sun, sun.target);
const world = new THREE.Group(), lamps = new THREE.Group();
scene.add(world, lamps);

const SKY = {
  side: THREE.BackSide, depthWrite: false, fog: false,
  uniforms: {
    top: { value: new THREE.Color() }, mid: { value: new THREE.Color() }, low: { value: new THREE.Color() }, under: { value: new THREE.Color() },
    sdir: { value: new THREE.Vector3(0, 1, 0) }, scol: { value: new THREE.Color() }, ssize: { value: 0.03 }, sglow: { value: 0.5 },
    stars: { value: 0 }, cloud: { value: new THREE.Color() }, cover: { value: 0 },
  },
  vertexShader: "varying vec3 p; void main(){ p=normalize(position); vec4 q=projectionMatrix*modelViewMatrix*vec4(position,1.0); gl_Position=q.xyww; }",
  fragmentShader: `uniform vec3 top,mid,low,under,sdir,scol,cloud; uniform float ssize,sglow,stars,cover; varying vec3 p;
    float h31(vec3 q){ q=fract(q*0.1031); q+=dot(q,q.yzx+33.33); return fract((q.x+q.y)*q.z); }
    float h21(vec2 q){ vec3 r=fract(vec3(q.xyx)*0.1031); r+=dot(r,r.yzx+33.33); return fract((r.x+r.y)*r.z); }
    float n2(vec2 q){ vec2 i=floor(q),f=fract(q); f=f*f*(3.0-2.0*f); return mix(mix(h21(i),h21(i+vec2(1,0)),f.x),mix(h21(i+vec2(0,1)),h21(i+vec2(1,1)),f.x),f.y); }
    float fbm(vec2 q){ float a=0.5,s=0.0; for(int i=0;i<5;i++){ s+=a*n2(q); q=q*2.03+17.1; a*=0.5; } return s; }
    void main(){ vec3 d=normalize(p); float h=d.y;
      vec3 k = h>0.0 ? mix(low, mix(mid,top,smoothstep(0.12,0.75,h)), smoothstep(0.0,0.24,h)) : mix(low,under,clamp(-h*6.0,0.0,1.0));
      float sd=max(dot(d,normalize(sdir)),0.0);
      k += scol*sglow*(pow(sd,8.0)*0.35+pow(sd,64.0)*0.5);
      if(stars>0.0 && h>0.0){ vec3 c=floor(d*190.0); float r=h31(c); vec3 o=fract(d*190.0)-0.5; float s=step(1.0-0.012*stars,r)*smoothstep(0.42,0.0,length(o))*smoothstep(0.05,0.35,h); k+=vec3(1.0,0.96,0.88)*s*(0.5+1.6*h31(c+7.0)); }
      if(cover>0.0 && h>0.015){ vec2 q=d.xz/(h+0.16)*1.25; float f=fbm(q+fbm(q*0.7)*0.8); float c=smoothstep(1.0-cover,1.0-cover+0.32,f)*smoothstep(0.015,0.16,h); float lit=smoothstep(0.2,0.8,fbm(q*1.7+3.0)); k=mix(k,cloud*(0.8+0.35*lit)+scol*pow(sd,6.0)*0.25,c*0.85); }
      float disc=smoothstep(cos(ssize),cos(ssize*0.93),sd); k=mix(k,scol*1.5,disc*step(0.0001,ssize));
      gl_FragColor=vec4(k,1.0); }`,
};
const skyMat = new THREE.ShaderMaterial(SKY);
const sky = new THREE.Mesh(new THREE.SphereGeometry(6000, 40, 24), skyMat);
sky.renderOrder = -10;
sky.frustumCulled = false;
scene.add(sky);
const pmrem = new THREE.PMREMGenerator(renderer);

let composer, bloom, size = [0, 0], data;
const FINISH = {
  uniforms: { tDiffuse: { value: null }, sat: { value: 1 }, con: { value: 1 }, tint: { value: new THREE.Color(1, 1, 1) } },
  vertexShader: "varying vec2 vUv; void main(){ vUv=uv; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0); }",
  fragmentShader: `uniform sampler2D tDiffuse; uniform float sat,con; uniform vec3 tint; varying vec2 vUv;
    void main(){ vec3 c=texture2D(tDiffuse,vUv).rgb*tint; float l=dot(c,vec3(0.3,0.59,0.11)); c=mix(vec3(l),c,sat); c=(c-0.18)*con+0.18; c=max(c,0.0);
      vec3 s=0.75+0.25*(1.0-exp(-(c-0.75)/0.25)); c=mix(c,s,step(0.75,c)); gl_FragColor=vec4(c,1.0); }`,
};
let finish;
function setSize(w, h) {
  if (size[0] === w && size[1] === h) return;
  size = [w, h];
  renderer.setPixelRatio(1);
  renderer.setSize(w, h);
  camera.aspect = w / h;
  const rt = new THREE.WebGLRenderTarget(w, h, { type: THREE.HalfFloatType, samples: 4 });
  composer = new EffectComposer(renderer, rt);
  composer.addPass(new RenderPass(scene, camera));
  bloom = new UnrealBloomPass(new THREE.Vector2(w / 2, h / 2), 0.5, 0.55, 0.98);
  composer.addPass(bloom);
  finish = new ShaderPass(FINISH);
  composer.addPass(finish);
  composer.addPass(new OutputPass());
}
const hex = (c) => new THREE.Color(c);

window.setEnv = (e) => {
  const u = skyMat.uniforms;
  u.top.value = hex(e.top); u.mid.value = hex(e.mid); u.low.value = hex(e.low); u.under.value = hex(e.under || e.low);
  u.sdir.value.set(...(e.sunDir || [0.4, 0.5, -0.5])); u.scol.value = hex(e.sun || "#ffe2b8"); u.ssize.value = e.sunSize ?? 0.035; u.sglow.value = e.glow ?? 0.6;
  u.stars.value = e.stars || 0; u.cloud.value = hex(e.cloud || "#ffffff"); u.cover.value = e.cover || 0;
  hemi.color = hex(e.ambient || "#cfd4ff"); hemi.groundColor = hex(e.bounce || e.ambient || "#8a7a90"); hemi.intensity = e.ambientPower ?? 1.5;
  sun.color = hex(e.light || e.sun || "#ffe2b8"); sun.intensity = e.sunPower ?? 2;
  const d = new THREE.Vector3(...(e.lightDir || e.sunDir || [0.4, 0.5, -0.5])).normalize();
  sun.userData.d = d;
  scene.fog = e.fog ? new THREE.FogExp2(hex(e.fog[0]), e.fog[1]) : null;
  bloom.strength = e.bloom ?? 0.45;
  finish.uniforms.sat.value = e.sat ?? 1; finish.uniforms.con.value = e.con ?? 1; finish.uniforms.tint.value = hex(e.tint || "#ffffff");
  // reflections come from the sky only, as in Roblox
  const s2 = new THREE.Scene(); const m2 = sky.clone(); m2.scale.setScalar(0.1); s2.add(m2);
  if (scene.environment) scene.environment.dispose();
  scene.environment = pmrem.fromScene(s2, 0, 0.1, 1000).texture;
  scene.environmentIntensity = 0.7;
};

const M = new THREE.Matrix4(), S = new THREE.Matrix4();
window.load = (d) => {
  data = d;
  setSize(d.size[0], d.size[1]);
  world.clear();
  const groups = new Map();
  for (const s of d.shapes) {
    const key = s[0] + "|" + s[1] + "|" + s[2] + "|" + s[4];
    if (!groups.has(key)) groups.set(key, []);
    groups.get(key).push(s);
  }
  const col = new THREE.Color();
  for (const list of groups.values()) {
    const [k, m, a, , shade] = list[0];
    let mat;
    if (m === "neon") mat = new THREE.MeshBasicMaterial({ color: new THREE.Color(1.35, 1.35, 1.35), transparent: a < 0.999, opacity: a, depthWrite: a > 0.6 });
    else mat = new THREE.MeshStandardMaterial({ ...(MATS[m] || MATS.smooth), transparent: a < 0.999, opacity: a, depthWrite: a > 0.6 });
    const mesh = new THREE.InstancedMesh(GEO[k], mat, list.length);
    list.forEach((s, i) => {
      M.set(s[11], s[12], s[13], s[8], s[14], s[15], s[16], s[9], s[17], s[18], s[19], s[10], 0, 0, 0, 1);
      S.makeScale(s[5], s[6], s[7]);
      mesh.setMatrixAt(i, M.multiply(S));
      mesh.setColorAt(i, col.set(s[3]));
    });
    mesh.castShadow = !!shade; mesh.receiveShadow = m !== "neon"; mesh.frustumCulled = false;
    world.add(mesh);
  }
  for (const t of d.signs || []) {
    const c = document.createElement("canvas"); const px = Math.min(60, 1400 / t.w); c.width = Math.max(8, t.w * px); c.height = Math.max(8, t.h * px);
    const g = c.getContext("2d"); let f = c.height * 0.74;
    const face = t.font === "title" ? "'Grenze Gotisch', 'UnifrakturCook', serif" : "Oswald, 'Arial Narrow', sans-serif";
    g.font = `600 ${f}px ${face}`; const wide = g.measureText(t.text).width; if (wide > c.width * 0.94) f *= (c.width * 0.94) / wide;
    g.font = `600 ${f}px ${face}`; g.fillStyle = t.c; g.textAlign = "center"; g.textBaseline = "middle"; g.fillText(t.text, c.width / 2, c.height * 0.52);
    const tex = new THREE.CanvasTexture(c); tex.colorSpace = THREE.SRGBColorSpace; tex.anisotropy = 4;
    const mesh = new THREE.Mesh(new THREE.PlaneGeometry(t.w, t.h).rotateY(Math.PI), new THREE.MeshBasicMaterial({ map: tex, transparent: true, depthWrite: false, polygonOffset: true, polygonOffsetFactor: -2 }));
    const p = t.p; mesh.matrix.set(p[3], p[4], p[5], p[0], p[6], p[7], p[8], p[1], p[9], p[10], p[11], p[2], 0, 0, 0, 1); mesh.matrixAutoUpdate = false;
    world.add(mesh);
  }
  window.setEnv(d.env);
};

const MAXL = 22;
for (let i = 0; i < MAXL; i++) lamps.add(new THREE.PointLight(0xffffff, 0, 10, 1.6));
window.shoot = (cam, q) => {
  camera.fov = cam.f || 70;
  camera.position.set(...cam.p);
  camera.up.set(0, 1, 0);
  camera.lookAt(...cam.l);
  camera.updateProjectionMatrix();
  camera.updateMatrixWorld();
  sky.position.copy(camera.position);
  // sun shadow box around what is looked at
  const r = cam.shadow || 230, look = new THREE.Vector3(...(cam.focus || cam.l)); look.y = 0;
  sun.target.position.copy(look); sun.position.copy(look).addScaledVector(sun.userData.d, 900); sun.target.updateMatrixWorld();
  const s = sun.shadow.camera; s.left = s.bottom = -r; s.right = s.top = r; s.near = 1; s.far = 2200; s.updateProjectionMatrix();
  // the lamps that matter most for this picture
  const dir = new THREE.Vector3(); camera.getWorldDirection(dir);
  const v = new THREE.Vector3();
  const near = (data.lights || []).map((l) => { v.set(l.p[0], l.p[1], l.p[2]).sub(camera.position); const dist = v.length(); const front = v.dot(dir) > -l.r ? 1 : 6; return [dist * front / (l.r * 0.5 + 10), l]; }).sort((a, b) => a[0] - b[0]);
  lamps.children.forEach((p, i) => {
    const l = near[i] && near[i][1];
    if (l) { p.color.set(l.c); p.intensity = l.power * LAMP; p.distance = l.r; p.position.set(...l.p); } else p.intensity = 0;
  });
  composer.render();
  return canvas.toDataURL("image/jpeg", q || 0.9);
};
window.ready = true;
