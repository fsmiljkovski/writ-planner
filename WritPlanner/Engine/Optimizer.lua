local _,W=...
-- Group equivalent choices into cheapest prefixes. Use Pareto states when
-- actual cash and the objective can disagree. No game API calls in this file.
local function byID(a,b) return a.r.id<b.r.id end
local function join(a,b)
    local out={}
    for i,v in ipairs(a) do out[i]=v end
    for _,v in ipairs(b) do out[#out+1]=v end
    return out
end
local function empty() return {up=0,score=0,rep=0,n=0,rows={}} end
local function combine(a,b)
    return {up=a.up+b.up,score=a.score+b.score,rep=a.rep+b.rep,n=a.n+b.n,rows=join(a.rows,b.rows)}
end
local function choices(rows,o,report)
    local valid,byItem,seen,zone,npc={},{},{},{},{}
    for _,x in ipairs(rows) do
        local r=x.r
        if not seen[r.id] and x.s.eligible and not o.exclude[r.id] then
            valid[#valid+1]=x
            seen[r.id]=true
            local d=x.stop or {}
            if d.map then zone[d.map]=(zone[d.map] or 0)+1 end
            if d.id then npc[d.id]=(npc[d.id] or 0)+1 end
        end
    end
    for id in pairs(o.lock) do
        if not seen[id] then return nil,"Locked writ unavailable. Unlock it first." end
    end
    table.sort(valid,byID)
    local items={}
    for _,x in ipairs(valid) do
        local id=x.r.item
        if not byItem[id] then byItem[id]={}; items[#items+1]=id end
        table.insert(byItem[id],x)
    end
    local groups,classes={},{}
    local function part(x,stock)
        local c=W.cost(x,stock,o.policy)
        if not c.up or not c.basis then return nil,"price" end
        local score=c.basis
        if o.objective=="Net" or o.objective=="Profit" then
            score=c.modeNet
            if not score then return nil,"reward" end
            if o.objective=="Profit" and (not c.expected or c.expected>=0 or score>=0) then return nil,"profit" end
        elseif o.objective=="Travel" or o.objective=="Balanced" then
            local d=x.stop or {}
            local effort=1/(zone[d.map] or 1)+1/(npc[d.id] or 1)
            if not d.map then effort=4 end
            score=o.objective=="Travel" and math.floor(effort*10000+0.5)
                or math.floor(c.basis*(1+0.25*effort)+0.5)
        end
        return {up=c.up,score=score,rep=x.rep,n=1,rows={x}}
    end
    for _,id in ipairs(items) do
        local list=byItem[id]
        if #list==1 then
            local x=list[1]
            local opt,why=part(x,o.stock[id])
            if not opt then
                if o.lock[x.r.id] then return nil,"Locked writ lacks eligible "..why..". Check details." end
                report[why]=report[why]+1
            else
                -- For route preferences retain two paths per tier: best
                -- density/score and cheapest cash. The latter keeps every
                -- affordable reputation combination reachable.
                local key=table.concat({x.rep,report.heuristic and 0 or opt.score-opt.up},":")
                local g=classes[key]
                if not g then
                    g={fixed=empty(),free={}}
                    classes[key]=g
                    groups[#groups+1]=g
                end
                if o.lock[x.r.id] then g.fixed=combine(g.fixed,opt) else table.insert(g.free,opt) end
            end
        else
            -- The current data has unique objectives. For shared items enumerate
            -- subsets, consuming each owned unit at most once in stable ID order.
            if #list>10 then return nil,"Too many shared requirements. Select manually." end
            local opts={}
            local function visit(i,stock,a)
                local x=list[i]
                if not x then opts[#opts+1]=a; return end
                if not o.lock[x.r.id] then visit(i+1,stock,a) end
                local opt=part(x,stock)
                if opt then visit(i+1,math.max(0,stock-x.r.qty),combine(a,opt)) end
            end
            visit(1,o.stock[id] or 0,empty())
            if #opts==0 then return nil,"Shared items for locked writs lack a price or reward." end
            groups[#groups+1]={options=opts}
        end
    end
    for _,g in ipairs(groups) do
        if g.free then
            table.sort(g.free,function(a,b)
                if a.up~=b.up then return a.up<b.up end
                return byID(a.rows[1],b.rows[1])
            end)
            g.options={g.fixed}
            for i,opt in ipairs(g.free) do g.options[i+1]=combine(g.options[i],opt) end
            if report.heuristic then
                table.sort(g.free,function(a,b)
                    if a.score~=b.score then return a.score<b.score end
                    if a.up~=b.up then return a.up<b.up end
                    return byID(a.rows[1],b.rows[1])
                end)
                local prefix=g.fixed
                for _,opt in ipairs(g.free) do
                    prefix=combine(prefix,opt)
                    g.options[#g.options+1]=prefix
                end
            end
        end
    end
    return groups
end
local function dominates(a,b,budget)
    if budget and a.up>b.up then return false end
    if a.score~=b.score then return a.score<b.score end
    if a.up~=b.up then return a.up<b.up end
    return a.n<=b.n
end
local function insert(front,bucket,s,budget)
    local p=bucket[s.key]
    if not p then p={}; bucket[s.key]=p end
    for i=#p,1,-1 do
        local a=p[i]
        if dominates(a,s,budget) then return end
        if dominates(s,a,budget) then a.dead=true; table.remove(p,i) end
    end
    p[#p+1]=s
    front[#front+1]=s
end
local function prefer(a,b,goal,profit)
    if not b then return true end
    if not profit then
        local x,y=math.min(a.rep,goal),math.min(b.rep,goal)
        if x~=y then return x>y end
    end
    if a.score~=b.score then return a.score<b.score end
    if a.up~=b.up then return a.up<b.up end
    if a.n~=b.n then return a.n<b.n end
    return a.rep>b.rep
end
function W.optimize(rows,opt,tick)
    local o=W.copy(opt)
    o.stock,o.lock,o.exclude=o.stock or {},o.lock or {},o.exclude or {}
    o.cap=o.cap or 84000
    local report={price=0,reward=0,profit=0,heuristic=o.objective=="Travel" or o.objective=="Balanced"}
    local profit=o.objective=="Profit"
    local goal=o.objective=="Budget" and o.cap or o.goal
    if o.objective=="Budget" and not o.budget then return nil,"Set a budget or use your current gold." end
    if not goal and not profit then return nil,"Reputation unavailable. Set current reputation or a custom target." end
    if o.cap==0 or (goal==0 and not profit and not next(o.lock)) then
        report.reached=true; report.max=0; report.reason="Standing already reached."
        return {},report
    end
    local groups,err=choices(rows,o,report)
    if not groups then return nil,err end
    local need=o.special and o.special.need or 0
    local initial=math.min(o.cap,W.bonus(o.special,0))
    local front={{rep=initial,n=0,up=0,score=0}}
    local steps=0
    for _,g in ipairs(groups) do
        local candidates,bucket={},{}
        for _,a in ipairs(front) do
            for _,b in ipairs(g.options) do
                steps=steps+1
                if tick and steps%1400==0 then tick() end
                local up=a.up+b.up
                if not o.budget or up<=o.budget then
                    local n=a.n+b.n
                    local extra=W.bonus(o.special,n)-W.bonus(o.special,a.n)
                    local rep=math.min(o.cap,a.rep+b.rep+extra)
                    local key=math.min(rep,goal or o.cap)*4+math.min(n,need)
                    insert(candidates,bucket,{key=key,n=n,rep=rep,up=up,score=a.score+b.score,prev=a,pick=b},o.budget)
                end
            end
        end
        front={}
        for _,a in ipairs(candidates) do if not a.dead then front[#front+1]=a end end
        if #front==0 then return nil,"Locked writs exceed the upfront budget." end
        if #front>45000 then return nil,"Plan too complex. Narrow the selection or use Upfront." end
    end
    local best
    report.max=0
    for _,s in ipairs(front) do
        report.max=math.max(report.max,s.rep)
        if prefer(s,best,goal,profit) then best=s end
    end
    report.reached=profit or o.objective=="Budget" or best.rep>=goal
    if not report.reached then
        report.reason="Target unreachable. Maximum +"..report.max.." with eligible quotes, locks and budget."
    elseif best.n==0 then report.reason="No qualifying purchases. Check prices, budget and rewards." end
    local result={}
    while best and best.pick do
        for _,x in ipairs(best.pick.rows) do result[#result+1]=x end
        best=best.prev
    end
    table.sort(result,byID)
    return result,report
end
