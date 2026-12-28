// The small logo as a transparent picture.  node logo.cjs out.png [variant]
const path=require("path"),fs=require("fs");const pw=require("playwright");const D=__dirname,out=process.argv[2],v=process.argv[3]||"a";
const defs=`<defs>
<linearGradient id="w" x1="0" y1="0" x2="0" y2="1"><stop offset="0.18" stop-color="#ffffff"/><stop offset="0.52" stop-color="#fff3cf"/><stop offset="0.80" stop-color="#ffd05e"/><stop offset="1" stop-color="#ff9a1f"/></linearGradient>
<linearGradient id="e" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffe08a"/><stop offset="0.5" stop-color="#ff9d1c"/><stop offset="1" stop-color="#c23c06"/></linearGradient>
<filter id="soft" x="-30%" y="-40%" width="160%" height="190%"><feGaussianBlur stdDeviation="26"/></filter></defs>`;
const L={a:[["Blank Page",0,0,190],["Nights",0,196,262]],b:[["Blank Page",0,0,214],["Nights",0,176,214]]}[v];
const row=(extra,dy=0)=>L.map(([s,x,y,z])=>`<text x="${960+x}" y="${430+y+dy}" font-size="${z}" text-anchor="middle" ${extra}>${s}</text>`).join("");
let g=`<g filter="url(#soft)" opacity="0.9">${row('fill="#0d0420" stroke="#0d0420" stroke-width="70"',10)}</g>`;
for(let k=22;k>=1;k--)g+=row(`fill="#12072b" stroke="#12072b" stroke-width="46"`,k);
g+=row('fill="#1c0b40" stroke="#1c0b40" stroke-width="46"');g+=row('fill="url(#e)" stroke="url(#e)" stroke-width="24"');g+=row('fill="#2a0d18" stroke="#2a0d18" stroke-width="11"');g+=row('fill="url(#w)"');
(async()=>{const b=await pw.chromium.launch();const p=await b.newPage({viewport:{width:1920,height:1000}});
const f=path.join(D,"_logo.html");fs.writeFileSync(f,`<!doctype html><meta charset="utf-8"><style>@font-face{font-family:Grenze;src:url(grenze900.ttf);font-weight:900}html,body{margin:0;background:transparent}svg{position:absolute;left:0;top:0}text{font-family:Grenze;font-weight:900;stroke-linejoin:round}</style><svg width="1920" height="1000">${defs}<g transform="rotate(-4 960 500)">${g}</g></svg>`);
await p.goto("file://"+f);await p.evaluate(async()=>{await document.fonts.load("900 100px Grenze");await document.fonts.ready});await p.screenshot({path:out,omitBackground:true});await b.close();})();
