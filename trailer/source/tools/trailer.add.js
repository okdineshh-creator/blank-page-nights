// ───────── the trailer's own lens, glued behind the world's viewer and tools/duel/stage.add.js ─────────
// blur of a moving camera, soft far and near things, zoom blur and colour split, all worked out from the depth of the picture
class KeepDepth extends Pass { // how far away everything is, in studs, kept for the passes behind it
  constructor(w, h) {
    super(); this.needsSwap = false;
    this.rt = new THREE.WebGLRenderTarget(w, h, { type: THREE.FloatType, format: THREE.RedFormat, minFilter: THREE.NearestFilter, magFilter: THREE.NearestFilter, depthBuffer: false });
    this.q = new FullScreenQuad(new THREE.ShaderMaterial({ uniforms: { tDepth: { value: null }, near: { value: 1 }, far: { value: 1 } }, vertexShader: QUAD, depthTest: false, depthWrite: false,
      fragmentShader: "uniform sampler2D tDepth; uniform float near,far; varying vec2 vUv; void main(){ float d=texture2D(tDepth,vUv).x; gl_FragColor=vec4(-near*far/((far-near)*d-far),0.,0.,1.); }" }));
  }
  render(r, write, read) { const u = this.q.material.uniforms; u.tDepth.value = read.depthTexture; u.near.value = camera.near; u.far.value = camera.far; r.setRenderTarget(this.rt); this.q.render(r); }
}
class Lens extends Pass { // out of focus, before the light is turned into a picture, so that small lights become discs
  constructor() {
    super(); this.enabled = false;
    this.q = new FullScreenQuad(new THREE.ShaderMaterial({ uniforms: { tDiffuse: { value: null }, tZ: { value: null }, focus: { value: 20 }, power: { value: 1 }, most: { value: 12 }, px: { value: new THREE.Vector2() } }, vertexShader: QUAD, depthTest: false, depthWrite: false,
      fragmentShader: `uniform sampler2D tDiffuse,tZ; uniform float focus,power,most; uniform vec2 px; varying vec2 vUv;
        float coc(float z){ return clamp(abs(1./focus-1./z)*focus*power,0.,1.)*most; }
        void main(){ float z0=texture2D(tZ,vUv).r, c0=coc(z0); vec3 s0=min(texture2D(tDiffuse,vUv).rgb,8.), sum=s0; float w=1.;
          float turn=fract(52.9829189*fract(dot(gl_FragCoord.xy,vec2(.06711056,.00583715))))*6.2832;
          for(int i=1;i<44;i++){ float f=sqrt(float(i)/44.), a=float(i)*2.39996+turn, r=f*most; vec2 u=vUv+vec2(cos(a),sin(a))*r*px; float z=texture2D(tZ,u).r, c=coc(z); if(z>z0) c=min(c,c0*2.);
            float k=smoothstep(r-1.5,r+1.5,c); sum+=min(texture2D(tDiffuse,u).rgb,8.)*k; w+=k; }
          gl_FragColor=vec4(sum/w,1.); }` }));
  }
  render(r, write, read) { const u = this.q.material.uniforms; u.tDiffuse.value = read.texture; u.tZ.value = keep.rt.texture; u.px.value.set(1 / size[0], 1 / size[1]); r.setRenderTarget(this.renderToScreen ? null : write); this.q.render(r); }
}
class Motion extends Pass { // the shutter is open while the camera moves
  constructor() {
    super(); this.old = new THREE.PerspectiveCamera(); this.subject = [0, 0, 0]; this.zoom = [0.5, 0.5, 0, 0];
    this.q = new FullScreenQuad(new THREE.ShaderMaterial({ defines: { N: 22 }, uniforms: { tDiffuse: { value: null }, tZ: { value: null }, tMask: { value: null }, toWorld: { value: new THREE.Matrix4() }, was: { value: new THREE.Matrix4() }, subj: { value: new THREE.Vector3() }, look: { value: new THREE.Vector2() }, zoom: { value: new THREE.Vector4(0.5, 0.5, 0, 0) }, px: { value: new THREE.Vector2() }, seed: { value: 0 } }, vertexShader: QUAD, depthTest: false, depthWrite: false,
      fragmentShader: `uniform sampler2D tDiffuse,tZ,tMask; uniform mat4 toWorld,was; uniform vec3 subj; uniform vec2 look,px; uniform vec4 zoom; uniform float seed; varying vec2 vUv;
        vec2 moved(vec2 u,float m){ float z=min(texture2D(tZ,u).r,4000.); vec4 w=toWorld*vec4((u*2.-1.)*look*z,-z,1.); vec4 q=was*vec4(w.xyz-subj*m,1.); return u-(q.xy/max(q.w,.01)*.5+.5); }
        void main(){ float me=texture2D(tMask,vUv).r; vec2 v=moved(vUv,me)+(vUv-zoom.xy)*zoom.z; float l=length(v/px); 
          float cap=.16/max(length(v),1e-6); v*=min(1.,cap); vec2 ca=(vUv-zoom.xy)*zoom.w;
          if(l<.7 && abs(zoom.w)<1e-5){ gl_FragColor=texture2D(tDiffuse,vUv); return; }
          float n=fract(52.9829189*fract(dot(gl_FragCoord.xy+seed*5.588238,vec2(.06711056,.00583715)))); vec3 sum=vec3(0.), ws=vec3(0.); float split=step(1e-5,abs(zoom.w));
          for(int i=0;i<N;i++){ float t=(float(i)+n)/float(N)-.5; vec2 u=clamp(vUv+v*t+ca*t*2.,px*.5,1.-px*.5); vec3 k=mix(vec3(1.),clamp(vec3(t*4.,1.4-abs(t)*5.,-t*4.),0.,1.)+.04,split);
            float o=texture2D(tMask,u).r; k*=mix(1.,.04,clamp(abs(o-me)*1.2,0.,1.)); sum+=texture2D(tDiffuse,u).rgb*k; ws+=k; }
          gl_FragColor=vec4(sum/ws,1.); }` }));
  }
  render(r, write, read) {
    const u = this.q.material.uniforms, c = camera, tan = Math.tan((c.fov * Math.PI) / 360);
    u.tDiffuse.value = read.texture; u.tZ.value = keep.rt.texture; u.tMask.value = mask.texture; u.toWorld.value.copy(c.matrixWorld); u.look.value.set(tan * c.aspect, tan);
    u.was.value.multiplyMatrices(this.old.projectionMatrix, this.old.matrixWorldInverse); u.subj.value.set(...this.subject); u.zoom.value.set(...this.zoom); u.px.value.set(1 / size[0], 1 / size[1]);
    r.setRenderTarget(this.renderToScreen ? null : write); this.q.render(r);
  }
}
let keep, lens, motion;
const setCam = (cam, c) => { cam.fov = c.f || 70; cam.aspect = camera.aspect; cam.near = camera.near; cam.far = camera.far; cam.position.set(...c.p); cam.up.set(0, 1, 0); cam.lookAt(...c.l); if (c.roll) cam.rotateZ((c.roll * Math.PI) / 180); cam.updateProjectionMatrix(); cam.updateMatrixWorld(); cam.matrixWorldInverse.copy(cam.matrixWorld).invert(); };
// d: { world, size, focus, shadow, lamps, env }
window.open3 = async (d) => {
  if (!keep) {
    if (d.lamps) while (lamps.children.length > d.lamps) lamps.remove(lamps.children[lamps.children.length - 1]);
    const n = lamps.children.length;
    for (let i = glows.children.length; i < (d.glows || 5); i++) glows.add(new THREE.PointLight(0xffffff, 0, 10, 1.4));
    await window.loadFilm({ ...d, frames: [] });
    for (let i = lamps.children.length; i < Math.min(n, d.lamps || 7); i++) lamps.add(new THREE.PointLight(0xffffff, 0, 10, 1.6));
    keep = new KeepDepth(size[0], size[1]); lens = new Lens(); motion = new Motion();
    composer.insertPass(keep, 1); // straight behind the picture itself
    composer.insertPass(lens, composer.passes.indexOf(corners) + 1);
    composer.addPass(motion);
  } else { stood = null; was = ""; d.world.size = size; window.load(d.world); film = { ...d, frames: [] }; }
  if (d.env) window.setEnv({ ...d.world.env, ...d.env });
  sun.shadow.mapSize.set(d.sharp || 3072, d.sharp || 3072); if (sun.shadow.map) { sun.shadow.map.dispose(); sun.shadow.map = null; }
  return true;
};
window.paint = (f, cam, old, o = {}) => {
  film.frames = [f]; film.focus = o.focus || film.focus; film.shadow = o.shadow || film.shadow;
  setCam(motion.old, old || cam);
  motion.subject = o.subject || [0, 0, 0]; motion.zoom = o.zoom || [0.5, 0.5, 0, 0]; motion.q.material.uniforms.seed.value = o.seed || 0;
  lens.enabled = !!o.dof; if (o.dof) { const u = lens.q.material.uniforms; u.focus.value = o.dof[0]; u.power.value = o.dof[1]; u.most.value = o.dof[2] * size[1] / 1080; }
  if (o.exposure !== undefined) finish.uniforms.tone.value.w = 2 ** o.exposure;
  if (o.grass) { camera.position.set(...cam.p); const dir = new THREE.Vector3(cam.l[0] - cam.p[0], cam.l[1] - cam.p[1], cam.l[2] - cam.p[2]).normalize(); growGrass(camera.position, dir); }
  window.draw(0, cam);
};
window.take = (q) => canvas.toDataURL("image/jpeg", q || 0.95);
window.ready3 = true;
