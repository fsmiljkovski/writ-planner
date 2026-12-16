local _,W=...
local required={}
for _,r in ipairs(W.writs) do required[r.item]=true end
local function valid(item,v)
    if not required[item] or type(v)~="table" or not W.int(v.yield,1,10000)
        or not W.int(v.spell,1) or type(v.mats)~="table" or not next(v.mats) then return false end
    for id,n in pairs(v.mats) do
        if not W.int(id,1) or id==item or not W.int(n,1,10000) then return false end
    end
    return true
end
function W.restoreRecipes(src,prices)
    local recipes,vendor={},{}
    for id,v in pairs(type(src)=="table" and src or {}) do
        if valid(id,v) then
            recipes[id]=v
            for reagent in pairs(v.mats) do
                local price=type(prices)=="table" and prices[reagent]
                if W.int(price,1) then vendor[reagent]=price end
            end
        end
    end
    return recipes,vendor
end
local function parse(s,spell)
    if not s or not required[s.outputItemID] then return end
    local v={yield=s.quantityMin,spell=spell,mats={}}
    for _,slot in ipairs(s.reagentSlotSchematics or {}) do
        if slot.required~=false then
            local opts=slot.reagents or {}
            if #opts~=1 or not opts[1].itemID or not W.int(slot.quantityRequired,1,10000) then return end
            local id=opts[1].itemID
            v.mats[id]=(v.mats[id] or 0)+slot.quantityRequired
        end
    end
    if valid(s.outputItemID,v) then return v end
end
-- Read only the player's opened profession, never a linked or NPC book.
function W.scanRecipes(c)
    local api=C_TradeSkillUI or {}
    if W.try(api.IsTradeSkillLinked) or W.try(api.IsTradeSkillGuild) or W.try(api.IsNPCCrafting)
        or W.try(api.IsTradeSkillGuildMember) then return 0 end
    local n=0
    for _,spell in ipairs(W.try(api.GetAllRecipeIDs) or {}) do
        local info=W.try(api.GetRecipeInfo,spell)
        if info and info.learned then
            local s=W.try(api.GetRecipeSchematic,spell,false)
            local recipe=parse(s,spell)
            if recipe then c.recipes[s.outputItemID]=recipe; n=n+1 end
        end
    end
    return n
end
-- Record plain gold offers only, conservatively round bundled unit costs.
function W.scanVendor(c)
    local wanted={}
    for _,v in pairs(c.recipes) do for id in pairs(v.mats) do wanted[id]=true end end
    for i=1,W.try(GetMerchantNumItems) or 0 do
        local id=W.try(GetMerchantItemID,i)
        if id and wanted[id] then
            local d=W.try(C_MerchantFrame and C_MerchantFrame.GetItemInfo,i)
            local _,_,p,n,stock,usable,extended=W.try(GetMerchantItemInfo,i)
            if d then p,n,stock,extended=d.price,d.stackCount,d.numAvailable,d.hasExtendedCost end
            if not extended and stock~=0 and W.int(p,1) and W.int(n,1) then c.vendor[id]=math.ceil(p/n) end
        end
    end
end
function W.craft(row,m,c,db)
    local r=row.r
    local v=c.recipes[r.item]
    if not v then return end
    local info=W.try(C_TradeSkillUI and C_TradeSkillUI.GetRecipeInfo,v.spell)
    if info and info.learned==false then return end
    local count=math.ceil(row.c.mi/v.yield)
    local t={count=count,yield=v.yield,all=0,cash=0,buy=row.c.goods,lines={}}
    for id,n in pairs(v.mats) do
        local qty=n*count
        local bag=W.try(C_Item and C_Item.GetItemCount or GetItemCount,id,false)
        local have=bag
        if W.bankOpen and db.bank~="Bags" then
            have=W.try(C_Item and C_Item.GetItemCount or GetItemCount,id,true) or have
        end
        -- Reserve ready items needed directly by another selected writ.
        if have then
            local line=m.listByID[id]
            have=math.max(0,have-(line and line.need or 0))
        end
        local q=W.AH.cached(id,c.prices[id],db.days)
        local price,source=q.value,q.source
        local vendor=c.vendor[id]
        if vendor and (not price or vendor<price) then price,source=vendor,"Vendor" end
        local missing=have and math.max(0,qty-have)
        local spend=missing==0 and 0 or price and missing and price*missing
        t.cash=W.sum(t.cash,spend)
        t.all=W.sum(t.all,qty==0 and 0 or price and price*qty)
        t.lines[#t.lines+1]={id=id,need=qty,have=have,missing=missing,unit=price,source=source,cost=spend}
    end
    table.sort(t.lines,function(a,b) return a.id<b.id end)
    if t.buy and t.cash then t.savings=t.buy-t.cash end
    return t
end
