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
function CreateFrame(_,name,parent)
    local f=setmetatable({scripts={},visible=true,parent=parent},{__index=F})
    if name then _G[name]=f end
    return f
end
F.CreateTexture=CreateFrame; F.CreateFontString=CreateFrame
F.CreateMaskTexture=CreateFrame
function F:AddMaskTexture(mask) self.mask=mask end
function F:GetParent() return self.parent end
function F:SetPoint(_,_,_,x,y) self.x,self.y=x,y end
function F:GetFrameLevel() return 2 end
F.SetFrameLevel=noop
function F:GetEffectiveScale() return .75 end
function F:GetCenter() return 500,400 end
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
Minimap:SetSize(160,160)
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
do
    local b=U.mini
    local function near(a,n) assert(math.abs(a-n)<0.01,tostring(a).." vs "..n) end
    assert(b:GetParent()==U.mount and U.mount:GetParent()==Minimap and not b.scripts.OnUpdate)
    near(b.x,-83/math.sqrt(2)); near(b.y,-83/math.sqrt(2))
    GetCursorPosition=function() return 600*.75,400*.75 end
    b.scripts.OnMouseDown(b)
    b.scripts.OnDragStart(b)
    near(b.x,83); near(b.y,0)
    GetCursorPosition=function() return 500*.75,300*.75 end
    b.scripts.OnUpdate(b)
    b.scripts.OnDragStop(b)
    near(b.x,0); near(b.y,-83)
    b.scripts.OnClick(b,"LeftButton")
    assert(not W.visible() and not b.scripts.OnUpdate)
    assert(W.restore(W.copy(W.db)).miniAngle==270)
    assert(W.restore({miniAngle="bad"}).miniAngle==225)
    GetMinimapShape=function() return "SQUARE" end
    Minimap:SetSize(200,200)
    Minimap.scripts.OnSizeChanged(Minimap)
    near(b.y,-103)
    W.open("reseticon")
    near(b.x,-103); near(b.y,-103)
    b.scripts.OnMouseDown(b); b.scripts.OnClick(b,"RightButton")
    assert(U.tab==5 and W.visible())
    button("Movable",true)
    b.scripts.OnDragStart(b)
    assert(W.db.miniLocked and not b.scripts.OnUpdate)
    button("Locked",true)
    assert(not b:IsShown())
    W.open("reseticon")
    assert(b:IsShown() and W.db.mini and not W.db.miniLocked)
    b.scripts.OnMouseDown(b); b.scripts.OnClick(b,"LeftButton")
    assert(not W.visible())
    U.tab=1; GetMinimapShape=nil; GetCursorPosition=nil
    print("Minimap drag, lock, hide, reset, click, square, resize and saved angle passed")
end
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
assert(not W.char.selected[old.r.id] and W.model.total.count==n-1 and not W.model.changed)
exported=nil; W.export(false); assert(exported)
button("Settings",true); capture("Settings")
-- Reproduce the player's header sequence on the real catalog, including pagination.
button("All Writs",true); button("Clear",true)
button("Zone",true); button("Value",true)
local list=U.sorted()
for i=2,#list do
    local a,b=list[i-1],list[i]
    assert(a.zone<b.zone or a.zone==b.zone and W.valueBefore(a,b))
end
assert(W.db.byZone and W.db.sort=="rec" and not W.db.desc)
button("Ungroup",true); assert(not W.db.byZone)
button("All zones  >",true); capture("Zone filter")
local firstZone
for i=1,U.used.button do
    local txt=U.pool.button[i].label.text
    if txt:match(" %(%d+%)$") then firstZone=txt; break end
end
assert(firstZone); button(firstZone,true)
assert(U.zone~="All zones" and W.db.sort=="rec" and W.db.desc==false)
local filtered=U.sorted()
assert(#filtered==tonumber(firstZone:match("%((%d+)%)$")))
for _,v in ipairs(filtered) do assert(v.zone==U.zone) end
button("Clear",true)
button("Compare",true); assert(W.compare,W.analysisError); capture("Compare")
for _,p in ipairs(W.compare) do assert(p.total.rep>=1600) end
button("Use plan",true); assert(U.tab==3 and W.model.total.up==W.compare[1].total.up)
button("Milestones",true); assert(W.milestones,W.analysisError); capture("Milestones")
local goal=W.milestones[2]
assert(goal.name=="Honored" and goal.goal==1600 and goal.total)
local cost=goal.total.up
button("Plan",true); assert(U.tab==3 and W.db.target=="Honored" and W.model.total.up==cost)
button("Delivery",true); button("View",true); assert(U.zoneFocus)
capture("Zone checklist"); button("All zones",true); assert(not U.zoneFocus)
button("Shopping",true); capture("Shopping")
local id=W.model.list[1].id
local unrelated
for _,x in ipairs(W.model.rows) do
    if x.s.eligible and not W.char.selected[x.r.id] then unrelated=x.r.id; break end
end
W.char.prices[unrelated]=43210; W.refresh()
assert(W.model.advisory and not W.model.changed)
exported=nil; W.export(false); assert(exported)
W.char.prices[id]=W.model.listByID[id].quote.value+1; W.refresh(); W.draw()
assert(W.model.changed and W.model.listByID[id].warning=="Over plan")
exported=nil; W.export(false); assert(not exported)
button("Accept prices",true); assert(not W.model.changed)
local paid=W.model.listByID[id].row.r.id
assert(W.purchase(id,1,1234,true))
W.refresh(); W.draw()
assert(W.model.ctx.pending==1 and W.model.ctx.spent==1234 and W.model.listByID[id].buy==0)
assert(W.model.opt.lock[paid] and not W.model.changed)
stock[id]=(stock[id] or 0)+1
fire("BAG_UPDATE_DELAYED"); flush(); assert(W.model.ctx.pending==0)
button("Recalculate",true); assert(W.char.selected[paid])
button("Shopping",true); button("Buy/craft",true); assert(U.craftID)
local item=W.byID[U.craftID].item
C_TradeSkillUI={GetAllRecipeIDs=function() return {12345} end,
    GetRecipeInfo=function() return {learned=true} end,
    GetRecipeSchematic=function() return {quantityMin=1,outputItemID=item,
        reagentSlotSchematics={{quantityRequired=3,required=true,reagents={{itemID=511}}}}} end}
fire("TRADE_SKILL_SHOW"); flush()
assert(W.char.recipes[item]); capture("Crafting")
button("Vendor",true); U.prompt.box:SetText("11s"); U.prompt.ok.scripts.OnClick()
assert(W.char.vendor[511]==1100)
C_TradeSkillUI=nil; button("< Back",true)
fire("AUCTION_HOUSE_CLOSED"); flush()
stock[284584]=2
local money=130000
GetMoney=function() return money end
fire("PLAYER_ENTERING_WORLD"); flush()
local n=W.db.obs.Journeyman.n
money=money+1400; fire("PLAYER_MONEY"); flush(); assert(W.db.obs.Journeyman.n==n)
stock[284584]=1; money=money+3700
fire("BAG_UPDATE_DELAYED"); fire("PLAYER_MONEY"); flush()
assert(W.db.obs.Journeyman.n==n and #W.pouches.queue==1)
button("Settings",true); button("Confirm",true)
assert(W.db.obs.Journeyman.n==n+1 and #W.pouches.queue==0)
local hook
C_Container={GetContainerItemID=function() return 284584 end,UseContainerItem=noop}
hooksecurefunc=function(_,_,fn) hook=fn end
W.pouches.install(); hook(0,1)
stock[284584]=0; money=money+3400
fire("PLAYER_MONEY"); fire("CHAT_MSG_MONEY"); fire("BAG_UPDATE_DELAYED"); flush()
assert(W.db.obs.Journeyman.n==n+2 and #W.pouches.queue==0)
C_Container=nil; hooksecurefunc=nil
W.char.paid={}; W.refresh()

for _,objective in ipairs(W.objectives) do
    print("Solving",objective,math.floor(collectgarbage("count")))
    W.db.objective=objective; W.char.budget=175000
    W.refresh(); W.solve(false); flush()
    assert(not W.job and W.report and W.model.total.up<=175000,objective)
end
W.open(""); assert(not W.visible())
cb(); fire("BAG_UPDATE_DELAYED"); flush(); assert(not W.job)
faction="Horde"; Auctionator=nil; W.char=select(2,W.restore()); W.open("all"); flush()
assert(W.model.known==0 and not W.char.completed[old.r.id] and W.model.ctx.info.id==2587)
W.char.budget=100000; W.char.selected[264037]=true; W.refresh()
assert(W.model.unconfirmed)
W.export(false); assert(W.status:find("Cannot verify budget"))
W.char.budget=nil; W.char.selected[264037]=nil; W.refresh()
for _,size in ipairs({{820,530},{1280,900}}) do
    U.frame:SetSize(size[1],size[2])
    for i=1,8 do U.open(i); flush(); capture("Tab "..i) end
    U.show(264011); U.returnToList()
end
print("Mock client passed: both factions, eight views, details, 6 objectives, list export, turn-in, resize, no provider")
