-- Engine-independent policy. No inventory mutation or game-global references.
local P = {}
P.groups = {
    {id='bandages', label='Bandages', target=4, types={['Base.Bandage']=true,['Base.BandageDirty']=false,['Base.RippedSheets']=true}},
    {id='batteries', label='Batteries', target=2, types={['Base.Battery']=true}},
    {id='nails', label='Loose nails', target=50, types={['Base.Nails']=true}},
    {id='cans', label='Sealed canned food', target=4, types={['Base.TinnedBeans']=true,['Base.CannedCorn']=true,['Base.CannedPeas']=true,['Base.CannedTomato']=true,['Base.CannedSardines']=true,['Base.TinnedSoup']=true,['Base.TunaTin']=true}}
}
function P.clamp(value, fallback)
    value=tonumber(value)
    if not value or value~=value or value==math.huge or value==-math.huge then return fallback or 0 end
    return math.max(0,math.min(999,math.floor(value)))
end
function P.state(saved)
    local state={version=1,targets={}}
    for _,g in ipairs(P.groups) do
        local old=type(saved)=='table' and type(saved.targets)=='table' and saved.targets[g.id] or nil
        state.targets[g.id]=P.clamp(old,g.target)
    end
    return state
end
function P.status(count,target)
    if target<=0 then return 'off',0 end
    local deficit=math.max(0,target-count)
    return deficit>0 and 'low' or 'ready',deficit
end
-- Adapter supplies read-only operations; visited containers avoid cycles or shared references.
function P.scan(root, adapter)
    local counts={}; for _,g in ipairs(P.groups) do counts[g.id]=0 end
    local visited={}; local clipped=false
    local function visit(container,depth)
        if not container or visited[container] then return end
        if depth>32 then clipped=true; return end
        visited[container]=true
        for _,item in ipairs(adapter.items(container)) do
            local kind=adapter.kind(item)
            for _,g in ipairs(P.groups) do if g.types[kind] then counts[g.id]=counts[g.id]+1 end end
            local nested=adapter.child(item)
            if nested then visit(nested,depth+1) end
        end
    end
    visit(root,0); return counts,clipped
end
return P
