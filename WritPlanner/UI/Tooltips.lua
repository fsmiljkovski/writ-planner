local _,W=...
local function add(tip,id)
    if not W.db or not W.db.tips or not W.byID[id] or tip.WritPlannerItem==id then return end
    if type(tip.AddDoubleLine)~="function" then return end
    tip.WritPlannerItem=id
    local r=W.byID[id]
    local row=W.visible() and W.model and W.model.lookup[id]
    if not row then
        -- A single hovered item never triggers a full catalog refresh.
        local c,db=W.char,W.db
        local f=W.try(UnitFactionGroup,"player")
        local ctx={faction=f,level=W.try(UnitLevel,"player") or 0,bags={},stock={},inventoryOK=true}
        local count=C_Item and C_Item.GetItemCount or GetItemCount
        for _,k in ipairs({id,r.item}) do
            local n=W.try(count,k,false)
            if not n then ctx.inventoryOK=false end
            ctx.bags[k]=n or 0
            local incl=W.bankOpen and db.bank~="Bags" and W.try(count,k,true)
            ctx.stock[k]=incl or (ctx.bags[k]+(db.bank=="Cached bank" and c.bank[k] or 0))
        end
        row={r=r,s=W.Character.state(r,ctx,c),wp=W.AH.quote(id,c.prices[id],db.days),
            ip=W.AH.quote(r.item,c.prices[r.item],db.days),reward=W.reward(db,r.tier,db.mode),
            rep=math.floor(r.base*(100+2*(c.rank or W.Character.rank() or 0))/100)}
        row.c=W.cost(row,ctx.stock[r.item],db.inventory)
        local d,z=W.location(r,f)
        row.npc,row.zone=d and d.name or "Unknown",z
    end
    local c=row.c
    local money=W.ui.coin
    tip:AddLine(" ")
    tip:AddLine("Writ Planner",0.42,0.9,0.78)
    if row.s.done then tip:AddLine("Already completed on this character.",1,0.36,0.3) end
    local function line(k,v) tip:AddDoubleLine(k,v,0.68,0.76,0.86,1,0.88,0.65) end
    line(r.label.." x"..r.qty,"+"..row.rep.." rep")
    line(row.s.status,row.rec or c.profit)
    line("Writ / item each",money(row.wp.value).." / "..money(row.ip.value))
    line("Market / upfront",money(c.gross).." / "..money(c.up))
    line("Expected payout / net",money(row.reward.avg).." / "..money(c.expected))
    line("Market / upfront rep/g",W.rate(c.grossRate).." / "..W.rate(c.upRate))
    local lim=W.priceLimit(row,W.db.minRate)
    if lim then
        line("Max writ at "..W.db.minRate.." rep/g",lim.max and lim.max<0 and "None" or money(lim.max))
        line(lim.text,lim.margin and money(math.abs(lim.margin)) or "")
    end
    line("Writ / item source",row.wp.source.." / "..row.ip.source)
    tip:AddLine(row.npc.."  /  "..row.zone,0.87,0.87,0.87,true)
end
local function legacy(tip)
    local _,link=tip:GetItem()
    local id=link and tonumber(link:match("item:(%d+)"))
    if id then add(tip,id) end
end
function W.installTips()
    local modern=TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType
    for _,tip in pairs({GameTooltip,ItemRefTooltip,ShoppingTooltip1,ShoppingTooltip2}) do
        if tip and tip.HookScript then
            tip:HookScript("OnTooltipCleared",function(t) t.WritPlannerItem=nil end)
            if not modern and (not tip.HasScript or tip:HasScript("OnTooltipSetItem")) then tip:HookScript("OnTooltipSetItem",legacy) end
        end
    end
    if modern then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item,function(t,data)
            if data and data.id then add(t,data.id) end
        end)
    end
end
