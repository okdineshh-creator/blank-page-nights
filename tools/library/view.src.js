// Draws a scene written by tools/library/play.luau: the summon show, its light and its screen text.
// Not Roblox itself, but close enough to judge shape, colour, camera and motion.
import * as THREE from "three";
import { EffectComposer } from "three/examples/jsm/postprocessing/EffectComposer.js";
import { RenderPass } from "three/examples/jsm/postprocessing/RenderPass.js";
import { UnrealBloomPass } from "three/examples/jsm/postprocessing/UnrealBloomPass.js";
import { ShaderPass } from "three/examples/jsm/postprocessing/ShaderPass.js";
import { OutputPass } from "three/examples/jsm/postprocessing/OutputPass.js";
import { Pass, FullScreenQuad } from "three/examples/jsm/postprocessing/Pass.js";

// Roblox lamps shine at full strength out to about 70% of their range and only then fall to nothing.
// The strength is matched to a picture of the game in Studio.
const LAMP = Number(new URLSearchParams(location.search).get("lamp") || 2.5);
// A scene with studio = true is drawn with the light Studio makes (the formulas of tools/world/view.src.js) and holds the
// colours the game really paints. Without it the picture is the plan
let STUDIO = false;
const raw = (c) => { const n = parseInt(c.slice(1), 16); return [(n >> 16) / 255, ((n >> 8) & 255) / 255, (n & 255) / 255]; };
const one = (v) => [v, v, v];
const KEEPS = {
  slate: one(0.7), cobble: [0.682, 0.609, 0.527], rock: one(0.357), brick: [0.631, 0.609, 0.609], planks: [0.682, 0.661, 0.622], shingle: [0.495, 0.498, 0.446], clay: one(0.357),
  grass: [0.411, 0.411, 0.381], leaf: [0.222, 0.208, 0.195], ground: one(0.198), mud: one(0.258), sand: one(0.737), plaster: one(0.737), limestone: [0.838, 0.832, 0.804], granite: one(0.195),
  marble: one(0.6), basalt: one(0.359), metal: one(0.6), rust: [0.381, 0.216, 0.14], fabric: [0.169, 0.165, 0.16], pavement: [0.305, 0.305, 0.314], lava: one(0.09), wood: one(0.785),
  concrete: one(0.661), pebble: one(0.661), snow: one(0.725), glacier: [0.772, 0.799, 0.799], leather: one(0.767), foil: one(0.6), sandstone: [0.455, 0.44, 0.431],
  blocks: [0.631, 0.609, 0.609], darkblocks: [0.631, 0.609, 0.609], // the pictures of the brick, drawn larger
};
const NAMES = { stone: "slate", cloth: "fabric", weave: "fabric", hide: "leather", steel: "metal", bark: "wood" };
function paintOf(color, mat) {
  if (!STUDIO) { const c = new THREE.Color(color); if (mat === "neon") c.multiplyScalar(1.55); return c; }
  const v = raw(color), k = KEEPS[NAMES[mat] || mat] || [1, 1, 1];
  return new THREE.Color().setRGB(...(mat === "neon" ? v.map((x) => 13.286 * x ** 4) : v.map((x, i) => x * x * k[i])));
}
THREE.ShaderChunk.lights_pars_begin = THREE.ShaderChunk.lights_pars_begin.replace(
  /float getDistanceAttenuation\([^)]*\) \{[\s\S]*?\n\}/,
  "float getDistanceAttenuation( const in float lightDistance, const in float cutoffDistance, const in float decayExponent ) {\n\tif ( decayExponent > 3.0 ) { float x = clamp( lightDistance, .71 * cutoffDistance, cutoffDistance ) - .71 * cutoffDistance, t = x / max( .29 * cutoffDistance, .0001 ); return ( 2. * t * t * t - 3. * t * t + 1. ) * 110. / ( 110. + x * x ); }\n\treturn clamp( cutoffDistance * cutoffDistance / max( lightDistance * lightDistance, 0.01 ) - 1.0, 0.0, 1.0 );\n}",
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

// ───────────── materials ─────────────
// drawn to look like the ones of Roblox. The patterns are the world viewer's (tools/world/view.src.js)
const NOISE = `
  float h21(vec2 p){ vec3 q=fract(vec3(p.xyx)*0.1031); q+=dot(q,q.yzx+33.33); return fract((q.x+q.y)*q.z); }
  vec2 h22(vec2 p){ vec3 q=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973)); q+=dot(q,q.yzx+33.33); return fract((q.xx+q.yz)*q.zy); }
  float vn(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h21(i),h21(i+vec2(1,0)),f.x),mix(h21(i+vec2(0,1)),h21(i+vec2(1,1)),f.x),f.y); }
  float fb(vec2 p){ return vn(p)*.5+vn(p*2.03+7.1)*.25+vn(p*4.1+3.7)*.15+vn(p*8.3+1.9)*.1; }
  vec3 vor(vec2 p){ vec2 i=floor(p),f=fract(p); float a=9.,b=9.; vec2 id=vec2(0.); for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){ vec2 g=vec2(x,y); vec2 o=h22(i+g)*.8+.1; float d=length(g+o-f); if(d<a){b=a;a=d;id=i+g;} else if(d<b) b=d; } return vec3(a,b-a,h21(id)); }
  float gap4(vec2 f,float x,float y){ return smoothstep(0.,x,f.x)*smoothstep(1.,1.-x,f.x)*smoothstep(0.,y,f.y)*smoothstep(1.,1.-y,f.y); }
  // brightness, height, glow
  vec3 pat(int m, vec2 u){
    if(m==1){ float a=fb(u*vec2(.5,.9)); float b=fb(u*vec2(.16,.34)+4.); float s=smoothstep(.46,.5,a)*.5+smoothstep(.58,.61,a)*.5; return vec3(.76+.22*a+.16*b+.07*s,a*.35+s*.16+vn(u*5.)*.06,0.); }
    if(m==2){ vec3 v=vor(u*.62); float g=smoothstep(.02,.2,v.y); return vec3(mix(.4,.8+.36*v.z,g)*(.88+.24*vn(u*5.)),g*.45*(1.-v.x*.7),0.); }
    if(m==3){ float a=fb(u*.24+vn(u*.1)*2.); float b=fb(u*1.1+3.); float s=smoothstep(.44,.5,a)*.6+smoothstep(.6,.64,a)*.4; return vec3(.66+.34*a+.2*b,a*.9+b*.32+s*.3,0.); }
    if(m==4){ vec2 q=u/vec2(2.,1.); q.x+=.5*mod(floor(q.y),2.); float g=gap4(fract(q),.06,.12); return vec3(mix(.62,.8+.34*h21(floor(q)),g)*(.92+.16*vn(u*4.)),g*.25,0.); }
    if(m==5){ float x=u.x/1.15; float i=floor(x); float g=gap4(vec2(fract(x),.5),.07,.01); float w=fb(vec2(u.x*3.+i*7.,u.y*.22+i*3.)); return vec3(mix(.38,.7+.22*h21(vec2(i,2.))+.36*w,g),g*.22+w*.12,0.); }
    if(m==6){ float r=floor(u.y/1.25),f=fract(u.y/1.25); float x=u.x/1.5+.5*mod(r,2.)+h21(vec2(r,3.))*.3; float e=gap4(vec2(fract(x),.5),.05,.01); float n=h21(vec2(floor(x),r)); return vec3((.72+.44*n)*mix(.5,1.,e)*mix(1.,.5,smoothstep(.76,1.,f)),(1.-f)*.42*e+n*.08,0.); }
    if(m==7){ float x=u.x/1.;float r=floor(u.y/1.7),f=fract(u.y/1.7); float g=2.*fract(x)-1.; float p=sqrt(max(0.,1.-g*g)); return vec3((.62+.42*p+.12*h21(vec2(floor(x),r)))*mix(1.,.62,smoothstep(.84,1.,f)),p*.4+(1.-f)*.2,0.); }
    if(m==8){ float n=vn(u*3.1)*.5+vn(u*8.)*.5; return vec3(.66+.42*n+.3*fb(u*.09)-.06,n*.35,0.); }
    if(m==9){ vec3 v=vor(u*1.5); return vec3(.56+.62*v.z-.22*v.x+.2*vn(u*.4),(1.-v.x)*.4,0.); }
    if(m==10){ float a=fb(u*.4); vec3 v=vor(u*1.3); float s=step(.78,v.z)*smoothstep(.36,.12,v.x); return vec3(.72+.42*a+.2*s,a*.4+s*.2,0.); }
    if(m==11){ float a=fb(u*.35); return vec3(.74+.44*a,a*.5,0.); }
    if(m==12){ return vec3(.92+.1*vn(u*7.)+.07*sin(u.x*1.1+fb(u*.3)*7.),.05*vn(u*7.),0.); }
    if(m==13){ float s=smoothstep(.5,.8,fb(vec2(u.x*.7,u.y*.12))); return vec3(.88+.18*fb(u*.8)-.12*s,fb(u*2.)*.06,0.); }
    if(m==14){ float a=fb(u*.55); float b=vn(u*vec2(.2,.9)+2.); float p=smoothstep(.72,.86,vn(u*2.4)); return vec3(.8+.24*a+.08*b-.12*p,a*.2-p*.12,0.); }
    if(m==15){ return vec3(.74+.3*vn(u*7.)+.22*vn(u*2.3),vn(u*7.)*.05,0.); }
    if(m==16){ float v=abs(sin(u.x*.32+fb(u*.35)*6.)); return vec3(.84+.18*smoothstep(0.,.3,v),0.,0.); }
    if(m==17){ float a=fb(u*1.2); return vec3(.7+.5*a-.2*step(.72,vn(u*5.)),a*.5,0.); }
    if(m==18){ float a=fb(u*.5); return vec3(.8+.07*vn(vec2(u.x*.6,u.y*13.))+.26*a-.16*smoothstep(.62,.7,vn(u*.9+5.)),a*.12,0.); }
    if(m==19){ float a=fb(u*.8); return vec3(.62+.72*a,a*.2,0.); }
    if(m==20){ return vec3(.94+.06*sin(u.x*19.)*sin(u.y*19.)-.1*fb(u*.5)+.05,0.,0.); }
    if(m==21){ vec2 q=u/3.1; q.x+=.5*mod(floor(q.y),2.); float g=gap4(fract(q),.05,.05); return vec3(mix(.5,.78+.26*h21(floor(q)),g)*(.86+.28*fb(u*.8)),g*.3+fb(u)*.15,0.); }
    if(m==22){ vec3 v=vor(u*.3+fb(u*.5)*.5); float g=smoothstep(.1,.0,v.y); return vec3(.6+.5*fb(u*.7),smoothstep(0.,.2,v.y)*.7,g); }
    if(m==23){ return vec3(.7+.46*fb(vec2(u.x*2.4,u.y*.2)),fb(vec2(u.x*2.4,u.y*.2))*.16,0.); }
    if(m==24){ return vec3(.88+.2*fb(u*.5),fb(u*1.4)*.08,0.); }
    if(m==25){ vec3 v=vor(u*1.4); return vec3(mix(.5,.76+.4*v.z,smoothstep(.02,.2,v.y)),(1.-v.x)*.3,0.); }
    if(m==26){ return vec3(.95+.08*fb(u*.35),fb(u*.5)*.35,0.); }
    if(m==27){ float a=fb(u*.3+fb(u*.6)); return vec3(.82+.3*a,a*.5,0.); }
    return vec3(1.,0.,0.);
  }
  vec3 bump(vec3 N, vec3 P, float h){ vec3 dx=dFdx(P), dy=dFdy(P); float hx=dFdx(h), hy=dFdy(h); vec3 r1=cross(dy,N), r2=cross(N,dx); float det=dot(dx,r1); vec3 g=sign(det)*(hx*r1+hy*r2); return normalize(abs(det)*N-g); }
`;
// name -> pattern number, roughness, metalness, strength of reflections
const LOOK = {
  smooth: [0, 0.75, 0, 0.25], slate: [1, 0.92, 0, 0.12], cobble: [2, 0.92, 0, 0.12], rock: [3, 0.95, 0, 0.1], brick: [4, 0.95, 0, 0.1], planks: [5, 0.85, 0, 0.12],
  shingle: [6, 0.8, 0, 0.18], clay: [7, 0.85, 0, 0.12], grass: [8, 1, 0, 0.05], leaf: [9, 1, 0, 0.05], ground: [10, 1, 0, 0.05], mud: [11, 0.8, 0, 0.15], sand: [12, 1, 0, 0.08],
  plaster: [13, 0.95, 0, 0.1], limestone: [14, 0.92, 0, 0.12], granite: [15, 0.6, 0, 0.25], marble: [16, 0.35, 0, 0.4], basalt: [17, 0.9, 0, 0.12], metal: [18, 0.46, 0.4, 0.45],
  rust: [19, 0.8, 0.35, 0.35], fabric: [20, 1, 0, 0.08], pavement: [21, 0.9, 0, 0.12], lava: [22, 0.9, 0, 0.1], wood: [23, 0.85, 0, 0.12], concrete: [24, 0.95, 0, 0.1],
  pebble: [25, 0.9, 0, 0.1], snow: [26, 0.9, 0, 0.12], glacier: [27, 0.3, 0.05, 0.6], cloth: [20, 1, 0, 0.08], stone: [14, 0.95, 0, 0.1], leather: [15, 0.8, 0, 0.12],
  foil: [18, 0.22, 0.75, 1], ice: [27, 0.18, 0.05, 0.9], glass: [0, 0.06, 0.1, 1], gloss: [0, 0.08, 0.35, 1],
};
// gives a material its pattern. It lies on the part itself, in studs, so big parts show more of it
function pattern(mat, name) {
  const n = (LOOK[name] || LOOK.smooth)[0];
  if (!n) return mat;
  mat.onBeforeCompile = (s) => {
    s.vertexShader = s.vertexShader.replace("#include <common>", "#include <common>\nvarying vec3 vOP; varying vec3 vON; varying float vSeed;")
      .replace("#include <begin_vertex>", `#include <begin_vertex>
        #ifdef USE_INSTANCING
          mat4 own=instanceMatrix;
        #else
          mat4 own=modelMatrix;
        #endif
        vec3 sc=vec3(length(own[0].xyz),length(own[1].xyz),length(own[2].xyz)); vOP=position*sc; vON=normalize(normal/sc);
        #ifdef USE_INSTANCING
          vSeed=fract(dot(own[3].xyz,vec3(.137,.371,.213)));
        #else
          vSeed=fract(dot(sc,vec3(.37,.71,.53)));
        #endif`);
    s.fragmentShader = s.fragmentShader.replace("#include <common>", "#include <common>\nvarying vec3 vOP; varying vec3 vON; varying float vSeed;\nvec3 PAT; " + NOISE)
      .replace("#include <color_fragment>", `#include <color_fragment>
        vec3 oN=normalize(vON); vec2 uv0;
        if(abs(oN.y)>.96) uv0=vOP.xz; else { vec3 t=normalize(cross(vec3(0.,1.,0.),oN)); uv0=vec2(dot(vOP,t),dot(vOP,cross(oN,t))); }
        uv0+=vec2(vSeed*41.,${name === "planks" || name === "wood" ? "vSeed*17." : "0."});
        PAT=pat(${n},uv0); float fw=max(length(dFdx(uv0)),length(dFdy(uv0))); float fade=clamp(1.25-fw*.55,0.,1.);
        PAT.x=mix(.97,PAT.x,fade*.92+.08); PAT.y*=fade; diffuseColor.rgb*=PAT.x;`)
      .replace("#include <normal_fragment_maps>", "#include <normal_fragment_maps>\n normal=bump(normal,-vViewPosition,PAT.y);")
      .replace("#include <emissivemap_fragment>", "#include <emissivemap_fragment>\n totalEmissiveRadiance+=vec3(1.9,.55,.08)*PAT.z;");
  };
  mat.customProgramCacheKey = () => "pattern" + name;
  return mat;
}
const FRESNEL = {
  vertexShader: "varying vec3 vN; varying vec3 vV; void main(){ vec4 p = modelViewMatrix * vec4(position,1.0); vN = normalize(normalMatrix*normal); vV = normalize(-p.xyz); gl_Position = projectionMatrix*p; }",
  fragmentShader: "uniform vec3 c; uniform float a; varying vec3 vN; varying vec3 vV; void main(){ float f = pow(1.0-abs(dot(normalize(vN),normalize(vV))),2.2); gl_FragColor = vec4(c*(0.6+f*1.6), (0.10+f*0.95)*a); }",
};
const mats = new Map();
function material(name, color, alpha) {
  const key = name + color + alpha.toFixed(2);
  if (mats.has(key)) return mats.get(key);
  const c = paintOf(color, name), see = alpha < 0.999;
  let m;
  if (name === "neon" || name === "flat") {
    m = new THREE.MeshBasicMaterial({ color: c, transparent: see, opacity: alpha, depthWrite: alpha > 0.6, side: name === "flat" ? THREE.DoubleSide : THREE.FrontSide });
  } else if (name === "field") {
    m = new THREE.ShaderMaterial({ ...FRESNEL, uniforms: { c: { value: c }, a: { value: alpha } }, transparent: true, depthWrite: false, side: THREE.DoubleSide });
  } else {
    const l = LOOK[name] || LOOK.smooth;
    m = pattern(new THREE.MeshStandardMaterial({ color: c, roughness: l[1], metalness: l[2], transparent: see, opacity: alpha, depthWrite: alpha > 0.6 }), name);
  }
  if (mats.size > 6000) mats.clear();
  mats.set(key, m);
  return m;
}

const scene = new THREE.Scene(), back = new THREE.Color("#000000");
scene.background = back;
scene.fog = new THREE.Fog(back, 1e5, 1e5);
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

// ───────── ribbons and particles, all in one sorted cloud (the same as in previews/beasts/tool/stage.add.js) ─────────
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
  uniforms: { map: { value: atlas }, light: { value: new THREE.Color(1, 1, 1) }, fogc: { value: new THREE.Color() }, fogd: { value: new THREE.Vector2(1e5, 1e5) } },
  vertexShader: "attribute vec4 tint; attribute vec3 how; varying vec4 vT; varying vec2 vU; varying vec3 vH; varying float vD; void main(){ vT=tint; vU=uv; vH=how; vec4 p=viewMatrix*vec4(position,1.0); vD=-p.z; gl_Position=projectionMatrix*p; }",
  // how: glow (1 adds light), brightness, how much the world lights it
  fragmentShader: `uniform sampler2D map; uniform vec3 light,fogc; uniform vec2 fogd; varying vec4 vT; varying vec2 vU; varying vec3 vH; varying float vD;
    void main(){ vec4 t=texture2D(map,vU); float a=t.a*vT.a; if(a<0.004) discard; vec3 c=vT.rgb*(t.rgb*1.275)*mix(vec3(vH.y),light,vH.z);
      float f=smoothstep(fogd.x,fogd.y,vD); c=mix(c,fogc,f*(1.0-vH.x)); gl_FragColor=vec4(c*a,a*(1.0-vH.x)); }`,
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
  const lin = (r, g, b) => { if (STUDIO) return [r * r, g * g, b * b]; c.setRGB(r, g, b, THREE.SRGBColorSpace); return [c.r, c.g, c.b]; };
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
  cloudMat.uniforms.light.value.copy(hemi.color).multiplyScalar(hemi.intensity * 0.32).add(sun.color.clone().multiplyScalar(sun.intensity * 0.16)); // Studio: all of the ambient light and half of the sun
  cloudMat.uniforms.fogc.value.copy(scene.fog.color); cloudMat.uniforms.fogd.value.set(scene.fog.near, scene.fog.far);
}
scene.add(cloud);

let composer, bloom, grade, data, meshes = [], sets = [];
const GRADE = {
  uniforms: { tDiffuse: { value: null }, contrast: { value: 0 }, sat: { value: 0 }, tint: { value: new THREE.Color("#fff") }, flash: { value: new THREE.Vector4(0, 0, 0, 0) } },
  vertexShader: "varying vec2 vUv; void main(){ vUv=uv; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0); }",
  fragmentShader: `uniform sampler2D tDiffuse; uniform float contrast; uniform float sat; uniform vec3 tint; uniform vec4 flash; varying vec2 vUv;
    void main(){ vec3 c=clamp(texture2D(tDiffuse,vUv).rgb,0.0,1.0); c=mix(vec3(dot(c,vec3(0.299,0.587,0.114))),c,1.0+sat); c=(c-0.5)*(1.0+contrast)+0.5; c*=tint; gl_FragColor=vec4(mix(c,flash.rgb,flash.a),1.0); }`,
};

// what is brighter than the threshold is spread over four sizes and added, then one curve makes the picture out of the light
const QUAD = "varying vec2 vUv; void main(){ vUv=uv; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0); }";
const NINE = "const vec2 T[9]=vec2[9](vec2(0.),vec2(.7,.7),vec2(-.7,.7),vec2(.7,-.7),vec2(-.7,-.7),vec2(1.,0.),vec2(-1.,0.),vec2(0.,1.),vec2(0.,-1.));";
class Glow extends Pass {
  constructor(w, h) {
    super();
    this.rt = [1, 2, 3, 4].map((n) => new THREE.WebGLRenderTarget(Math.max(1, w >> n), Math.max(1, h >> n), { type: THREE.HalfFloatType }));
    const make = (code, extra) => new FullScreenQuad(new THREE.ShaderMaterial({ uniforms: { tDiffuse: { value: null }, px: { value: new THREE.Vector2() }, ...extra }, vertexShader: QUAD, fragmentShader: `uniform sampler2D tDiffuse; uniform vec2 px; varying vec2 vUv; ${NINE} ${code}` }));
    this.take = make("uniform float power,limit; void main(){ vec3 c=vec3(0.); for(int i=0;i<9;i++) c+=min(texture2D(tDiffuse,vUv+T[i]*px).rgb,4.); c/=9.; float m=max(c.r,max(c.g,c.b)); gl_FragColor=vec4(c*max(m-limit,0.)/(m+.001)*power,1.); }", { power: { value: 0 }, limit: { value: 1 } });
    this.down = make("void main(){ vec3 c=vec3(0.); for(int i=0;i<9;i++) c+=texture2D(tDiffuse,vUv+T[i]*px).rgb; gl_FragColor=vec4(c/9.,1.); }");
    this.up = make("uniform float part; void main(){ vec3 c=vec3(0.); for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++) c+=texture2D(tDiffuse,vUv+vec2(x,y)*2.*px).rgb*(x==0?2.:1.)*(y==0?2.:1.); gl_FragColor=vec4(c/16.*part,1.); }", { part: { value: 1 } });
    Object.assign(this.up.material, { blending: THREE.AdditiveBlending, depthTest: false, depthWrite: false, transparent: true });
    this.steps = Math.min(3 + Math.max(-1, Math.log2(Math.sqrt((w * h) / 2073600)) + Math.log2(26 / 7)), 5.999);
  }
  draw(r, quad, from, to, clear) {
    quad.material.uniforms.tDiffuse.value = from; quad.material.uniforms.px.value.set(1 / to.width, 1 / to.height);
    r.setRenderTarget(to); const auto = r.autoClear; r.autoClear = clear; quad.render(r); r.autoClear = auto;
  }
  render(r, write, read) {
    const { rt } = this, n = Math.min(4, Math.floor(this.steps));
    this.draw(r, this.take, read.texture, rt[0], true);
    for (let i = 1; i < n; i++) this.draw(r, this.down, rt[i - 1].texture, rt[i], true);
    for (let i = n - 2; i >= 0; i--) { this.up.material.uniforms.part.value = i === n - 2 ? Math.min(1, this.steps - n) : 1; this.draw(r, this.up, rt[i + 1].texture, rt[i], false); }
    finish.uniforms.tGlow.value = rt[0].texture;
    this.needsSwap = false;
  }
}
const FINISH = {
  uniforms: { tDiffuse: { value: null }, tGlow: { value: null }, contrast: { value: 0 }, sat: { value: 0 }, tint: { value: new THREE.Vector3(1, 1, 1) }, flash: { value: new THREE.Vector4(0, 0, 0, 0) } },
  vertexShader: QUAD,
  fragmentShader: `uniform sampler2D tDiffuse,tGlow; uniform float contrast,sat; uniform vec3 tint; uniform vec4 flash; varying vec2 vUv;
    void main(){ vec3 c=min(texture2D(tDiffuse,vUv).rgb,4.)+texture2D(tGlow,vUv).rgb; vec3 y=c*(.3*c+.4)/(c*(.3*c+.38)+.12);
      y=(y-.5)*(1.+contrast)+.5; float l=dot(y,vec3(.34,.55,.11)); y=clamp((l+(y-l)*(1.+sat))*tint,0.,1.); gl_FragColor=vec4(mix(y,flash.rgb,flash.a),1.); }`,
};
let finish;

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
    const [s0, , m0] = list[0], a = s0.a ?? 1, mat = pattern(material(m0 === "field" ? "smooth" : m0, "#ffffff", a).clone(), m0);
    mat.color.setRGB(1, 1, 1);
    const mesh = new THREE.InstancedMesh(GEO[s0.k], mat, list.length);
    list.forEach(([s, color], i) => { place(tmp, s.p, 0, ...s.s); mesh.setMatrixAt(i, tmp.matrix); mesh.setColorAt(i, paintOf(color, m0)); });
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
  STUDIO = d.studio === true;
  const [w, hh] = d.size;
  page.width = w; page.height = hh;
  renderer.setPixelRatio(1);
  renderer.setSize(w, hh);
  camera.aspect = w / hh;
  composer = new EffectComposer(renderer, new THREE.WebGLRenderTarget(w, hh, { type: THREE.HalfFloatType, samples: 4 }));
  composer.addPass(new RenderPass(scene, camera));
  if (STUDIO) {
    bloom = new Glow(w, hh);
    composer.addPass(bloom);
    grade = finish = new ShaderPass(FINISH);
  } else {
    bloom = new UnrealBloomPass(new THREE.Vector2(w / 2, hh / 2), 0.5, 0.5, 1.0);
    composer.addPass(bloom);
    composer.addPass(new OutputPass());
    grade = new ShaderPass(GRADE);
  }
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
  await Promise.all(["600 40px Title", "500 40px Label", "600 40px Label", "500 40px Body"].map((f) => document.fonts.load(f)));
};

const list = (x) => (Array.isArray(x) ? x : []);
function drawFx(items) {
  fx.clear();
  const lights = [], soft = [];
  for (const f of list(items)) {
    let mesh;
    if (f.k === "rib" || f.k === "par") { soft.push(f); continue; }
    if (f.k === "ring") { mesh = new THREE.Mesh(ringGeo(f.i, f.arc || 360), material("flat", f.c, f.a)); place(mesh, f.p, 0, f.r, 1, f.r); }
    else if (f.k === "light") { lights.push(f); continue; }
    else { mesh = new THREE.Mesh(GEO[f.k], material(f.m || "neon", f.c, f.a)); place(mesh, f.p, 0, ...f.s); mesh.castShadow = !["neon", "flat", "field"].includes(f.m) && f.a > 0.6; }
    mesh.frustumCulled = false;
    fx.add(mesh);
  }
  // always the same number of lights, or every change would rebuild the shaders
  for (let i = 0; i < 8; i++) {
    const f = lights[i], l = new THREE.PointLight(f ? f.c : "#000", f ? f.power * (STUDIO ? 1.06 : LAMP) * Math.PI : 0, f ? f.r : 1, STUDIO ? 4 : 2);
    if (f && STUDIO) l.color.setRGB(...raw(f.c).map((v) => v * v));
    if (f) l.position.set(...f.p);
    fx.add(l);
  }
  return soft;
}

const FONT = { title: "Title", label: "Label", number: "Label", body: "Body" }, WEIGHT = { title: 600, label: 500, number: 600, body: 500 };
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
      const path = (out) => { pen.beginPath(); pen.roundRect(-w / 2 - out, -hh / 2 - out, w + out * 2, hh + out * 2, o.r ? Math.min(o.r * k + out, (Math.min(w, hh) + out * 2) / 2) : 0); };
      if (o.a > 0) { pen.fillStyle = fill; path(0); pen.fill(); }
      // Roblox draws an outline around the box, not on its edge
      if (o.line && o.lw) { pen.strokeStyle = rgba(o.line, o.la ?? 1); pen.lineWidth = o.lw * k; path((o.lw * k) / 2); pen.stroke(); }
    } else {
      pen.globalAlpha = o.a;
      pen.font = `${WEIGHT[o.font] || 500} ${o.size * k}px ${FONT[o.font] || "Label"}`;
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
        const y = (i - (lines.length - 1) / 2) * o.size * k * 1.2;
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
  const soft = drawFx(frame.fx);
  const e = frame.env, u = grade.uniforms;
  back.set(e.back);
  scene.fog.color.copy(back); scene.fog.near = e.near || 1e5; scene.fog.far = e.far || 1e5;
  hemi.color.set(e.ambient); hemi.groundColor.set(e.ambient).multiplyScalar(0.8); hemi.intensity = 3;
  sun.color.set(e.sun); sun.intensity = e.sunPower * 1.1;
  if (STUDIO) {
    // Brightness, ColorShift_Top, Ambient, FogColor and the wall behind it all, as the game sets them
    const g = e.studio, top = raw(g.top).map((v) => v * v), mean = (top[0] + top[1] + top[2]) / 3, base = 0.75 * 0.75;
    sun.color.setRGB(...top.map((v) => Math.max(0, 0.9 * g.brightness * (base + (v - mean) * base * Math.sqrt(3))))); sun.intensity = Math.PI;
    hemi.color.setRGB(...raw(g.ambient).map((v) => v * v)); hemi.groundColor.copy(hemi.color); hemi.intensity = Math.PI;
    back.copy(paintOf(g.wall, "neon")); scene.fog.color.setRGB(...raw(g.fog).map((v) => v * v));
    bloom.take.material.uniforms.power.value = g.bloom; bloom.take.material.uniforms.limit.value = g.from;
    u.tint.value.set(...raw(e.tint));
  } else { bloom.strength = e.bloom; u.tint.value.set(e.tint).convertLinearToSRGB(); }
  u.contrast.value = e.contrast; u.sat.value = e.saturation;
  const f = list(frame.flash);
  if (f.length) { const c = new THREE.Color(f[0]).convertLinearToSRGB(); u.flash.value.set(c.r, c.g, c.b, f[1]); } else u.flash.value.set(0, 0, 0, 0);
  const c = frame.cam;
  camera.fov = c.f;
  camera.position.set(...c.p);
  camera.up.set(0, 1, 0);
  camera.lookAt(...c.l);
  if (c.roll) camera.rotateZ((c.roll * Math.PI) / 180);
  camera.updateProjectionMatrix();
  camera.updateMatrixWorld();
  pour(soft);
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
