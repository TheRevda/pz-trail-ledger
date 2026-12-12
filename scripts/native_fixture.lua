-- TEST ONLY: copied solely into TestProfile by prepare_native_fixture.py.
-- Creates a few test items in the disposable validation survivor's inventory.
local P=require 'TrailLedger/Policy'
local A=require 'TrailLedger/Inventory'
local ran=false
print('[TrailLedgerTest] registered opt-in native fixture')
local function check(value,label)
    print('[TrailLedgerTest] '..(value and 'PASS ' or 'FAIL ')..label)
    assert(value,label)
end
Events.OnGameStart.Add(function()
    if ran then return end
    local marker=getFileReader('trail-ledger-test-profile',false)
    if not marker then return end
    local line=marker:readLine(); marker:close()
    if line~='isolated' then return end
    ran=true
    local ok,err=pcall(function()
        local player=getSpecificPlayer(0); local inv=player:getInventory()
        check(player:getModData().TheRevdaTrailLedger.targets.bandages==5,'native survivor save restored edited target 5')
        local before=P.scan(inv,A)
        local dressing=inv:AddItem('Base.Bandage')
        local battery=inv:AddItem('Base.Battery')
        local bag=inv:AddItem('Base.Bag_Schoolbag')
        check(dressing~=nil and battery~=nil and bag~=nil,'vanilla item factories resolve dressings, battery and bag')
        local nested=bag:getInventory():AddItem('Base.Battery')
        check(nested~=nil,'native bag accepts nested battery')
        local after=P.scan(inv,A)
        check(after.bandages==before.bandages+1,'native carried dressing counted')
        check(after.batteries==before.batteries+2,'native root and nested batteries counted')
        inv:Remove(dressing)
        check(P.scan(inv,A).bandages==before.bandages,'removed native item leaves scan')
        inv:AddItem(dressing)
        check(P.scan(inv,A).bandages==before.bandages+1,'returned native item reenters scan')
        local size=inv:getItems():size(); P.scan(inv,A)
        check(inv:getItems():size()==size,'production scan does not mutate native inventory')
        local can=inv:AddItem('Base.TinnedBeans')
        check(can~=nil and P.scan(inv,A).cans==before.cans+1,'sealed vanilla bean can counted')
        local view=TrailLedgerWindow:new(player); view:initialise(); view:addToUIManager(); view:setVisible(true)
        check(view.counts.batteries==after.batteries,'production UI scans native inventory')
        print('[TrailLedgerTest] RESULT failures=0')
    end)
    if not ok then print('[TrailLedgerTest] FAIL exception: '..tostring(err)) end
end)
