require 'ISUI/ISCollapsableWindow'
require 'ISUI/ISButton'
local Policy=require 'TrailLedger/Policy'
local adapter=require 'TrailLedger/Inventory'
TrailLedgerWindow=ISCollapsableWindow:derive('TrailLedgerWindow')
local C={r=.36,g=.81,b=.70}; local G={r=.94,g=.73,b=.36}
local function T(key) return getText('UI_TrailLedger_'..key) end
function TrailLedgerWindow:new(player)
    local o=ISCollapsableWindow.new(self,160,140,720,458)
    o.player=player; o.title=T('Title'); o.resizable=false; o.backgroundColor={r=.045,g=.075,b=.09,a=.98}
    o.state=Policy.state(player:getModData().TheRevdaTrailLedger); player:getModData().TheRevdaTrailLedger=o.state
    o.counts={}; o.onlyLow=false; o.lastScan=-1; return o
end
function TrailLedgerWindow:createChildren()
    ISCollapsableWindow.createChildren(self)
    local function button(x,y,w,text,fn)
        local b=ISButton:new(x,y,w,26,text,self,fn); b:initialise(); self:addChild(b); return b
    end
    self.refreshButton=button(560,48,140,T('Refresh'),function() self:scan() end)
    self.filter=button(20,388,220,T('FilterAll'),function() self.onlyLow=not self.onlyLow; self.filter:setTitle(self.onlyLow and T('FilterLow') or T('FilterAll')) end)
    self.adjust={}
    for i,g in ipairs(Policy.groups) do
        local y=150+(i-1)*54
        local minus=button(506,y,34,'-',function() self.state.targets[g.id]=math.max(0,self.state.targets[g.id]-1) end)
        local plus=button(646,y,34,'+',function() self.state.targets[g.id]=math.min(999,self.state.targets[g.id]+1) end)
        self.adjust[i]={minus,plus}
    end
    self:scan()
end
function TrailLedgerWindow:scan()
    if not self.player or self.player:isDead() then return end
    self.counts,self.clipped=Policy.scan(self.player:getInventory(),adapter)
    self.lastScan=getTimestampMs()
end
function TrailLedgerWindow:update()
    ISCollapsableWindow.update(self)
    if self:isVisible() and getTimestampMs()-self.lastScan>=2000 then self:scan() end
end
function TrailLedgerWindow:prerender()
    ISCollapsableWindow.prerender(self)
    if self.isCollapsed then return end
    self:drawText(T('Heading'),20,46,C.r,C.g,C.b,1,UIFont.Large)
    self:drawText(T('Scope'),20,88,.65,.73,.74,1,UIFont.Small)
    self:drawText(T('Resource'),24,121,.65,.73,.74,1,UIFont.Small)
    self:drawText(T('Carried'),288,121,.65,.73,.74,1,UIFont.Small)
    self:drawText(T('Need'),394,121,.65,.73,.74,1,UIFont.Small)
    self:drawText(T('Target'),560,121,.65,.73,.74,1,UIFont.Small)
    for i,g in ipairs(Policy.groups) do
        local y=148+(i-1)*54; local count=self.counts[g.id] or 0; local target=self.state.targets[g.id]
        local status,deficit=Policy.status(count,target); local shown=not self.onlyLow or status=='low'
        for _,b in ipairs(self.adjust[i]) do b:setVisible(shown) end
        if shown then
            local color=status=='low' and G or C
            self:drawRect(20,y,680,43,.65,.08,.14,.17)
            self:drawText(T(g.id),30,y+11,1,1,1,1,UIFont.Small)
            self:drawText(tostring(count),300,y+11,1,1,1,1,UIFont.Small)
            self:drawText(status=='off' and '—' or tostring(deficit),410,y+11,color.r,color.g,color.b,1,UIFont.Small)
            self:drawTextCentre(tostring(target),592,y+11,color.r,color.g,color.b,1,UIFont.Small)
        end
    end
    self:drawText(self.clipped and T('DepthWarning') or T('Footer'),20,432,.65,.73,.74,1,UIFont.Small)
end
local instances={}
local function open(player)
    if not player or player:isDead() then return end
    local id=player:getPlayerNum(); local old=instances[id]
    if old and old.player~=player then old:removeFromUIManager(); old=nil end
    if not old then
        old=TrailLedgerWindow:new(player); old:initialise(); old:addToUIManager(); instances[id]=old; old:setVisible(true)
    else old:setVisible(not old:isVisible()) end
    old:scan(); old:bringToTop()
end
-- A right-click entry remains available when another mod binds F8.
Events.OnFillWorldObjectContextMenu.Add(function(index,context,objects,test)
    if test then return end
    local player=getSpecificPlayer(index)
    if player then context:addOption(T('Open'),player,open) end
end)
Events.OnKeyPressed.Add(function(key)
    if key==Keyboard.KEY_F10 then open(getSpecificPlayer(0)) end
end)
Events.OnGameBoot.Add(function() print('[TrailLedger] client UI registered; policy groups='..#Policy.groups) end)
