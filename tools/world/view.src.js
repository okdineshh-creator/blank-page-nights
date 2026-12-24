// Draws an area made by tools/world/look.luau. Not Roblox itself: shapes, places and colours are exact, and the light is worked
// out with the formulas that others have measured in Studio (checked against a picture of the game in Studio, 25 Dec 2026).
// The materials (stone, slate, planks, terrain) are drawn to look like the Roblox ones.
// Rebuild after a change: npx esbuild view.src.js --bundle --minify --outfile=view.js   (needs npm package three)
import * as THREE from "three";
import { EffectComposer } from "three/examples/jsm/postprocessing/EffectComposer.js";
import { RenderPass } from "three/examples/jsm/postprocessing/RenderPass.js";
import { Pass, FullScreenQuad } from "three/examples/jsm/postprocessing/Pass.js";
import { ShaderPass } from "three/examples/jsm/postprocessing/ShaderPass.js";

// ───────────── light, worked out the way Studio does it ─────────────
// A colour is squared to become light. Everything is added up as light, and one curve at the very end turns it into what
// is seen, so nothing else may change it on the way.
const STUDIO = {
  sunDir: { value: new THREE.Vector3(0, 1, 0) }, sunLight: { value: new THREE.Vector3() }, shadeLight: { value: new THREE.Vector3() },
  airColor: { value: new THREE.Vector3() }, airDecay: { value: new THREE.Vector3() }, air: { value: new THREE.Vector4() }, skyLevel: { value: new THREE.Vector3(1, 1, 1) },
};
// air: how far up the haze reaches, how fast it thins out, how thick the air is, glare
const AIR = `
  uniform vec3 sunDir, sunLight, shadeLight, airColor, airDecay, skyLevel; uniform vec4 air;
  float airClear(vec3 d){ return exp(-air.x/(.001+pow(max(d.y,1e-5),air.y))); }
  vec3 skyLight(vec3 d){
    float y=max(d.y,1e-5), t=airClear(d);
    vec3 glare=clamp(pow(vec3(clamp(.5+.5*dot(d,sunDir),1e-4,1.)),airDecay)*(1.-t),0.,1.)*air.w;
    return mix(vec3(.28,.48,.66)*skyLevel*airColor+sunLight*glare, mix(vec3(.376,.653,.733),vec3(.265,.595,.787),y)*skyLevel, t); }`;
const CHUNK = THREE.ShaderChunk;
CHUNK.fog_pars_vertex = "varying vec3 vFar;";
CHUNK.fog_vertex = "vFar = transpose( mat3( viewMatrix ) ) * mvPosition.xyz;";
CHUNK.fog_pars_fragment = AIR + "\n varying vec3 vFar;";
CHUNK.fog_fragment = "{ float far = length( vFar ); gl_FragColor.rgb = mix( skyLight( vec3( vFar.x, max( vFar.y, far * .02 ), vFar.z ) / far ), gl_FragColor.rgb, exp( - air.z * far ) ); }";
// the light of the sky is counted once, as shade light; the sky picture is only for reflections
CHUNK.lights_fragment_maps = CHUNK.lights_fragment_maps.replace(/iblIrradiance \+= getIBLIrradiance\([^;]*;/, "");
// a lamp is at full strength out to 71% of its range, and gone at its range
CHUNK.lights_pars_begin = CHUNK.lights_pars_begin.replace(
  /float getDistanceAttenuation\([^)]*\) \{[\s\S]*?\n\}/,
  "float getDistanceAttenuation( const in float d, const in float range, const in float none ) {\n\tfloat x = clamp( d, .71 * range, range ) - .71 * range, t = x / max( .29 * range, .0001 );\n\treturn ( 2. * t * t * t - 3. * t * t + 1. ) * 110. / ( 110. + x * x );\n}",
);
const studio = (s) => Object.assign(s.uniforms, STUDIO);
THREE.Material.prototype.onBeforeCompile = studio;

const raw = (c) => { const n = parseInt(c.slice(1), 16); return [(n >> 16) / 255, ((n >> 8) & 255) / 255, (n & 255) / 255]; };
const sq = (c, k = [1, 1, 1]) => new THREE.Color().setRGB(...raw(c).map((v, i) => v * v * k[i]));
const neon = (c) => new THREE.Color().setRGB(...raw(c).map((v) => 13.286 * v ** 4));
// how much of its colour each Roblox material keeps
const one = (v) => [v, v, v];
const KEEPS = {
  slate: one(0.7), cobble: [0.682, 0.609, 0.527], rock: one(0.357), brick: [0.631, 0.609, 0.609], planks: [0.682, 0.661, 0.622], shingle: [0.495, 0.498, 0.446], clay: one(0.357),
  grass: [0.411, 0.411, 0.381], leaf: [0.222, 0.208, 0.195], ground: one(0.198), mud: one(0.258), sand: one(0.737), plaster: one(0.737), limestone: [0.838, 0.832, 0.804], granite: one(0.195),
  marble: one(0.6), basalt: one(0.359), metal: one(0.6), rust: [0.381, 0.216, 0.14], fabric: [0.169, 0.165, 0.16], pavement: [0.305, 0.305, 0.314], lava: one(0.09), wood: one(0.785),
  concrete: one(0.661), pebble: one(0.661), snow: one(0.725), glacier: [0.772, 0.799, 0.799], leather: one(0.767), foil: one(0.6), sandstone: [0.455, 0.44, 0.431],
  blocks: [0.631, 0.609, 0.609], darkblocks: [0.631, 0.609, 0.609], // the pictures of the brick, drawn larger
};

// what Lighting makes of a mood from src/shared/Looks/Areas/Light.luau
const HOURS = [
  [17.5, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0.75, 0.75], [17.653846, 0.815385, 0.753846, 0.707693, 0.846154, 0.784616, 0.738462, 0.815385, 0.784616, 0.753846, 0.815385, 0.784616, 0.753846, 0.35, 0.35],
  [17.75, 0.7, 0.6, 0.525, 0.75, 0.65, 0.575, 0.7, 0.65, 0.6, 0.7, 0.65, 0.6, 0.1, 0.35], [18, 0.4, 0.2, 0.05, 0.5, 0.3, 0.15, 0.4, 0.3, 0.2, 0.4, 0.3, 0.2, 0.1, 0.35],
  [20, 0, 0, 0, 0.129412, 0.129412, 0.129412, 0.3, 0.2, 0.3, 0.3, 0.2, 0.3, 0.127273, 0.35], [24, 0, 0, 0, 0.2, 0.2, 0.2, 0, 0, 0, 0.1, 0.1, 0.1, 0.2, 0.35],
];
function hourOf(clock, s) {
  let c = ((clock % 24) + 24) % 24; if (c < 6.5) c += 24; c = Math.min(Math.max(c, 17.5), 24);
  let i = 0; while (i < HOURS.length - 2 && c > HOURS[i + 1][0]) i++;
  const a = HOURS[i], b = HOURS[i + 1], f = (c - a[0]) / (b[0] - a[0]), r = a.map((v, k) => v + (b[k] - v) * f);
  return { sky: [0, 1, 2].map((k) => r[1 + k] + (r[4 + k] - r[1 + k]) * s), k: Math.max(r[13], s * r[14]) };
}
function lightOf(m) {
  const s = m.diffuse, hour = hourOf(m.clock, s), base = hour.k * hour.k, size = base * Math.sqrt(3), top = raw(m.top).map((v) => v * v), mean = (top[0] + top[1] + top[2]) / 3;
  const dc = top.map((v) => v - mean), sat = Math.hypot(...dc);
  const sunLight = top.map((v, i) => { const moved = base + dc[i] * size; return 0.9 * m.brightness * (((v * size - base) * sat + base - moved) * s + moved); });
  const amb = raw(m.ambient).map((v) => v * v), out = raw(m.outdoor).map((v) => v * v), sky = [0.28, 0.48, 0.66];
  return {
    sunLight, skyLevel: hour.sky.map((v) => v * v), shadeLight: amb.map((v, i) => v + Math.max(out[i] - v, 0) + sky[i] * s * hour.sky[i] * hour.sky[i] * 0.95),
    airColor: raw(m.air.color).map((v) => v * v), airDecay: raw(m.air.decay).map((v) => 2 ** ((1 - v) ** 2 + 4 * (1 - v)) - 1),
    air: [Math.min(Math.max(m.air.haze - 1.98, 0.02), 1), m.air.haze > 0 ? m.air.haze * 0.5 + 0.6 : 0, 0.1 * m.air.density ** 4, m.air.glare],
  };
}

const canvas = document.createElement("canvas");
document.body.appendChild(canvas);
const renderer = new THREE.WebGLRenderer({ canvas, antialias: false, preserveDrawingBuffer: true });
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFShadowMap;
renderer.toneMapping = THREE.NoToneMapping;

// ───────────── materials ─────────────
const NOISE = `
  float h21(vec2 p){ vec3 q=fract(vec3(p.xyx)*0.1031); q+=dot(q,q.yzx+33.33); return fract((q.x+q.y)*q.z); }
  vec2 h22(vec2 p){ vec3 q=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973)); q+=dot(q,q.yzx+33.33); return fract((q.xx+q.yz)*q.zy); }
  float vn(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h21(i),h21(i+vec2(1,0)),f.x),mix(h21(i+vec2(0,1)),h21(i+vec2(1,1)),f.x),f.y); }
  float fb(vec2 p){ return vn(p)*.5+vn(p*2.03+7.1)*.25+vn(p*4.1+3.7)*.15+vn(p*8.3+1.9)*.1; }
  vec3 vor(vec2 p){ vec2 i=floor(p),f=fract(p); float a=9.,b=9.; vec2 id=vec2(0.); for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){ vec2 g=vec2(x,y); vec2 o=h22(i+g)*.8+.1; float d=length(g+o-f); if(d<a){b=a;a=d;id=i+g;} else if(d<b) b=d; } return vec3(a,b-a,h21(id)); }
  float gap4(vec2 f,float x,float y){ return smoothstep(0.,x,f.x)*smoothstep(1.,1.-x,f.x)*smoothstep(0.,y,f.y)*smoothstep(1.,1.-y,f.y); }
  float FW=0.; // how much of the pattern one dot of the picture covers
  // brightness, height, glow
  vec3 pat(int m, vec2 u){
    if(m==1){ float a=fb(u*vec2(.5,.9)); float b=fb(u*vec2(.16,.34)+4.); float s=smoothstep(.46,.5,a)*.5+smoothstep(.58,.61,a)*.5; return vec3(.76+.22*a+.16*b+.07*s,a*.35+s*.16+vn(u*5.)*.06,0.); }
    if(m==2){ vec3 v=vor(u*.62); float g=smoothstep(.02,.2,v.y); return vec3(mix(.4,.8+.36*v.z,g)*(.88+.24*vn(u*5.)),g*.45*(1.-v.x*.7),0.); }
    if(m==3){ float a=fb(u*.24+vn(u*.1)*2.); float b=fb(u*1.1+3.); float s=smoothstep(.44,.5,a)*.6+smoothstep(.6,.64,a)*.4; return vec3(.66+.34*a+.2*b,a*.9+b*.32+s*.3,0.); }
    if(m==4){ vec2 q=u/vec2(2.,1.); q.x+=.5*mod(floor(q.y),2.); float g=gap4(fract(q),.06,.12); return vec3(mix(.62,.8+.34*h21(floor(q)),g)*(.92+.16*vn(u*4.)),g*.25,0.); }
    if(m==5){ float x=u.x/1.15; float i=floor(x); float g=gap4(vec2(fract(x),.5),.07,.01); float w=fb(vec2(u.x*3.+i*7.,u.y*.22+i*3.)); return vec3(mix(.38,.7+.22*h21(vec2(i,2.))+.36*w,g),g*.22+w*.12,0.); }
    if(m==6){ float r=floor(u.y/1.25),f=fract(u.y/1.25); float x=u.x/1.5+.5*mod(r,2.)+h21(vec2(r,3.))*.3; float e=gap4(vec2(fract(x),.5),.05,.01); float n=h21(vec2(floor(x),r)); return vec3((.72+.44*n)*mix(.5,1.,e)*mix(1.,.5,smoothstep(.76,1.,f)),(1.-f)*.42*e+n*.08,0.); }
    if(m==7){ float x=u.x/1.;float r=floor(u.y/1.7),f=fract(u.y/1.7); float g=2.*fract(x)-1.; float p=sqrt(max(0.,1.-g*g)); return vec3((.62+.42*p+.12*h21(vec2(floor(x),r)))*mix(1.,.62,smoothstep(.84,1.,f)),p*.4+(1.-f)*.2,0.); }
    if(m==8){ float n=vn(u*1.7)*.6+vn(u*4.1)*.4; return vec3(.68+.34*n+.3*fb(u*.09)-.04,n*.35,0.); }
    if(m==9){ vec3 v=vor(u*1.5); return vec3(.56+.62*v.z-.22*v.x+.2*vn(u*.4),(1.-v.x)*.4,0.); }
    if(m==10){ float a=fb(u*.4); vec3 v=vor(u*1.3); float s=step(.78,v.z)*smoothstep(.36,.12,v.x); return vec3(.72+.42*a+.2*s,a*.4+s*.2,0.); }
    if(m==11){ float a=fb(u*.35); return vec3(.74+.44*a,a*.5,0.); }
    if(m==12){ return vec3(.92+.1*vn(u*7.)+.07*sin(u.x*1.1+fb(u*.3)*7.),.05*vn(u*7.),0.); }
    if(m==13){ float s=smoothstep(.5,.8,fb(vec2(u.x*.7,u.y*.12))); return vec3(.88+.18*fb(u*.8)-.12*s,fb(u*2.)*.06,0.); }
    if(m==14){ float a=fb(u*.3); float b=fb(u*vec2(.3,.8)+a*1.6+2.); return vec3(.87+.12*a+.1*b,b*.46+a*.14,0.); }
    if(m==15){ return vec3(.8+.16*vn(u*5.)+.18*vn(u*1.9),vn(u*5.)*.04,0.); }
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
    if(m==28){ vec2 q=u/vec2(4.6,2.); q.x+=.5*mod(floor(q.y),2.); float k=h21(floor(q)); float g=gap4(fract(q),.03+FW*.3,.065+FW*.7); return vec3(mix(.6,.84+.26*k,g)*(.9+.12*vn(u*3.)+.1*fb(u*.5)),g*.24+fb(u*.9+k*9.)*.16*g,0.); }
    return vec3(1.,0.,0.);
  }
  vec3 bump(vec3 N, vec3 P, float h){ vec3 dx=dFdx(P), dy=dFdy(P); float hx=dFdx(h), hy=dFdy(h); vec3 r1=cross(dy,N), r2=cross(N,dx); float det=dot(dx,r1); vec3 g=sign(det)*(hx*r1+hy*r2); return normalize(abs(det)*N-g); }
`;
// name -> pattern number, roughness, metalness, strength of reflections
const MATS = {
  smooth: [0, 0.75, 0, 0.25], slate: [1, 0.92, 0, 0.12], cobble: [2, 0.92, 0, 0.12], rock: [3, 0.95, 0, 0.1], brick: [4, 0.95, 0, 0.1], planks: [5, 0.85, 0, 0.12],
  shingle: [6, 0.8, 0, 0.18], clay: [7, 0.85, 0, 0.12], grass: [8, 1, 0, 0.05], leaf: [9, 1, 0, 0.05], ground: [10, 1, 0, 0.05], mud: [11, 0.8, 0, 0.15], sand: [12, 1, 0, 0.08],
  plaster: [13, 0.95, 0, 0.1], limestone: [14, 0.92, 0, 0.12], granite: [15, 0.6, 0, 0.25], marble: [16, 0.35, 0, 0.4], basalt: [17, 0.9, 0, 0.12], metal: [18, 0.46, 0.4, 0.45],
  rust: [19, 0.8, 0.35, 0.35], fabric: [20, 1, 0, 0.08], pavement: [21, 0.9, 0, 0.12], lava: [22, 0.9, 0, 0.1], wood: [23, 0.85, 0, 0.12], concrete: [24, 0.95, 0, 0.1],
  pebble: [25, 0.9, 0, 0.1], snow: [26, 0.9, 0, 0.12], glacier: [27, 0.3, 0.05, 0.6], cloth: [20, 1, 0, 0.08], stone: [14, 0.95, 0, 0.1], leather: [15, 0.8, 0, 0.12],
  blocks: [28, 0.93, 0, 0.12], darkblocks: [28, 0.93, 0, 0.12], foil: [18, 0.22, 0.75, 1], ice: [27, 0.18, 0.05, 0.9], glass: [0, 0.06, 0.1, 1], gloss: [0, 0.08, 0.35, 1],
};
const CACHE = new Map();
function matOf(name, a) {
  const key = name + a;
  if (CACHE.has(key)) return CACHE.get(key);
  const [n, rough, metal, env] = MATS[name] || MATS.smooth;
  const mat = new THREE.MeshStandardMaterial({ roughness: rough, metalness: metal, envMapIntensity: env, transparent: a < 0.999, opacity: a, depthWrite: a > 0.6 });
  if (n > 0) {
    mat.onBeforeCompile = (s) => {
      studio(s);
      s.vertexShader = s.vertexShader.replace("#include <common>", "#include <common>\nvarying vec3 vOP; varying vec3 vON; varying float vSeed;")
        .replace("#include <begin_vertex>", "#include <begin_vertex>\n vec3 sc=vec3(length(instanceMatrix[0].xyz),length(instanceMatrix[1].xyz),length(instanceMatrix[2].xyz)); vOP=position*sc; vON=normalize(normal/sc); vSeed=fract(dot(instanceMatrix[3].xyz,vec3(.137,.371,.213)));");
      s.fragmentShader = s.fragmentShader.replace("#include <common>", "#include <common>\nvarying vec3 vOP; varying vec3 vON; varying float vSeed;\nvec3 PAT; " + NOISE)
        .replace("#include <color_fragment>", `#include <color_fragment>
          vec3 oN=normalize(vON); vec2 uv0;
          if(abs(oN.y)>.96) uv0=vOP.xz; else { vec3 t=normalize(cross(vec3(0.,1.,0.),oN)); uv0=vec2(dot(vOP,t),dot(vOP,cross(oN,t))); }
          uv0+=vec2(vSeed*41.,${name === "planks" || name === "wood" ? "vSeed*17." : "0."});
          float fw=max(length(dFdx(uv0)),length(dFdy(uv0))); FW=fw; PAT=pat(${n},uv0); float fade=clamp(1.25-fw*.55,0.,1.);
          PAT.x=mix(.97,PAT.x,fade*.92+.08); PAT.y*=fade; diffuseColor.rgb*=PAT.x;
          ${name === "rust" ? "diffuseColor.rgb*=mix(vec3(1.),vec3(1.25,.82,.6),fade*smoothstep(.45,.62,PAT.y*5.));" : ""}`)
        .replace("#include <normal_fragment_maps>", "#include <normal_fragment_maps>\n normal=bump(normal,-vViewPosition,PAT.y);")
        .replace("#include <emissivemap_fragment>", `#include <emissivemap_fragment>\n totalEmissiveRadiance+=vec3(1.9,.55,.08)*PAT.z;`);
    };
    mat.customProgramCacheKey = () => name;
  }
  CACHE.set(key, mat);
  return mat;
}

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
const GEO = [new THREE.BoxGeometry(1, 1, 1), new THREE.SphereGeometry(0.5, 20, 14), new THREE.CylinderGeometry(0.5, 0.5, 1, 24), wedge(), corner()];

const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(70, 1, 0.6, 9000);
const shade = new THREE.AmbientLight(0xffffff, 1);
const sun = new THREE.DirectionalLight(0xffffff, 2);
sun.castShadow = true;
sun.shadow.mapSize.set(4096, 4096);
sun.shadow.bias = -0.0004;
sun.shadow.normalBias = 0.16;
scene.add(shade, sun, sun.target);
scene.fog = new THREE.Fog(0xffffff); // only switches the air on
const world = new THREE.Group(), lamps = new THREE.Group(), ground = new THREE.Group();
scene.add(world, lamps, ground);

const SKY = {
  side: THREE.BackSide, depthWrite: false, fog: false,
  uniforms: { ...STUDIO, disc: { value: 0.07 }, stars: { value: 0 }, cover: { value: 0 }, thick: { value: 0.5 }, cloud: { value: new THREE.Color() } },
  vertexShader: "varying vec3 p; void main(){ p=normalize(position); vec4 q=projectionMatrix*modelViewMatrix*vec4(position,1.0); gl_Position=q.xyww; }",
  fragmentShader: AIR + `uniform vec3 cloud; uniform float disc,stars,cover,thick; varying vec3 p;
    float h31(vec3 q){ q=fract(q*0.1031); q+=dot(q,q.yzx+33.33); return fract((q.x+q.y)*q.z); }
    float h21(vec2 q){ vec3 r=fract(vec3(q.xyx)*0.1031); r+=dot(r,r.yzx+33.33); return fract((r.x+r.y)*r.z); }
    float n2(vec2 q){ vec2 i=floor(q),f=fract(q); f=f*f*(3.0-2.0*f); return mix(mix(h21(i),h21(i+vec2(1,0)),f.x),mix(h21(i+vec2(0,1)),h21(i+vec2(1,1)),f.x),f.y); }
    float fbm(vec2 q){ float a=0.5,s=0.0; for(int i=0;i<6;i++){ s+=a*n2(q); q=q*2.03+17.1; a*=0.5; } return s; }
    void main(){ vec3 d=normalize(p); float h=d.y; vec3 k=skyLight(d); float sd=max(dot(d,sunDir),0.), clear=airClear(d);
      if(stars>0. && h>0.){ vec3 c=floor(d*190.); float r=h31(c); vec3 o=fract(d*190.)-.5; k+=vec3(1.,.96,.88)*step(1.-.004*stars,r)*smoothstep(.42,0.,length(o))*(.3+.9*h31(c+7.))*clear; }
      k+=sunLight*2.5*smoothstep(cos(disc),cos(disc*.8),sd)*step(.0001,disc);
      if(cover>0. && h>.015){ vec2 q=d.xz/(h+.16)*1.25; float w=fbm(q*.7), f=fbm(q+w*.8), c=smoothstep(.86-cover*.62,1.1-cover*.62,f)*smoothstep(.02,.3,h);
        float f2=fbm(q+normalize(sunDir.xz)*.16+w*.8), lit=clamp(.55+(f-f2)*3.2,0.,1.);
        k=mix(k,cloud*(shadeLight*1.1+sunLight*(.12+.42*lit)*(1.+.8*pow(sd,6.))),c*mix(.45,.95,thick)); }
      gl_FragColor=vec4(k,1.); }`,
};
const skyMat = new THREE.ShaderMaterial(SKY);
const sky = new THREE.Mesh(new THREE.SphereGeometry(6000, 40, 24), skyMat);
sky.renderOrder = -10;
sky.frustumCulled = false;
scene.add(sky);
const pmrem = new THREE.PMREMGenerator(renderer);

// ───────────── the darkening in corners, as Roblox's own light has it ─────────────
const QUAD = "varying vec2 vUv; void main(){ vUv=uv; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0); }";
class Corners extends Pass {
  constructor(w, h) {
    super();
    this.rt = new THREE.WebGLRenderTarget(w >> 1, h >> 1, { type: THREE.HalfFloatType });
    this.ao = new FullScreenQuad(new THREE.ShaderMaterial({
      uniforms: { tDepth: { value: null }, near: { value: 1 }, far: { value: 1 }, tanf: { value: 1 }, aspect: { value: 1 }, px: { value: new THREE.Vector2(w >> 1, h >> 1) } },
      vertexShader: QUAD,
      fragmentShader: `uniform sampler2D tDepth; uniform float near,far,tanf,aspect; uniform vec2 px; varying vec2 vUv;
        float vz(vec2 u){ float d=texture2D(tDepth,u).x; return near*far/((far-near)*d-far); }
        vec3 pos(vec2 u){ float z=vz(u); return vec3((u*2.-1.)*vec2(aspect*tanf,tanf)*-z,z); }
        void main(){ vec3 p=pos(vUv); if(-p.z>700.){ gl_FragColor=vec4(1.); return; }
          vec2 e=1./px; vec3 r=pos(vUv+vec2(e.x,0.))-p,l=p-pos(vUv-vec2(e.x,0.)),t=pos(vUv+vec2(0.,e.y))-p,b=p-pos(vUv-vec2(0.,e.y));
          vec3 n=normalize(cross(abs(r.z)<abs(l.z)?r:l,abs(t.z)<abs(b.z)?t:b)); vec2 c=mod(gl_FragCoord.xy,4.); float a0=(c.x+c.y*4.)*.3927; float R=7.; float o=0.;
          for(int i=0;i<16;i++){ float f=(float(i)+.5)/16.; float a=a0+float(i)*2.39996; float s=min(R*f/(-p.z*tanf*2.),.16*f+.01); vec3 q=pos(vUv+vec2(cos(a)/aspect,sin(a))*s)-p; float d=length(q); o+=max(0.,dot(n,q)/(d+.001)-.1)*smoothstep(R*1.7,R*.4,d); }
          gl_FragColor=vec4(vec3(clamp(1.-o/16.*1.9,0.,1.)),1.); }`,
    }));
    this.mix = new FullScreenQuad(new THREE.ShaderMaterial({
      uniforms: { tDiffuse: { value: null }, tAo: { value: this.rt.texture }, px: { value: new THREE.Vector2(w >> 1, h >> 1) }, power: { value: 0.7 } },
      vertexShader: QUAD,
      fragmentShader: `uniform sampler2D tDiffuse,tAo; uniform vec2 px; uniform float power; varying vec2 vUv;
        void main(){ float a=0.; for(int y=0;y<4;y++)for(int x=0;x<4;x++) a+=texture2D(tAo,vUv+(vec2(x,y)-1.5)/px).r; a/=16.; vec4 c=texture2D(tDiffuse,vUv); float l=max(c.r,max(c.g,c.b)); gl_FragColor=vec4(c.rgb*mix(1.,mix(a,1.,smoothstep(.9,1.6,l)),power),1.); }`,
    }));
  }
  render(r, write, read) {
    const u = this.ao.material.uniforms;
    u.tDepth.value = read.depthTexture; u.near.value = camera.near; u.far.value = camera.far; u.tanf.value = Math.tan((camera.fov * Math.PI) / 360); u.aspect.value = camera.aspect;
    r.setRenderTarget(this.rt); this.ao.render(r);
    this.mix.material.uniforms.tDiffuse.value = read.texture;
    r.setRenderTarget(this.renderToScreen ? null : write); this.mix.render(r);
  }
}

// ───────────── glow: what is brighter than the threshold is spread over four sizes and added, as Studio does ─────────────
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
    this.steps = Math.min(3 + Math.max(-1, Math.log2(Math.sqrt((w * h) / 2073600)) + Math.log2(24 / 7)), 5.999);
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

let composer, bloom, corners, size = [0, 0], data;
// the sun's rays, Studio's curve from light to picture, and then contrast, saturation and tint
const FINISH = {
  uniforms: { tDiffuse: { value: null }, tGlow: { value: null }, tDepth: { value: null }, tone: { value: new THREE.Vector4(0, 0, 0, 1) }, tint: { value: new THREE.Vector3(1, 1, 1) }, rays: { value: 0 }, bend: { value: 0.6 }, at: { value: new THREE.Vector2() }, rcol: { value: new THREE.Vector3() }, look: { value: new THREE.Vector4() }, sunView: { value: new THREE.Vector3() } },
  vertexShader: QUAD,
  fragmentShader: `uniform sampler2D tDiffuse,tGlow,tDepth; uniform vec4 tone,look; uniform float rays,bend; uniform vec3 tint,rcol,sunView; uniform vec2 at; varying vec2 vUv;
    void main(){ vec3 c=min(texture2D(tDiffuse,vUv).rgb,4.)+texture2D(tGlow,vUv).rgb;
      if(rays>0.){ vec2 d=(at-vUv)/24.; vec2 u=vUv; float open=0.; for(int i=0;i<24;i++){ u+=d; open+=step(.99999,texture2D(tDepth,clamp(u,0.,1.)).x); }
        vec3 v=normalize(vec3((vUv*2.-1.)*look.xy,-1.)); float s=clamp(1.+bend*bend-2.*bend*dot(v,sunView),.01,1.); c+=rcol*open/24.*12.*rays*(1.-bend*bend)/(s*sqrt(s)); }
      c*=tone.w; vec3 y=c*(.3*c+.4)/(c*(.3*c+.38)+.12); y=(y-.5)*(1.+tone.y)+.5+tone.x; float l=dot(y,vec3(.34,.55,.11)); y=(l+(y-l)*(1.+tone.z))*tint; gl_FragColor=vec4(clamp(y,0.,1.),1.); }`,
};
let finish;
function setSize(w, h) {
  if (size[0] === w && size[1] === h) return;
  size = [w, h];
  renderer.setPixelRatio(1);
  renderer.setSize(w, h);
  camera.aspect = w / h;
  const rt = new THREE.WebGLRenderTarget(w, h, { type: THREE.HalfFloatType, samples: 4, depthTexture: new THREE.DepthTexture(w, h, THREE.UnsignedIntType) });
  composer = new EffectComposer(renderer, rt);
  composer.addPass(new RenderPass(scene, camera));
  corners = new Corners(w, h);
  composer.addPass(corners);
  bloom = new Glow(w, h);
  composer.addPass(bloom);
  finish = new ShaderPass(FINISH);
  composer.addPass(finish);
}
const hex = (c) => new THREE.Color(c);

window.setEnv = (m) => {
  const l = lightOf(m), d = new THREE.Vector3(...m.from).normalize(), u = skyMat.uniforms;
  STUDIO.sunDir.value.copy(d);
  for (const k of ["sunLight", "shadeLight", "airColor", "airDecay", "air", "skyLevel"]) STUDIO[k].value.set(...l[k]);
  sun.color.setRGB(...l.sunLight); sun.intensity = Math.PI; sun.userData = { d, rays: m.rays.intensity };
  shade.color.setRGB(...l.shadeLight); shade.intensity = Math.PI;
  sun.shadow.radius = 1 + m.shadow * 8;
  u.disc.value = m.night ? 0.05 : (m.sky.sun * Math.PI) / 360; u.stars.value = m.sky.stars / 3000; u.cover.value = m.clouds.cover; u.thick.value = m.clouds.density; u.cloud.value = sq(m.clouds.color);
  bloom.take.material.uniforms.power.value = m.bloom.intensity; bloom.take.material.uniforms.limit.value = m.bloom.threshold;
  finish.uniforms.tone.value.set(m.tone.brightness, m.tone.contrast, m.tone.saturation, 2 ** m.exposure); finish.uniforms.tint.value.set(...raw(m.tone.tint));
  const t = Math.min(Math.max((d.y - 0.25) * 6.667, 0), 1);
  finish.uniforms.rcol.value.set((1 - 0.25 * t) ** 2, (0.62 + 0.18 * t) ** 2, (0.008 + 0.992 * t) ** 2); finish.uniforms.bend.value = 0.99 - 0.39 * m.rays.spread;
  corners.mix.material.uniforms.power.value = 0.5;
  // reflections come from the sky only, as in Roblox
  const s2 = new THREE.Scene(); const m2 = sky.clone(); m2.scale.setScalar(0.1); s2.add(m2);
  if (scene.environment) scene.environment.dispose();
  scene.environment = pmrem.fromScene(s2, 0, 0.1, 1000).texture;
  scene.environmentIntensity = m.specular * 1.6;
};

// ───────────── terrain ─────────────
let landOf = null, blades = null;
const BLADE = (() => {
  const v = [];
  for (let i = 0; i < 3; i++) {
    const a = (i / 3) * Math.PI + 0.3, x = Math.cos(a) * 0.5, z = Math.sin(a) * 0.5;
    v.push([-x, 0, -z], [-x * 0.35, 0, -z * 0.35], [-x * 0.9 + 0.12, 0.8, -z * 0.9], [x * 0.35, 0, z * 0.35], [x, 0, z], [x * 0.9 - 0.1, 1, z * 0.9 + 0.1]);
  }
  const g = tris(v); const n = g.getAttribute("normal"); for (let i = 0; i < n.count; i++) n.setXYZ(i, 0, 1, 0);
  return g;
})();
function makeLand(L) {
  ground.clear(); blades = null; landOf = L;
  if (!L) return;
  const { nx, nz, x0, z0, h, id, side } = L, step = 4;
  const pos = new Float32Array(nx * nz * 3), idx = new Uint32Array((nx - 1) * (nz - 1) * 6);
  for (let j = 0, k = 0; j < nz; j++) for (let i = 0; i < nx; i++, k++) { pos[k * 3] = x0 + (i + 0.5) * step; pos[k * 3 + 1] = h[k]; pos[k * 3 + 2] = z0 + (j + 0.5) * step; }
  let q = 0;
  for (let j = 0; j < nz - 1; j++) for (let i = 0; i < nx - 1; i++) { const a = j * nx + i; idx[q++] = a; idx[q++] = a + nx; idx[q++] = a + 1; idx[q++] = a + 1; idx[q++] = a + nx; idx[q++] = a + nx + 1; }
  const g = new THREE.BufferGeometry(); g.setAttribute("position", new THREE.BufferAttribute(pos, 3)); g.setIndex(new THREE.BufferAttribute(idx, 1)); g.computeVertexNormals();
  const px = new Uint8Array(nx * nz * 4); for (let k = 0; k < nx * nz; k++) { px[k * 4] = id[k] * 8; px[k * 4 + 1] = side[k] * 8; px[k * 4 + 3] = 255; }
  const tex = new THREE.DataTexture(px, nx, nz, THREE.RGBAFormat); tex.needsUpdate = true;
  const pal = [], kinds = [];
  for (let i = 0; i < 24; i++) { const p = L.pal[i]; pal.push(p ? sq(p[1]) : new THREE.Color(1, 1, 1)); kinds.push(p ? (MATS[p[0]] || MATS.smooth)[0] : 0); }
  const mat = new THREE.MeshStandardMaterial({ roughness: 0.96, metalness: 0, envMapIntensity: 0.08 });
  mat.onBeforeCompile = (s) => {
    studio(s);
    Object.assign(s.uniforms, { ids: { value: tex }, org: { value: new THREE.Vector2(x0, z0) }, ext: { value: new THREE.Vector2(nx * step, nz * step) }, pal: { value: pal }, kinds: { value: kinds } });
    s.vertexShader = s.vertexShader.replace("#include <common>", "#include <common>\nvarying vec3 vLP; varying vec3 vLN;").replace("#include <begin_vertex>", "#include <begin_vertex>\n vLP=position; vLN=normal;");
    s.fragmentShader = s.fragmentShader.replace("#include <common>", "#include <common>\nvarying vec3 vLP; varying vec3 vLN; uniform sampler2D ids; uniform vec2 org,ext; uniform vec3 pal[24]; uniform int kinds[24]; vec3 PAT;" + NOISE)
      .replace("#include <color_fragment>", `#include <color_fragment>
        vec3 gN=normalize(vLN); vec2 wp=vLP.xz; vec2 jit=(vec2(vn(wp*.33),vn(wp*.33+40.))-.5)*5.+(vec2(vn(wp*1.6+9.),vn(wp*1.6+70.))-.5)*2.;
        vec4 t=texture2D(ids,(wp+jit-org)/ext); float steep=gN.y+(vn(wp*.5+vLP.y*.3)-.5)*.16; int id=int((steep<.66?t.g:t.r)*255./8.+.5);
        vec2 uv0=gN.y>.55?wp:(abs(gN.x)>abs(gN.z)?vec2(vLP.z,vLP.y):vec2(vLP.x,vLP.y));
        PAT=pat(kinds[id],uv0); float fw=max(length(dFdx(uv0)),length(dFdy(uv0))); float fade=clamp(1.15-fw*1.1,0.,1.); float big=fb(wp*.035+vLP.y*.02);
        diffuseColor.rgb=pal[id]*mix(.97,PAT.x,fade*.85+.15)*(.84+.32*big); if(gN.y<.6){ float st=vn(vec2(vLP.y*.22+vn(wp*.05)*3.,1.)); diffuseColor.rgb*=.8+.4*st; }
        PAT.y=PAT.y*fade*1.3+(gN.y<.7?fb(uv0*.13)*4.:0.);`)
      .replace("#include <normal_fragment_maps>", "#include <normal_fragment_maps>\n normal=bump(normal,-vViewPosition,PAT.y);")
      .replace("#include <emissivemap_fragment>", "#include <emissivemap_fragment>\n totalEmissiveRadiance+=vec3(1.9,.55,.08)*PAT.z;");
  };
  mat.customProgramCacheKey = () => "land";
  const mesh = new THREE.Mesh(g, mat); mesh.receiveShadow = true; mesh.castShadow = true; mesh.frustumCulled = false;
  ground.add(mesh);
  if (L.water) {
    const w = new THREE.MeshStandardMaterial({ color: sq(L.water.c), roughness: 0.12, metalness: 0.25, envMapIntensity: 1.1, transparent: true, opacity: 0.86 });
    w.onBeforeCompile = (s) => {
      studio(s);
      s.vertexShader = s.vertexShader.replace("#include <common>", "#include <common>\nvarying vec3 vLP;").replace("#include <begin_vertex>", "#include <begin_vertex>\n vLP=(modelMatrix*vec4(position,1.)).xyz;");
      s.fragmentShader = s.fragmentShader.replace("#include <common>", "#include <common>\nvarying vec3 vLP;" + NOISE).replace("#include <normal_fragment_maps>", "#include <normal_fragment_maps>\n float fw=length(fwidth(vLP.xz)); normal=bump(normal,-vViewPosition,(fb(vLP.xz*vec2(.16,.3))*1.5+vn(vLP.xz*1.1)*.16)*clamp(1.4-fw*.3,0.,1.));");
    };
    const sheet = new THREE.Mesh(new THREE.PlaneGeometry(nx * step, nz * step).rotateX(-Math.PI / 2), w); sheet.position.set(x0 + nx * 2, L.water.y, z0 + nz * 2); sheet.receiveShadow = true;
    ground.add(sheet);
  }
}
// the blades of grass Roblox grows on Grass terrain, near the camera only
function growGrass(eye, dir) {
  const L = landOf;
  if (blades) { ground.remove(blades); blades.dispose(); blades = null; }
  if (!L || !L.blades) return;
  const spots = [], far = 150, col = [];
  let seed = 7; const rnd = () => (seed = (seed * 16807) % 2147483647) / 2147483647;
  for (let j = 1; j < L.nz - 1; j++) for (let i = 1; i < L.nx - 1; i++) {
    const k = j * L.nx + i; if (L.id[k] !== L.blades) continue;
    const x = L.x0 + (i + 0.5) * 4, z = L.z0 + (j + 0.5) * 4, dx = x - eye.x, dz = z - eye.z, d = Math.hypot(dx, dz);
    if (d > far || (dx * dir.x + dz * dir.z < -8)) continue;
    if (Math.abs(L.h[k + 1] - L.h[k - 1]) > 9 || Math.abs(L.h[k + L.nx] - L.h[k - L.nx]) > 9) continue;
    const n = d < 60 ? 15 : d < 100 ? 9 : 5;
    for (let c = 0; c < n; c++) spots.push([x + (rnd() - 0.5) * 4.6, L.h[k] - 0.1, z + (rnd() - 0.5) * 4.6, d]);
  }
  if (!spots.length) return;
  const mat = new THREE.MeshStandardMaterial({ roughness: 1, metalness: 0, envMapIntensity: 0.05, side: THREE.DoubleSide });
  const mesh = new THREE.InstancedMesh(BLADE, mat, spots.length), q = new THREE.Quaternion(), up = new THREE.Vector3(0, 1, 0), base = sq(L.pal[L.blades][1]), c = new THREE.Color();
  spots.forEach((s, i) => {
    const big = (s[3] < 60 ? 1 : 1.5) * (0.8 + rnd() * 0.7);
    q.setFromAxisAngle(up, rnd() * 6.28);
    M.compose(new THREE.Vector3(s[0], s[1], s[2]), q, new THREE.Vector3(big * 1.3, L.grass * (0.7 + rnd() * 0.7), big * 1.3));
    mesh.setMatrixAt(i, M); mesh.setColorAt(i, c.copy(base).multiplyScalar(0.5 + rnd() * 0.5));
  });
  mesh.receiveShadow = true; mesh.frustumCulled = false;
  blades = mesh; ground.add(mesh);
}

// soft banks of mist, as the big faint particles in the game
const PUFF = (() => { const c = document.createElement("canvas"); c.width = c.height = 128; const g = c.getContext("2d"); const r = g.createRadialGradient(64, 64, 4, 64, 64, 62); r.addColorStop(0, "rgba(255,255,255,.9)"); r.addColorStop(.5, "rgba(255,255,255,.42)"); r.addColorStop(1, "rgba(255,255,255,0)"); g.fillStyle = r; g.fillRect(0, 0, 128, 128); return new THREE.CanvasTexture(c); })();
function makeMist(list) {
  let seed = 3; const rnd = () => (seed = (seed * 16807) % 2147483647) / 2147483647;
  for (const m of list || []) for (let i = 0; i < m.n; i++) {
    const s = new THREE.Sprite(new THREE.SpriteMaterial({ map: PUFF, color: sq(m.c).multiplyScalar(0.8), transparent: true, opacity: 0.1, depthWrite: false }));
    const big = 16 + rnd() * 14; s.scale.set(big * 1.5, big * 0.8, 1); s.position.set(m.p[0] + (rnd() - 0.5) * m.s[0], m.p[1] + rnd() * 3, m.p[2] + (rnd() - 0.5) * m.s[1]);
    world.add(s);
  }
}

const M = new THREE.Matrix4(), S = new THREE.Matrix4();
window.load = (d) => {
  data = d;
  setSize(d.size[0], d.size[1]);
  for (const c of world.children) { if (c.isInstancedMesh) c.dispose(); }
  world.clear();
  if (d.land !== landOf) makeLand(d.land || null);
  const groups = new Map();
  for (const s of d.shapes) {
    const key = s[0] + "|" + s[1] + "|" + s[2] + "|" + s[4];
    if (!groups.has(key)) groups.set(key, []);
    groups.get(key).push(s);
  }
  for (const list of groups.values()) {
    const [k, m, a, , shade] = list[0];
    let mat;
    if (m === "neon") mat = new THREE.MeshBasicMaterial({ transparent: a < 0.999, opacity: a, depthWrite: a > 0.6 });
    else mat = matOf(m, a);
    const mesh = new THREE.InstancedMesh(GEO[k], mat, list.length);
    list.forEach((s, i) => {
      M.set(s[11], s[12], s[13], s[8], s[14], s[15], s[16], s[9], s[17], s[18], s[19], s[10], 0, 0, 0, 1);
      S.makeScale(s[5], s[6], s[7]);
      mesh.setMatrixAt(i, M.multiply(S));
      mesh.setColorAt(i, m === "neon" ? neon(s[3]) : sq(s[3], KEEPS[m]));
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
  for (const n of d.nets || []) {
    const c = document.createElement("canvas"); c.width = c.height = 600;
    const g = c.getContext("2d"); g.fillStyle = n.c;
    for (const [x, y, long, wide, turn, a] of n.strokes) {
      g.save(); g.globalAlpha = Math.min(1, a); g.translate(x * 600, y * 600); g.rotate(turn * Math.PI / 180);
      const l = long * 600, h = wide * 600;
      if (n.round) { g.beginPath(); g.ellipse(0, 0, l / 2, h / 2, 0, 0, 7); g.fill(); } else g.fillRect(-l / 2, -h / 2, l, h);
      g.restore();
    }
    const tex = new THREE.CanvasTexture(c); tex.colorSpace = THREE.SRGBColorSpace; tex.anisotropy = 8;
    const mesh = new THREE.Mesh(new THREE.PlaneGeometry(n.s, n.s).rotateX(-Math.PI / 2), new THREE.MeshBasicMaterial({ map: tex, transparent: true, depthWrite: false, polygonOffset: true, polygonOffsetFactor: -2 }));
    const p = n.p; mesh.matrix.set(p[3], p[4], p[5], p[0], p[6], p[7], p[8], p[1], p[9], p[10], p[11], p[2], 0, 0, 0, 1); mesh.matrixAutoUpdate = false;
    world.add(mesh);
  }
  makeMist(d.mists);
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
  growGrass(camera.position, dir);
  const v = new THREE.Vector3();
  const near = (data.lights || []).map((l) => { v.set(l.p[0], l.p[1], l.p[2]).sub(camera.position); const dist = v.length(); const front = v.dot(dir) > -l.r ? 1 : 6; return [dist * front / (l.r * 0.5 + 10), l]; }).sort((a, b) => a[0] - b[0]);
  lamps.children.forEach((p, i) => {
    const l = near[i] && near[i][1];
    if (l) { p.color.copy(sq(l.c)); p.intensity = l.power * 1.06 * Math.PI; p.distance = l.r; p.position.set(...l.p); } else p.intensity = 0;
  });
  const d = sun.userData.d, at = d.clone().multiplyScalar(4000).add(camera.position).project(camera), seen = d.dot(dir), f = finish.uniforms, tan = Math.tan((camera.fov * Math.PI) / 360);
  f.rays.value = Math.min(Math.max(d.y * 10, 0), 1) * Math.max(seen, 0) * sun.userData.rays * 0.05;
  f.at.value.set(at.x * 0.5 + 0.5, at.y * 0.5 + 0.5); f.look.value.set(tan * camera.aspect, tan, 0, 0); f.sunView.value.copy(d).transformDirection(camera.matrixWorldInverse);
  composer.render();
  return canvas.toDataURL("image/jpeg", q || 0.9);
};
window.ready = true;
