local _,W=...
local function tbl(x) return type(x)=="table" and x or {} end
local function flags(a,allowFalse)
    local out={}
    for k,v in pairs(tbl(a)) do
        if W.byID[k] and (v==true or (allowFalse and v==false)) then out[k]=v end
    end
    return out
end
local function values(a,limit)
    local out={}
    for k,v in pairs(tbl(a)) do
        if W.itemNames[k] and W.int(v,0,limit) then out[k]=v end
    end
    return out
end
local function choice(v,choices) return W.index(choices,v) and v or choices[1] end
local function number(v,lo,hi,default) if W.int(v,lo,hi) then return v end return default end
local function preferences(db)
    db.objective=choice(db.objective,W.objectives)
    db.target=choice(db.target,W.targets)
    db.mode=choice(db.mode,W.modes)
    db.inventory=choice(db.inventory,W.inventoryModes)
    db.bank=choice(db.bank,{"Bags","Live bank","Cached bank"})
    db.currency=choice(db.currency,{"Coins","Gold"})
    db.pin=choice(db.pin,{"Auto","TomTom","Map","Off"})
    db.miniAngle=number(db.miniAngle,0,359,225)
    db.miniLocked=db.miniLocked==true
    db.scale=number(db.scale,65,130,100)
    db.days=number(db.days,0,21,2)
    db.minRate=number(db.minRate,1,100000,200)
    db.byZone=db.byZone==true
    db.zoneDesc=db.zoneDesc==true
    db.detect=db.detect~=false
    db.top=number(db.top,1,25,15)
    local sortOK=false
    for _,column in ipairs(W.ui and W.ui.cols or {}) do
        if column[1]==db.sort then sortOK=true end
    end
    if not sortOK then db.sort="rate" end
    if db.sort=="zone" then db.byZone=true end
    db.desc=db.desc~=false
    for _,k in ipairs({"tips","mini","hideDone"}) do db[k]=db[k]~=false end
    for _,k in ipairs({"hideLocked","hideUnknown","debug"}) do db[k]=db[k]==true end
    db.cols=tbl(db.cols)
    local visible=false
    for _,col in ipairs(W.ui and W.ui.cols or {}) do
        local v=db.cols[col[1]]
        if v==true or (type(v)~="boolean" and col[4]) then visible=true end
    end
    if not visible then db.cols.label=true end
    db.width=number(db.width,820,1800,1000)
    db.height=number(db.height,530,1200,652)
    db.x=number(db.x,-10000,10000,0)
    db.y=number(db.y,-10000,10000,0)
end
function W.restore(a,b)
    local db,c=tbl(a),tbl(b)
    if db.schema==1 then db.days=db.staleDays; db.staleDays=nil end
    if c.schema==1 then c.selected=c.selected or c.plan; c.plan=nil end
    db.schema,c.schema=3,3
    preferences(db)
    local obs,fix={},{}
    for name,t in pairs(W.rewards) do
        local s=tbl(tbl(db.obs)[name])
        if W.int(s.n,1,1000000) and W.int(s.sum,0,s.n*t.max) and W.int(s.low,0,t.max)
            and W.int(s.high,s.low,t.max) and s.low*s.n<=s.sum and s.high*s.n>=s.sum then obs[name]=s end
    end
    for id,d in pairs(tbl(db.fixes)) do if W.byID[id] and W.validStop(d) then fix[id]=d end end
    db.obs,db.fixes=obs,fix
    c.selected,c.lock,c.exclude=flags(c.selected),flags(c.lock),flags(c.exclude)
    c.override,c.completed,c.check=flags(c.override,true),flags(c.completed),flags(c.check)
    c.bank,c.prices=values(c.bank,100000),values(c.prices)
    c.bankTime=number(c.bankTime,0,5000000000)
    c.budget=number(c.budget,0,10000000000)
    c.useGold=c.useGold==true
    c.rep=number(c.rep,-42000,42000)
    c.rank=number(c.rank,0,5)
    c.custom=number(c.custom,1,84000,1000)
    c.review=W.restoreReview(c.review)
    c.paid=W.restorePaid(c.paid)
    c.recipes,c.vendor=W.restoreRecipes(c.recipes,c.vendor)
    c.signature=type(c.signature)=="string" and c.signature or nil
    for id in pairs(c.lock) do c.selected[id],c.exclude[id]=true,nil end
    return db,c
end
function W.resetPreferences()
    local fresh={}
    preferences(fresh)
    for k,v in pairs(fresh) do W.db[k]=v end
end
function W.observe(db,tier,value)
    local def=W.rewards[tier]
    if not def or not W.int(value,0,def.max) then return false end
    local s=db.obs[tier] or {n=0,sum=0,low=value,high=value}
    if s.n>=1000000 then return false end
    s.n,s.sum=s.n+1,s.sum+value
    s.low,s.high=math.min(s.low,value),math.max(s.high,value)
    db.obs[tier]=s
    return true
end
function W.reward(db,tier,mode)
    local t,o=W.rewards[tier],db.obs[tier]
    local avg=o and math.floor(o.sum/o.n+0.5) or t.average
    local r={min=t.min,max=t.max,avg=avg,n=o and o.n or 0,low=o and o.low,high=o and o.high}
    r.sample=r.n==0 and "No samples" or r.n<5 and "Low" or r.n<20 and "Moderate" or "Larger sample"
    r.value=({Expected=avg,Conservative=t.min,Optimistic=t.max,Ignore=0})[mode]
    r.confidence=({Expected=avg and ("Sample n="..r.n) or "Unknown",
        Conservative=t.min and "Minimum" or "Unknown",Optimistic="Upper bound",Ignore="Ignored"})[mode]
    return r
end
