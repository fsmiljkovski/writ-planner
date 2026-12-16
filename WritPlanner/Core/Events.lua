local name,W=...
local frame=CreateFrame("Frame")
local pending
local function dirty()
    if pending or not W.db or not W.visible() then return end
    pending=true
    C_Timer.After(0.3,function()
        pending=false
        if W.visible() then W.refresh(); W.draw() end
    end)
end
local function init()
    W.db,W.char=W.restore(WritPlannerDB,WritPlannerChar)
    WritPlannerDB,WritPlannerChar=W.db,W.char
    SLASH_WRITPLANNER1="/writplanner"
    SLASH_WRITPLANNER2="/writ"
    SLASH_WRITPLANNER3="/writs"
    SlashCmdList.WRITPLANNER=W.open
    W.installTips()
end
local function bank()
    if W.bankOpen and W.char then W.Character.inventory(W.char,"Live bank",true) end
end
frame:SetScript("OnEvent",function(_,event,arg)
    if event=="ADDON_LOADED" then
        if arg==name then init() end
        if arg=="Auctionator" and W.db then W.AH.listen(dirty); dirty() end
        return
    end
    if not W.db then return end
    if event=="PLAYER_LOGIN" then W.minimap(); W.AH.listen(dirty)
    elseif event=="QUEST_TURNED_IN" then
        local r=W.byQuest[arg]
        if r then
            local id=r.id
            W.char.completed[id]=true
            W.char.selected[id],W.char.lock[id],W.char.check[id],W.char.override[id]=nil,nil,nil,nil
        end
    elseif event=="BANKFRAME_OPENED" then W.bankOpen=true; C_Timer.After(0.2,bank)
    elseif event=="BANKFRAME_CLOSED" then W.bankOpen=false
    elseif event=="PLAYERBANKSLOTS_CHANGED" or (event=="BAG_UPDATE_DELAYED" and W.bankOpen) then bank()
    elseif event=="AUCTION_HOUSE_SHOW" then W.atAH=true
    elseif event=="AUCTION_HOUSE_CLOSED" then W.atAH=false
    elseif event=="ITEM_DATA_LOAD_RESULT" or event=="GET_ITEM_INFO_RECEIVED" then
        if W.requested[arg]~=true then return end
        W.requested[arg]="loaded"
        if W.visible() and not W.redraw then
            W.redraw=true
            C_Timer.After(0.2,function() W.redraw=nil; W.draw() end)
        end
        return
    elseif event=="TRAIT_CONFIG_UPDATED" or event=="PLAYER_ENTERING_WORLD" then W.Character.cachedRank=nil
    elseif event=="PLAYER_MONEY" and not W.char.useGold then return
    elseif event=="DISPLAY_SIZE_CHANGED" or event=="UI_SCALE_CHANGED" then if W.ui.frame then W.ui.applySize() end end
    dirty()
end)
for _,event in ipairs({"ADDON_LOADED","PLAYER_LOGIN","PLAYER_ENTERING_WORLD","BAG_UPDATE_DELAYED",
    "QUEST_TURNED_IN","QUEST_ACCEPTED","QUEST_LOG_UPDATE","UPDATE_FACTION","PLAYER_LEVEL_UP",
    "BANKFRAME_OPENED","BANKFRAME_CLOSED","PLAYERBANKSLOTS_CHANGED","AUCTION_HOUSE_SHOW",
    "AUCTION_HOUSE_CLOSED","GET_ITEM_INFO_RECEIVED","ITEM_DATA_LOAD_RESULT","PLAYER_MONEY",
    "TRAIT_CONFIG_UPDATED","DISPLAY_SIZE_CHANGED","UI_SCALE_CHANGED"}) do
    local ok=pcall(frame.RegisterEvent,frame,event)
    if not ok and event=="ADDON_LOADED" then error("Writ Planner: event registration failed") end
end
