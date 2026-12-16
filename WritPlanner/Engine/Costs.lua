local _,W=...
local function mul(p,n) if n==0 then return 0 end; if p then return p*n end end
local function sum(a,b) if a and b then return a+b end end
local function sub(a,b) if a and b then return a-b end end
W.sum=sum
function W.profit(cost,r)
    if not cost then return "Unknown" end
    if r.min and r.min>cost then return "Guaranteed profit" end
    if r.avg and r.avg>cost then return "Expected profit" end
    if r.avg and r.avg<cost then return "Expected loss" end
    if r.avg==cost then return "Break-even" end
    if r.max and r.max>cost then return "Potential profit" end
    return "Unknown"
end
-- 'have' may already have been allocated to another writ in this basket.
function W.cost(row,have,policy)
    local r,s=row.r,row.s
    local a,b=row.wp.value,row.ip.value
    local n=math.max(0,r.qty-(have or 0))
    local m=(s.active or s.owned) and 0 or 1
    local t={mw=m,mi=n,writ=mul(a,m),goods=mul(b,n)}
    t.gross=sum(a,mul(b,r.qty))
    t.up=sum(t.writ,t.goods)
    t.net=sub(t.up,row.reward.value)
    t.marketNet=sub(t.gross,row.reward.value)
    t.expected=sub(t.up,row.reward.avg)
    t.marketExpected=sub(t.gross,row.reward.avg)
    t.basis=t.up
    if policy=="Market" then t.basis=t.gross
    elseif policy=="Ignore" then t.basis=sum(t.writ,mul(b,r.qty)) end
    t.modeNet=sub(t.basis,row.reward.value)
    t.grossRate,t.gross100=W.ratio(row.rep,t.gross)
    t.upRate,t.up100=W.ratio(row.rep,t.up)
    t.marketRate,t.market100=W.ratio(row.rep,t.marketNet)
    t.netRate,t.net100=W.ratio(row.rep,t.net)
    t.rate,t.per100=W.ratio(row.rep,t.basis)
    t.profit=W.profit(t.up,row.reward)
    t.stale=(m>0 and row.wp.stale) or (n>0 and row.ip.stale) or false
    t.manual=(m>0 and row.wp.source=="Manual") or (n>0 and row.ip.source=="Manual")
    return t
end
function W.bonus(special,count)
    if special and special.need and count>=special.need then return special.rep or 0 end
    return 0
end
function W.totals(rows,ctx,policy)
    local a={count=0,up=0,writ=0,goods=0,gross=0,reward=0,estimate=0,rep=0,missing=0,owned=0,
        stale=0,manual=0,unknown=0,unknownReward=0,zones=0,stops=0,lines={},shopping={},quality={}}
    local stock,seen,stops,zones,continents=W.copy(ctx.stock),{},{},{},{}
    a.continents=0
    local function add(id,n,kind)
        if n==0 then return end
        local x=a.shopping[id] or {id=id,qty=0,kind=kind}
        x.qty=x.qty+n
        a.shopping[id]=x
    end
    for _,row in ipairs(rows) do
        local r=row.r
        if row.s.eligible and not seen[r.id] then
            seen[r.id]=true
            local c=W.cost(row,stock[r.item],policy)
            stock[r.item]=math.max(0,(stock[r.item] or 0)-r.qty)
            a.lines[r.id]=c
            a.count=a.count+1
            a.rep=a.rep+row.rep
            for _,k in ipairs({"up","writ","goods","gross"}) do a[k]=sum(a[k],c[k]) end
            a.reward=sum(a.reward,row.reward.value)
            a.estimate=sum(a.estimate,row.reward.avg)
            a.quality[row.reward.confidence or "Unknown"]=true
            a.missing=a.missing+c.mi+c.mw
            a.owned=a.owned+r.qty+1-c.mi-c.mw
            if not c.up then a.unknown=a.unknown+1 end
            if c.stale then a.stale=a.stale+1 end
            if c.manual then a.manual=a.manual+1 end
            if not row.reward.value then a.unknownReward=a.unknownReward+1 end
            add(r.id,c.mw,"Writs")
            add(r.item,c.mi,"Items")
            local d=row.stop
            if d then
                local key=tostring(d.map).."/"..tostring(d.id or d.name)
                if key and not stops[key] then a.stops=a.stops+1; stops[key]=true end
                local zone=d.map or row.zone
                if zone and not zones[zone] then a.zones=a.zones+1; zones[zone]=true end
                if row.zone then zones[row.zone]=true end
                if row.continent then continents[row.continent]=true end
            end
        end
    end
    a.bonus=W.bonus(ctx.special,a.count)
    if a.bonus>0 then
        local f=ctx.special.returnTo or ctx.info
        a.returnTo=f or {contact="Quest giver",zone="Check quest log"}
        a.stops=a.stops+1
        if f then
            if f.zone and not zones[f.zone] then a.zones=a.zones+1 end
            if f.continent then continents[f.continent]=true end
        end
    end
    for _ in pairs(continents) do a.continents=a.continents+1 end
    a.raw=a.rep+a.bonus
    a.rep=math.min(a.raw,ctx.cap or 84000)
    a.net=sub(a.up,a.reward)
    a.expected=sub(a.up,a.estimate)
    a.rate=W.ratio(a.rep,a.up)
    a.netRate=W.ratio(a.rep,a.net)
    return a
end
function W.shopping(a,kind)
    local out,lines={},{}
    for _,e in pairs(a.shopping) do if kind=="All" or kind==e.kind then out[#out+1]=e end end
    table.sort(out,function(x,y) return x.id<y.id end)
    for _,e in ipairs(out) do lines[#lines+1]=e.qty.." x "..(W.itemNames[e.id] or e.id) end
    return out,table.concat(lines,"\n")
end
W.colors={["Excellent value"]="63eca1",["Good value"]="aeec8b",["Average value"]="f2dc83",
    ["Poor value"]="ff8681",Expensive="ffab67",["Expected profit"]="78bdff",["Guaranteed profit"]="78bdff",
    ["Ready to complete"]="66dfce",["Missing pricing data"]="e5b97f"}
function W.recommend(rows,opt)
    local pool={}
    for _,x in ipairs(rows) do
        if x.s.eligible and x.c.basis and x.c.up and not opt.exclude[x.r.id] and (not opt.budget or x.c.up and x.c.up<=opt.budget) then
            local benefit=math.min(x.rep,opt.goal and opt.goal>0 and opt.goal or x.rep)
            local cost=x.c.modeNet or x.c.basis
            -- If no supported estimate exists use the selected cost before payouts.
            x.score=cost/benefit
            pool[#pool+1]=x
        end
    end
    table.sort(pool,function(a,b)
        if a.score~=b.score then return a.score<b.score end
        if a.c.up~=b.c.up then return a.c.up<b.c.up end
        return a.r.id<b.r.id
    end)
    local rank=1
    for i,x in ipairs(pool) do
        if i>1 and pool[i-1].score~=x.score then rank=i end
        x.pct=(rank-1)/#pool*100
    end
    for _,x in ipairs(rows) do
        local c=x.c
        local p=x.pct
        local text,why
        if x.s.done then text="Completed"
        elseif not x.s.eligible or opt.exclude[x.r.id] then text="Unavailable"
        elseif not c.basis or not c.up then text="Missing pricing data"
        elseif opt.budget and c.up>opt.budget then text,why="Unavailable","Above upfront budget"
        elseif x.s.ready or x.s.status=="Ready to accept" then text="Ready to complete"
        elseif c.profit=="Expected profit" or c.profit=="Guaranteed profit" then text=c.profit
        elseif not p then text="Unavailable"
        elseif p<opt.top then text="Excellent value"
        elseif p<35 then text="Good value"
        elseif p<65 then text="Average value"
        elseif p<85 then text="Expensive" else text="Poor value" end
        x.rec=text
        x.why=why or (p and ("Top "..math.max(1,math.ceil(p)).."% by cost per useful rep, "..#pool.." eligible. "
            ..(c.modeNet and x.reward.confidence or "No payout estimate, using cost.")..(c.stale and " Stale quote." or "")))
            or (opt.exclude[x.r.id] and "Excluded by you" or x.s.status)
    end
end
-- These ranks drive both the table and the zone checklist. Labels are display text.
local rank={["Ready to complete"]=1,["Guaranteed profit"]=2,["Expected profit"]=3,
    ["Excellent value"]=4,["Good value"]=5,["Average value"]=6,Expensive=7,["Poor value"]=8,
    ["Missing pricing data"]=9,Unavailable=10,Completed=11}
function W.valueBefore(a,b,reverse)
    local x,y=rank[a.rec] or 12,rank[b.rec] or 12
    if x~=y then
        if reverse and x<9 and y<9 then return x>y end
        return x<y
    end
    x,y=a.score or math.huge,b.score or math.huge
    if x~=y then
        if reverse then return x>y end
        return x<y
    end
    return a.r.id<b.r.id
end
function W.priceLimit(row,rate)
    local c=row.c
    if not row.s.eligible or c.mw==0 or not W.int(rate,1,100000) then return end
    local limit={total=math.floor(row.rep*10000/rate)}
    if not c.goods then limit.text="Missing item price"; return limit end
    limit.max=limit.total-c.goods
    if limit.max<0 then limit.text="Items exceed target"; return limit end
    if not row.wp.value then limit.text="Writ price unknown"; return limit end
    limit.margin=limit.max-row.wp.value
    limit.text=limit.margin<0 and "Over limit" or (c.stale and "Check stale price" or "Within limit")
    return limit
end
