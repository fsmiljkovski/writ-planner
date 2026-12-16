local _,W=...
local function records(src,check)
    local out={}
    for id,v in pairs(type(src)=="table" and src or {}) do
        if W.itemNames[id] and type(v)=="table" and check(v) then out[id]=v end
    end
    return out
end
function W.restoreReview(src)
    return records(src,function(v)
        return W.int(v.qty,0,100000) and (v.price==nil or W.int(v.price,0))
    end)
end
function W.restorePaid(src)
    return records(src,function(v)
        return W.int(v.qty,1,100000) and W.int(v.amount,0,1e13)
            and W.int(v.pending,0,v.qty) and W.int(v.bags,0)
    end)
end
-- A purchase marked in transit covers a missing unit exactly once, including
-- across reloads. Bag arrivals retire the reservation. Never infer a price.
function W.applyPending(c,ctx)
    ctx.spent,ctx.pending=0,0
    for id,v in pairs(c.paid) do
        ctx.spent=ctx.spent+v.amount
        if ctx.inventoryOK then
            local n=ctx.bags[id] or 0
            v.pending=math.max(0,v.pending-math.max(0,n-v.bags))
            v.bags=n
            ctx.stock[id]=(ctx.stock[id] or 0)+v.pending
        end
        ctx.pending=ctx.pending+v.pending
    end
end
function W.purchase(id,qty,amount,waiting)
    local m,c=W.model,W.char
    local line=m.listByID[id]
    if not line or not W.int(qty,1,waiting and line.buy or line.owned) or not W.int(amount,0) then return false end
    local v=c.paid[id] or {qty=0,amount=0,pending=0,bags=m.ctx.bags[id] or 0}
    if not waiting and qty>line.owned-v.qty then return false end
    v.qty,v.amount=v.qty+qty,v.amount+amount
    if waiting then v.pending=v.pending+qty end
    c.paid[id]=v
    return true
end
function W.buildList(m,c)
    m.list,m.listByID={},{}
    m.changed=m.blocked>0
    m.advisory=c.signature and m.signature~=c.signature
    local function add(x,id,n,buy,quote,kind)
        local a=m.listByID[id]
        if not a then
            a={id=id,row=x,kind=kind,need=0,buy=0,quote=quote}
            m.list[#m.list+1]=a
            m.listByID[id]=a
        end
        a.need,a.buy=a.need+n,a.buy+buy
    end
    for _,x in ipairs(m.plan) do
        local r=x.r
        local cost=m.total.lines[r.id]
        add(x,r.id,1,cost.mw,x.wp,"Writs")
        add(x,r.item,r.qty,cost.mi,x.ip,"Items")
    end
    for _,line in ipairs(m.list) do
        local q,prev=line.quote,c.review[line.id]
        line.owned=line.need-line.buy
        line.cost=line.buy==0 and 0 or q.value and q.value*line.buy
        line.paid=c.paid[line.id]
        if line.buy>0 then
            if not prev then line.warning="Review"
            elseif line.buy>prev.qty then line.warning="More needed"
            elseif prev.price and not q.value then line.warning="Price lost"
            elseif prev.price and q.value and q.value>prev.price then line.warning="Over plan"
            elseif not prev.price and q.value then line.warning="New quote"
            elseif not prev.stale and q.stale then line.warning="Now stale" end
            if line.warning then m.changed=true end
        end
        if prev and line.buy<prev.qty then prev.qty=line.buy end
    end
    table.sort(m.list,function(a,b)
        if (a.buy>0)~=(b.buy>0) then return a.buy>0 end
        if a.row.r.id~=b.row.r.id then return a.row.r.id<b.row.r.id end
        return a.id<b.id
    end)
end
function W.review(onlyID)
    local m,c=W.model,W.char
    local keep={}
    for _,v in ipairs(m.list) do
        if not onlyID or v.row.r.id==onlyID then
            keep[v.id]={qty=v.buy,price=v.quote.value,stale=v.quote.stale}
        else keep[v.id]=c.review[v.id] end
    end
    c.review,c.signature=keep,m.signature
    W.resum()
end
function W.purchased(x,c)
    return c.paid[x.r.id] or c.paid[x.r.item]
end
function W.alternative(x,m,c)
    if c.lock[x.r.id] or W.purchased(x,c) or x.s.active or x.s.owned or (m.ctx.stock[x.r.item] or 0)>0 then return end
    local best
    for _,v in ipairs(m.rows) do
        if v.s.eligible and not c.exclude[v.r.id] and not c.selected[v.r.id]
            and v.rep>=x.rep and v.c.up and not v.c.stale and (not x.c.up or v.c.up<x.c.up)
            and (not best or v.c.up<best.c.up or (v.c.up==best.c.up and v.r.id<best.r.id)) then best=v end
    end
    return best
end
function W.replace(old,new)
    W.AH.invalidate(); W.refresh()
    local m,c=W.model,W.char
    local nextRow=W.alternative(m.lookup[old],m,c)
    if not c.selected[old] or not nextRow or nextRow.r.id~=new then return W.message("Offer changed. Check the alternatives again.") end
    c.selected[old],c.selected[new]=nil,true
    W.report=nil; W.resum(); W.review(new); W.draw()
end
function W.usePlan(rows,report)
    local c=W.char
    c.selected={}
    for _,x in ipairs(rows) do c.selected[x.r.id]=true end
    W.report,W.status=report,nil
    W.resum(); W.review()
end
