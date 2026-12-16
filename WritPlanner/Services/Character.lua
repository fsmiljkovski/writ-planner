local _,W=...
local C={}
W.Character=C
local function complete(q)
    local v=W.try(C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted,q)
    if v==nil then v=W.try(IsQuestFlaggedCompleted,q) end
    if v~=nil then return v==true or v==1 end
end
local function active(q)
    local log=C_QuestLog or {}
    local i=W.try(log.GetLogIndexForQuestID or GetQuestLogIndexByID,q)
    if type(i)=="number" then return i>0 end
    local v=W.try(log.IsOnQuest or IsOnQuest,q)
    return v==true or v==1
end
local function ready(q)
    local log=C_QuestLog or {}
    local v=W.try(log.ReadyForTurnIn,q)
    if v==nil then v=W.try(log.IsComplete or IsQuestComplete,q) end
    return v==true or v==1
end
function C.readRep(f)
    if not f then return end
    local d=W.try(C_Reputation and C_Reputation.GetFactionDataByID,f.id)
    local n=d and d.currentStanding
    if not n then local _,_,_,_,_,x=W.try(GetFactionInfoByID,f.id); n=x end
    if W.int(n,-42000,42999) then return math.min(n,42000) end
end
function C.rank()
    if C.cachedRank~=nil then return C.cachedRank end
    local t=C_Traits or {}
    local cid=W.try(t.GetConfigIDBySystemID,45)
    local cfg=cid and W.try(t.GetConfigInfo,cid)
    for _,tree in ipairs(cfg and cfg.treeIDs or {}) do
        for _,node in ipairs(W.try(t.GetTreeNodes,tree) or {}) do
            local data=W.try(t.GetNodeInfo,cid,node)
            for _,id in ipairs(data and data.entryIDs or {}) do
                local entry=W.try(t.GetEntryInfo,cid,id)
                local def=entry and entry.definitionID and W.try(t.GetDefinitionInfo,entry.definitionID)
                if def and def.spellID==1225485 and W.int(data.currentRank,0,5) then
                    C.cachedRank=data.currentRank
                    return C.cachedRank
                end
            end
        end
    end
end
function C.special(f)
    if not f then return {text="Faction unknown"} end
    local q=f.special
    if complete(q) then return {text="Completed"} end
    if not active(q) then
        local pre=complete(f.prerequisite)
        return {text=pre and ("Available from "..f.contact) or (pre==false and "Requires You're Hired!" or "Prerequisite unknown")}
    end
    local done=ready(q) and 3 or nil
    for _,o in ipairs(W.try(C_QuestLog and C_QuestLog.GetQuestObjectives,q) or {}) do
        if o.numRequired==3 and W.int(o.numFulfilled,0,3) then done=o.numFulfilled end
    end
    if done==nil then return {text="Accepted, progress unknown"} end
    return {text=done.."/3 at "..f.contact,need=3-done,rep=4000,returnTo=f}
end
function C.inventory(c,mode,open)
    local count=(C_Item and C_Item.GetItemCount) or GetItemCount
    local stock,bags,bank={},{},{}
    local valid=true
    for id in pairs(W.itemNames) do
        local n=W.try(count,id,false)
        if not W.int(n,0) then valid=false; n=0 end
        bags[id]=n
        if open then
            local all=W.try(count,id,true)
            if W.int(all,n) then bank[id]=all-n else bank[id]=c.bank[id] end
        end
        local b=0
        if open and mode~="Bags" then b=bank[id] or 0
        elseif mode=="Cached bank" and not open then b=c.bank[id] or 0 end
        stock[id]=n+b
    end
    if open and valid and next(bank) then c.bank,c.bankTime=bank,W.try(time) end
    return stock,bags,valid
end
function C.state(r,ctx,c)
    local id,f=r.id,ctx.faction
    local q=r.quests and r.quests[f] or r.quest
    local s={q=q,active=active(q)}
    local flag=complete(q)
    -- A confirmed turn-in always wins over a stale manual "incomplete" mark.
    if flag~=true and c.override[id]~=nil then flag=c.override[id] end
    if c.completed[id] then flag=true end
    s.done=flag==true
    s.owned=(ctx.stock[id] or 0)>0
    s.ready=s.active and not s.done and ready(q)
    local blocked
    if s.done then blocked="Completed"
    elseif not W.factions[f] or (r.faction and r.faction~=f) or (r.quests and not r.quests[f]) then blocked="Faction restricted"
    elseif not s.active and ctx.level<r.level then blocked="Level locked"
    elseif r.requires and not s.active and not complete(r.requires) then blocked="Prerequisite locked"
    elseif flag==nil and not s.active then blocked="Unknown completion"
    elseif not ctx.inventoryOK then blocked="Inventory unavailable" end
    local have=(ctx.bags[r.item] or 0)>=r.qty
    s.status=blocked or (s.ready and "Ready to turn in") or (s.active and "Quest accepted")
        or (s.owned and (ctx.bags[id] or 0)==0 and "Writ owned (bank)")
        or (s.owned and have and "Ready to accept") or (s.owned and "Missing required item") or "Available"
    s.eligible=not blocked
    return s
end
function C.read(db,c)
    local f=W.try(UnitFactionGroup,"player")
    local ctx={faction=f,level=W.try(UnitLevel,"player") or 0,gold=W.try(GetMoney),info=W.factions[f]}
    ctx.stock,ctx.bags,ctx.inventoryOK=C.inventory(c,db.bank,W.bankOpen)
    W.applyPending(c,ctx)
    ctx.rep=c.rep or C.readRep(ctx.info)
    ctx.rank=c.rank or C.rank()
    ctx.special=C.special(ctx.info)
    ctx.cached=db.bank=="Cached bank" and not W.bankOpen and c.bankTime
    return ctx
end
function W.standing(n)
    if n==nil then return "Unknown",0,nil,nil end
    for i=#W.standings,1,-1 do
        local s=W.standings[i]
        if n>=s[2] then
            local after=W.standings[i+1]
            return s[1],n-s[2],after and after[2]-s[2],after and after[1]
        end
    end
end
function W.goal(n,name,custom)
    if name=="Custom" then return custom end
    if not n then return end
    if name=="Next" then local _,_,_,label=W.standing(n); name=label or "Exalted" end
    for _,s in ipairs(W.standings) do if s[1]==name then return math.max(0,s[2]-n) end end
end
