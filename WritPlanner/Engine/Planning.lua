local _,W=...
local function byID(a,b) return a.r.id<b.r.id end
local function copyRows(rows)
    local list={}
    for i,x in ipairs(rows) do list[i]=x end
    return list
end

-- Keep the exact affordable plan as a fallback. Try each starting zone, then
-- fill grouped prefixes. Score actual unique zones, stops and continents.
function W.clusterPlan(rows,opt,tick,seed,info)
    local o=W.copy(opt)
    o.objective="Upfront"
    o.lock,o.stock,o.exclude=o.lock or {},o.stock or {},o.exclude or {}
    if not seed then seed,info=W.optimize(rows,o,tick) end
    if not seed then return nil,info end
    local report=W.copy(info)
    report.heuristic=true
    if #seed==0 then return seed,report end
    local base=W.totals(seed,o,o.policy)
    local target=math.min(o.goal,base.rep)
    local best,score
    local function evaluate(list)
        local sorted=copyRows(list)
        table.sort(sorted,byID)
        local t=W.totals(sorted,o,o.policy)
        if t.rep<target or not t.up or (o.budget and t.up>o.budget) then return end
        local v=0
        for _,line in pairs(t.lines) do
            if not line.basis then return end
            v=v+line.basis
        end
        local key
        if opt.objective=="Travel" then
            key={t.zones,t.stops,t.continents,v,t.up,t.count}
        else
            -- A zone is worth 25s, a recipient 5s and a continent 50s.
            key={v+2500*t.zones+500*t.stops+5000*t.continents,t.up,t.zones,t.stops,t.count}
        end
        for i,k in ipairs(key) do
            if not score or k<score[i] then best,score=sorted,key; return end
            if k>score[i] then return end
        end
    end
    evaluate(seed)
    local fixed,free,seen,groups,zones={}, {}, {}, {}, {}
    local raw=0
    for _,x in ipairs(rows) do
        local id=x.r.id
        local c=W.cost(x,o.stock[x.r.item],o.policy)
        if x.s.eligible and not seen[id] and not o.exclude[id] and c.up and c.basis then
            seen[id]=true
            if o.lock[id] then
                fixed[#fixed+1]=x; raw=raw+x.rep
            else
                local d=x.stop or {}
                local z=d.map or x.zone or id
                local g=groups[z]
                if not g then
                    g={key=tostring(z),items={},stops={},rep=0,cost=0}
                    groups[z]=g; zones[#zones+1]=g
                end
                local k=d.id or d.name or id
                g.stops[k]=(g.stops[k] or 0)+1
                g.items[#g.items+1]={x=x,k=k,c=c.basis}
                g.rep,g.cost=g.rep+x.rep,g.cost+c.basis
                free[#free+1]=x
            end
        end
    end
    local steps=0
    local function pause()
        steps=steps+1
        if tick and steps%20==0 then tick() end
    end
    if #free<=9 then
        local function visit(i,rep)
            if rep+W.bonus(o.special,#fixed)>=target then evaluate(fixed); pause(); return end
            if i>#free then return end
            visit(i+1,rep)
            fixed[#fixed+1]=free[i]; visit(i+1,rep+free[i].rep); fixed[#fixed]=nil
        end
        visit(1,raw)
    else
        for pass=1,2 do
            for _,g in ipairs(zones) do
                table.sort(g.items,function(a,b)
                    if pass==1 and g.stops[a.k]~=g.stops[b.k] then return g.stops[a.k]>g.stops[b.k] end
                    if pass==1 and a.k~=b.k then return tostring(a.k)<tostring(b.k) end
                    if a.c*b.x.rep~=b.c*a.x.rep then return a.c*b.x.rep<b.c*a.x.rep end
                    return byID(a.x,b.x)
                end)
            end
            table.sort(zones,function(a,b)
                if pass==1 and a.rep~=b.rep then return a.rep>b.rep end
                if (a.cost+2500)*b.rep~=(b.cost+2500)*a.rep then return (a.cost+2500)*b.rep<(b.cost+2500)*a.rep end
                return a.key<b.key
            end)
            for _,first in ipairs(zones) do
                local list,rep=copyRows(fixed),raw
                local function take(g)
                    for _,v in ipairs(g.items) do
                        if rep+W.bonus(o.special,#list)>=target then break end
                        list[#list+1]=v.x; rep=rep+v.x.rep
                    end
                end
                take(first)
                for _,g in ipairs(zones) do
                    if rep+W.bonus(o.special,#list)>=target then break end
                    if g~=first then take(g) end
                end
                evaluate(list); pause()
            end
        end
    end
    return best or seed,report
end

function W.comparePlans(m,tick)
    local o=W.copy(m.opt)
    o.objective,o.policy="Upfront","Include"
    local rows,report=W.optimize(m.rows,o,tick)
    if not rows then return nil,report end
    local plans={}
    for _,objective in ipairs({"Upfront","Balanced","Travel"}) do
        o.objective=objective
        local list,r=rows,report
        if objective~="Upfront" then list,r=W.clusterPlan(m.rows,o,tick,rows,report) end
        plans[#plans+1]={objective=objective,rows=list,report=r,total=W.totals(list,m.ctx,o.policy)}
    end
    return plans
end

function W.standingPlans(m,tick)
    if not m.ctx.rep then return nil,"Set current reputation in Settings first." end
    local out={}
    local o=W.copy(m.opt)
    o.goal,o.objective,o.policy,o.milestones=o.cap,"Upfront","Include",out
    for _,v in ipairs(W.standings) do
        if v[2]>0 or (m.ctx.rep<0 and v[2]>m.ctx.rep) then
            out[#out+1]={name=v[1],goal=math.max(0,v[2]-m.ctx.rep)}
        end
    end
    local rows,report=W.optimize(m.rows,o,tick)
    if not rows then return nil,report end
    out.affordable=W.totals(rows,m.ctx,o.policy).rep
    for _,v in ipairs(out) do
        if v.goal==0 then v.reason="Reached"
        elseif v.rows then v.total=W.totals(v.rows,m.ctx,o.policy)
        elseif v.goal>m.possible then v.reason="Unreachable"
        elseif v.goal>m.available then v.reason="Locked / excluded"
        elseif v.goal>m.priced then v.reason="Missing prices"
        else v.reason="Budget limit" end
        v.short=math.max(0,v.goal-out.affordable)
    end
    return out
end

function W.analyze(key,fn)
    if W.job or W[key] or W.analysisError then return end
    if W.char.useGold and not W.model.ctx.gold then W.analysisError="Current gold unavailable."; return end
    local m=W.model
    local job=coroutine.create(function() return fn(m,coroutine.yield) end)
    W.job=job
    local function step()
        if W.job~=job or not W.visible() then return end
        local ok,value,msg=coroutine.resume(job)
        if ok and coroutine.status(job)~="dead" then C_Timer.After(0,step); return end
        W.job=nil
        if ok and value then W[key]=value else W.analysisError=tostring(msg or value) end
        W.draw()
    end
    C_Timer.After(0,step)
end
