local _,W=...
local P={queue={}}
W.pouches=P
local function snapshot()
    local s={gold=W.try(GetMoney)}
    if not W.int(s.gold,0,1e14) then return end
    for _,tier in ipairs(W.tiers) do
        local n=W.try(C_Item and C_Item.GetItemCount or GetItemCount,W.rewards[tier].pouch,false)
        if not W.int(n,0) then return end
        s[tier]=n
    end
    return s
end
function P.reset()
    P.before=W.db.detect and snapshot() or nil
    P.timer,P.changes,P.loot,P.blocked,P.opened=nil,0,0,false,nil
end
function P.detect(a,b,changes,loot,blocked,opened)
    if not a or not b or blocked then return end
    local tier
    for _,t in ipairs(W.tiers) do
        local diff=a[t]-b[t]
        if diff~=0 then
            if tier or diff~=1 then return end
            tier=t
        end
    end
    local cash=b.gold-a.gold
    if not tier or not W.int(cash,1,W.rewards[tier].max) then return end
    return tier,cash,changes==1 and loot==1 and opened==tier
end
local function settle(ticket)
    if P.timer~=ticket or not W.db.detect then return end
    local t,n,clear=P.detect(P.before,snapshot(),P.changes,P.loot,P.blocked,P.opened)
    P.reset()
    if not t then return end
    if clear then
        W.observe(W.db,t,n)
        W.note(t.." pouch recorded, "..W.money(n)..".")
    elseif #P.queue<30 then
        P.queue[#P.queue+1]={tier=t,amount=n}
        W.note("Possible "..t.." pouch, "..W.money(n)..". Review in /writ settings.")
    end
    if W.visible() then W.refresh(); W.draw() end
end
function P.event(event)
    if event=="PLAYER_ENTERING_WORLD" or event=="PLAYER_LOGIN" then P.reset(); return end
    if not W.db.detect or not P.before then return end
    if event=="PLAYER_MONEY" then P.changes=P.changes+1
    elseif event=="CHAT_MSG_MONEY" then P.loot=P.loot+1
    elseif event~="BAG_UPDATE_DELAYED" then P.blocked=true end
    if W.atAH or W.bankOpen or P.interacting then P.blocked=true end
    if P.timer then return end
    local ticket={}
    P.timer=ticket
    C_Timer.After(0.6,function() settle(ticket) end)
end
function P.review(accept)
    local entry=table.remove(P.queue,1)
    if entry and accept then W.observe(W.db,entry.tier,entry.amount) end
end
-- Observe the user's own click. A single bag decrease and money delta alone
-- cannot identify the source of income. Without this signal, ask first.
function P.install()
    local bag=C_Container
    if not hooksecurefunc or not bag or not bag.UseContainerItem or not bag.GetContainerItemID then return end
    W.try(hooksecurefunc,bag,"UseContainerItem",function(bagID,slot)
        if not W.db.detect or not P.before then return end
        local item=W.try(bag.GetContainerItemID,bagID,slot)
        for _,tier in ipairs(W.tiers) do
            if item==W.rewards[tier].pouch then
                if P.opened then P.blocked=true end
                P.opened=tier
                P.event("BAG_UPDATE_DELAYED")
                return
            end
        end
    end)
end
