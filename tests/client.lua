-- Run after tests/run.lua in the same interpreter.
local W=assert(WritTest)
local queue,events,shown,stock,completed={},{},{},{},{}
local function flush()
    local n=0
    while #queue>0 do
        n=n+1; assert(n<3000,"timer loop")
        table.remove(queue,1)()
    end
end
C_Timer={After=function(_,fn) queue[#queue+1]=fn end}
SlashCmdList={}; UISpecialFrames={}
local function noop() end
local F={}
local methods={"SetScrollChild","SetVerticalScroll","SetWordWrap","SetJustifyV","SetFont","SetTextColor","SetJustifyH","SetColorTexture","SetAllPoints",
    "SetPoint","ClearAllPoints","SetFrameStrata","SetClampedToScreen","SetMovable","SetResizable","EnableMouse","RegisterForDrag",
    "EnableMouseWheel","SetNormalTexture","SetHighlightTexture","SetResizeBounds","SetAutoFocus","SetTextInsets","SetFontObject",
    "SetWidth","SetTexture","SetTexCoord","SetMaxLetters","SetMultiLine","SetFocus","ClearFocus","HighlightText","RegisterForClicks",
    "SetOwner","AddLine","AddDoubleLine"}
for _,s in ipairs(methods) do F[s]=noop end
function CreateFrame(_,name)
    local f=setmetatable({scripts={},visible=true},{__index=F})
    if name then _G[name]=f end
    return f
end
F.CreateTexture=CreateFrame; F.CreateFontString=CreateFrame
function F:SetScript(k,v) self.scripts[k]=v end
F.HookScript=F.SetScript
function F:RegisterEvent(k) events[k]=self end
function F:SetSize(w,h) assert(w>0 and h>0); self.w=w; self.h=h end
function F:GetWidth() return self.w end
function F:GetHeight() return self.h end
function F:SetScale(v) self.scale=v end
function F:GetScale() return self.scale end
function F:SetText(v) self.text=v end
function F:GetText() return self.text or "" end
function F:Show() self.visible=true end
function F:Hide()
    if self.visible and self.scripts.OnHide then self.scripts.OnHide(self) end
    self.visible=false
end
function F:SetShown(v) if v then self:Show() else self:Hide() end end
function F:IsShown() return self.visible end
UIParent=CreateFrame(); UIParent:SetSize(1500,900)
Minimap=CreateFrame(); GameTooltip=CreateFrame()
local function fire(event,a)
    local f=events[event]
    f.scripts.OnEvent(f,event,a)
end
local faction="Alliance"
UnitFactionGroup=function() return faction end
UnitLevel=function() return 60 end
GetMoney=function() return 130000 end
GetItemCount=function(id) return stock[id] or 0 end
GetItemInfo=function(id) return W.itemNames[id],"item:"..id,nil,nil,nil,nil,nil,nil,nil,134402 end
C_Reputation={GetFactionDataByID=function(id)
    assert(id==(faction=="Alliance" and 2586 or 2587)); return {currentStanding=7400}
end}
C_Traits={GetConfigIDBySystemID=function() return 5 end,GetConfigInfo=function() return {treeIDs={1}} end,
    GetTreeNodes=function() return {4} end,GetNodeInfo=function() return {entryIDs={3},currentRank=2} end,
    GetEntryInfo=function() return {definitionID=7} end,GetDefinitionInfo=function() return {spellID=1225485} end}
C_QuestLog={IsQuestFlaggedCompleted=function(q) return completed[q] or false end,
    GetLogIndexForQuestID=function(q) if q==94248 then return 1 end end,
    ReadyForTurnIn=function(q) return q==94248 end}
local cb,exported
Auctionator={API={v1={
    GetAuctionPriceByItemID=function(_,id) return (id*113%8621)+2200 end,
    GetAuctionAgeByItemID=function() return 0 end,
    RegisterForDBUpdate=function(_,f) cb=f end,
    ConvertToSearchString=function(_,term) return term.searchString..":"..term.quantity end,
    CreateShoppingList=function(_,name,t) exported={name=name,terms=t} end,
    MultiSearchExact=function(_,names) shown=names end,
}}}
local U=W.ui
local function button(text,click)
    for i=1,U.used.button do
        local f=U.pool.button[i]
        if f.label.text==text then
            if click then f.scripts.OnClick(f,"LeftButton"); flush() end
            return f
        end
    end
    error("Missing control "..text)
end
local function capture(name)
    print("View",name,math.floor(collectgarbage("count")))
    if WRIT_PREVIEW then WRIT_PREVIEW(name,U) end
end
assert(loadfile("WritPlanner/Core/Events.lua"))("WritPlanner",W)
fire("ADDON_LOADED","WritPlanner"); fire("PLAYER_LOGIN")
assert(cb and SLASH_WRITPLANNER1=="/writplanner")
local blue=W.byQuest[94248]
stock[blue.item]=1
for i=1,16 do completed[W.writs[i].quest]=true end
for _,tier in ipairs(W.tiers) do
    for _,value in ipairs({3000,3200,3500}) do W.observe(W.db,tier,value) end
end
SlashCmdList.WRITPLANNER(""); flush()
assert(W.model.done==16 and W.model.ready==1 and W.model.known==150)
assert(W.model.ctx.rank==2 and W.model.lookup[264011].rep==182)
assert(select(3,W.AH.item(8069))==134402)
assert(W.preview.total.rep>=1600 and W.preview.total.count>0)
capture("Overview")
button("All Writs",true); assert(U.pages>1); capture("All Writs")
button("Columns",true); button("Done",true)
U.search:SetText("solid shot"); button("Search",true)
button("Crafted Solid Shot",true); assert(U.detail==264037)
capture("Details")
button("Lock in plan",true); assert(W.char.lock[264037])
button("Writ price",true); U.prompt.box:SetText("2s 1c"); U.prompt.ok.scripts.OnClick()
assert(W.char.prices[264037]==201)
fire("AUCTION_HOUSE_SHOW"); flush(); button("Search item",true); assert(shown[1]=="Crafted Solid Shot")
button("Unlock",true); button("Planner",true); button("Calculate",true)
assert(W.model.total.rep>=1600 and W.model.total.count>0)
capture("Planner")
button("Auctionator",true); assert(exported and exported.name=="Writ Planner" and #exported.terms>0)
button("Copy list",true); assert(U.prompt.box:GetText():find(" x ")); U.prompt:Hide()
button("Delivery",true); capture("Delivery")
local old=W.model.plan[1]
local n=W.model.total.count
completed[old.s.q]=true
fire("QUEST_TURNED_IN",old.s.q); flush()
assert(not W.char.selected[old.r.id] and W.model.total.count==n-1 and W.model.changed)
exported=nil; W.export(false); assert(not exported)
button("Settings",true); capture("Settings")
for _,objective in ipairs(W.objectives) do
    print("Solving",objective,math.floor(collectgarbage("count")))
    W.db.objective=objective; W.char.budget=175000
    W.refresh(); W.solve(false); flush()
    assert(not W.job and W.report and W.model.total.up<=175000,objective)
end
W.open(""); assert(not W.visible())
cb(); fire("BAG_UPDATE_DELAYED"); assert(#queue==0)
faction="Horde"; Auctionator=nil; W.char=select(2,W.restore()); W.open("all"); flush()
assert(W.model.known==0 and not W.char.completed[old.r.id] and W.model.ctx.info.id==2587)
W.char.budget=100000; W.char.selected[264037]=true; W.refresh()
assert(W.model.unconfirmed)
W.export(false); assert(W.status:find("Cannot verify budget"))
W.char.budget=nil; W.char.selected[264037]=nil; W.refresh()
for _,size in ipairs({{820,530},{1280,900}}) do
    U.frame:SetSize(size[1],size[2])
    for i=1,5 do U.open(i); flush() end
    U.show(264011); U.returnToList()
end
print("Mock client passed: both factions, five views, details, 6 objectives, list export, turn-in, resize, no provider")
