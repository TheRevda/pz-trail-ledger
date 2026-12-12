local P=dofile(arg[1]); local n=0
local function check(value,label) assert(value,label); n=n+1 end
local function item(kind,child) return {kind=kind,child=child} end
local adapter={items=function(c) return c end,kind=function(i) return i.kind end,child=function(i) return i.child end}
local bag={item('Base.Battery'),item('Base.Bandage')}; local root={item('Base.Nails'),item('Base.Bag',bag),item('Base.Unknown')}
local counts=P.scan(root,adapter)
check(counts.bandages==1 and counts.batteries==1 and counts.nails==1,'nested bag counts')
root[#root+1]=item('Base.OtherBag',bag); check(P.scan(root,adapter).batteries==1,'shared container visited once')
bag[#bag+1]=item('Base.Cycle',root); check(P.scan(root,adapter).nails==1,'cycle is safe')
check(P.status(4,4)=='ready','exact target ready'); check(P.status(0,0)=='off','disabled target'); local s,d=P.status(2,4); check(s=='low' and d==2,'shortfall')
check(P.clamp(-3)==0 and P.clamp(10000)==999,'bounds'); check(P.clamp('bad',7)==7,'invalid target fallback'); check(P.clamp(0/0,8)==8,'NaN fallback')
local state=P.state({targets={bandages=0,batteries=99999,nails=-8,cans='oops'}})
check(state.targets.bandages==0 and state.targets.batteries==999 and state.targets.nails==0 and state.targets.cans==4,'save recovery')
local dirty=P.scan({item('Base.BandageDirty'),item('Base.RippedSheets')},adapter); check(dirty.bandages==1,'dirty bandage excluded')
local deep={}; local cursor=deep
for i=1,35 do local next={}; cursor[1]=item('Base.Bag',next); cursor=next end
local _,clipped=P.scan(deep,adapter); check(clipped,'depth budget reported')
check(#root==4 and #bag==3,'scan never changes inventory')
print('PASS '..n..' Lua policy assertions')
