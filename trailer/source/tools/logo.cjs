// logo.cjs : the title of the logo as transparent pictures (title.png, play.png) in the game's letters
const path=require("path"),fs=require("fs");let pw;for(const p of["playwright","/opt/node-tools/node_modules/playwright"]){try{pw=require(p);break}catch{}}
const T="/home/claude/trailer";
const css=`@font-face{font-family:Grenze;src:url(grenze.woff2);font-weight:100 900}html,body{margin:0;background:transparent;width:1920px;height:1080px;overflow:hidden}
svg{position:absolute;left:0;top:0}text{font-family:Grenze;paint-order:stroke fill;stroke-linejoin:round}`;
const defs=`<defs><linearGradient id="w" x1="0" y1="0" x2="0" y2="1"><stop offset="0.2" stop-color="#ffffff"/><stop offset="0.62" stop-color="#fff0cf"/><stop offset="1" stop-color="#f2c477"/></linearGradient>
<linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0.15" stop-color="#ffe9a0"/><stop offset="0.6" stop-color="#ffb531"/><stop offset="1" stop-color="#e06a10"/></linearGradient>
<filter id="sh" x="-20%" y="-30%" width="140%" height="170%"><feDropShadow dx="0" dy="10" stdDeviation="3" flood-color="#0a0614" flood-opacity="0.95"/><feDropShadow dx="0" dy="0" stdDeviation="22" flood-color="#05020c" flood-opacity="0.85"/></filter></defs>`;
const t=(x,y,s,w,fill,stroke,sw,str,extra="")=>`<text x="${x}" y="${y}" font-size="${s}" font-weight="${w}" fill="${fill}" stroke="${stroke}" stroke-width="${sw}" ${extra}>${str}</text>`;
const title=`<g filter="url(#sh)">${t(70,170,172,800,"url(#w)","#160d2c",18,"Blank Page")}${t(66,348,218,900,"url(#w)","#160d2c",20,"Nights")}${t(78,442,84,800,"url(#g)","#1c0c04",13,"Forge a Beast",'letter-spacing="3"')}</g>`;
const play=`<g filter="url(#sh)">${t(960,930,104,800,"url(#g)","#1c0c04",15,"Play now on Roblox",'text-anchor="middle"')}${t(960,1022,62,600,"#ffffff","#120a22",10,"On any device",'text-anchor="middle" letter-spacing="4"')}</g>`;
(async()=>{const b=await pw.chromium.launch({args:["--allow-file-access-from-files"]});const p=await b.newPage({viewport:{width:1920,height:1080}});
for(const[n,body]of[["title",title],["play",play]]){const f=T+"/tools/_logo_"+n+".html";fs.writeFileSync(f,`<!doctype html><meta charset="utf-8"><style>${css}</style><svg width="1920" height="1080">${defs}${body}</svg>`);
await p.goto("file://"+f);await p.evaluate(async()=>{await document.fonts.load("800 100px Grenze");await document.fonts.ready});await p.screenshot({path:T+"/out/logo_final/"+n+".png",omitBackground:true});}
await b.close();})();
