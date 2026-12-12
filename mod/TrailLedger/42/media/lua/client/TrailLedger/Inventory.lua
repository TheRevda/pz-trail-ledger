-- Read-only boundary to the Java inventory API; kept separate for native tests.
return {
    items=function(container)
        local result={}; local list=container:getItems()
        for i=0,list:size()-1 do result[#result+1]=list:get(i) end
        return result
    end,
    kind=function(item) return item:getFullType() end,
    child=function(item) if instanceof(item,'InventoryContainer') then return item:getInventory() end end
}
