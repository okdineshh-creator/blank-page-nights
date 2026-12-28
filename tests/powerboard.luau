--!strict
-- Exercise exact nearby scores, the order of huge powers, old owner records and reconnects.
-- All stores and identities are simulated.
local H = require("./harness")
local check,done = H.checks("powerboard")
local stores = {}
local function start(job)
	local sim = H.server({owner=101,jobId=job,stores=stores,quiet=true,strict=false,flags={IsStudio=false}})
	local path="ServerScriptService/Server/Systems/"
	return sim,sim:need(path.."Boards"),sim:need(path.."People")
end
local sim,B,P=start("power1")
local fmt=sim:need("ReplicatedStorage/Shared/Util/Fmt")
local prev=-1
for _,v in {1,2,999,1000,1e9,1e9+1,1e12,1e12+1,1e12+2,1e15,2^52-1,2^52,2^53,1e22,1e66,1e99,5e205,1e300} do
	local k=B.powerKey(v)
	local back=B.powerValue(k)
	check("ordered finite integer "..v,k==math.floor(k) and k>prev and k<2^53,k)
	check("round trip "..v,if v<=2^52 then back==v else math.abs(back/v-1)<3e-13,back)
	prev=k
end
check("familiar suffixes and boundaries",fmt.number(999999999999)=="999B" and fmt.number(1e9)=="1B" and fmt.number(1.25e12)=="1.2T" and fmt.number(1e300)=="1e300")
check("invalid input cannot rank",B.powerKey(0/0)==0 and B.powerKey(math.huge)==0 and B.powerKey(-1)==0)
local a=sim:join("A",101)
local b=sim:join("B",102)
sim:run(1)
local function setup(who,value)
	local p=P.get(who)
	p.profile.book,p.profile.clan,p.profile.powerBest="matchbook","lanternMoths",value
	P.changed(p)
end
setup(a,1e12+1)
setup(b,1e12)
P.get(a).profile.stats.tested=1
local sent
local function watch(s,who) -- the last lists on this player's phone
	table.insert(s.taps,function(p,name,data) if name=="Boards" and p==who then sent=data end end)
end
watch(sim,a)
B.show(a)
check("marked owner appears immediately in true order",sent and sent.power[1].id==101 and sent.power[2].id==102 and sent.mine.power.rank==1)
B.write(P.get(a))
B.write(P.get(b))
sim:run(2)
local later,board,people=start("power2")
local viewer=later:join("C",103)
watch(later,viewer)
later:run(2)
board.show(viewer)
check("new server keeps adjacent trillion scores distinct",sent and #sent.power>=2 and sent.power[1].id==101 and sent.power[1].value==1e12+1 and sent.power[2].value==1e12)
check("no unexpected runtime errors",#sim.errors==0 and #later.errors==0,sim.errors[1] or later.errors[1])
done()
