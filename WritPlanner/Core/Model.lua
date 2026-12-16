local _,W=...
local function field(t,x) t[#t+1]=tostring(x) end
local function signature(t)
    -- Bounded fingerprint of inputs, including candidates outside the plan.
    local s=table.concat(t,"|")
    local h=17
    for i=1,#s do h=(h*131+s:byte(i))%2147483647 end
    return tostring(h)
end
function W.refresh()
    local db,c=W.db,W.char
    local ctx=W.Character.read(db,c)
    ctx.cap=ctx.rep and 42000-ctx.rep or 84000
    local budget=c.budget
    if c.useGold then budget=ctx.gold end
    local o={goal=W.goal(ctx.rep,db.target,c.custom),budget=budget,cap=ctx.cap,objective=db.objective,
        policy=db.inventory,stock=ctx.stock,exclude=c.exclude,lock=c.lock,top=db.top,special=ctx.special}
    local m={ctx=ctx,opt=o,rows={},lookup={},done=0,eligible=0,ready=0,potential=0,known=0,remaining=0}
    local sig={W.dataVersion,db.mode,db.bank,db.inventory,db.objective,db.target}
    field(sig,ctx.rep); field(sig,o.goal); field(sig,budget); field(sig,ctx.rank); field(sig,ctx.special.need)
    for _,r in ipairs(W.writs) do
        local s=W.Character.state(r,ctx,c)
        local row={r=r,s=s,rep=math.floor(r.base*(100+2*(ctx.rank or 0))/100),
            reward=W.reward(db,r.tier,db.mode),wp=W.AH.cached(r.id,c.prices[r.id],db.days),
            ip=W.AH.cached(r.item,c.prices[r.item],db.days)}
        row.stop,row.zone,row.continent=W.location(r,ctx.faction)
        row.c=W.cost(row,ctx.stock[r.item],o.policy)
        row.npc=row.stop and row.stop.name or "Unknown"
        row.search=(r.name.." "..r.profession.." "..row.zone.." "..row.npc.." "..r.id.." "..s.q):lower()
        m.rows[#m.rows+1]=row
        m.lookup[r.id]=row
        if s.done then
            m.done=m.done+1
            c.selected[r.id],c.lock[r.id],c.check[r.id]=nil,nil,nil
        elseif s.eligible then
            m.eligible=m.eligible+1
            m.remaining=m.remaining+row.rep
            if s.ready then m.ready=m.ready+1 end
            if row.c.up and row.reward.max and row.c.up<row.reward.max then m.potential=m.potential+1 end
        end
        if row.c.gross then m.known=m.known+1 end
        field(sig,s.status); field(sig,ctx.stock[r.id]); field(sig,ctx.stock[r.item])
        field(sig,row.wp.value); field(sig,row.ip.value); field(sig,row.c.stale)
        field(sig,row.reward.value); field(sig,c.lock[r.id]); field(sig,c.exclude[r.id])
        field(sig,row.stop and row.stop.map)
    end
    m.signature=signature(sig)
    if not W.model or W.model.signature~=m.signature then
        W.job=nil; W.preview=nil; W.report=nil
    end
    W.model=m
    W.recommend(m.rows,o)
    W.resum()
end
function W.resum()
    local m,c=W.model,W.char
    local rows={}
    m.blocked=0
    for _,x in ipairs(m.rows) do
        if c.selected[x.r.id] then
            if x.s.eligible and not c.exclude[x.r.id] then rows[#rows+1]=x
            else m.blocked=m.blocked+1 end
        end
    end
    m.plan=rows
    m.total=W.totals(rows,m.ctx,m.opt.policy)
    m.changed=(c.signature~=nil and c.signature~=m.signature) or m.blocked>0
    m.over=m.opt.budget and m.total.up and m.total.up>m.opt.budget
    m.unconfirmed=(m.opt.budget~=nil and m.total.up==nil) or (c.useGold and m.ctx.gold==nil)
end
function W.select(id,action)
    local c=W.char
    local row=W.model.lookup[id]
    if not row then return end
    if action=="exclude" then
        c.exclude[id]=not c.exclude[id] or nil
        c.selected[id],c.lock[id]=nil,nil
    elseif action=="remove" or (action=="toggle" and c.selected[id]) then
        c.selected[id],c.lock[id]=nil,nil
    elseif row.s.eligible then
        c.selected[id],c.exclude[id]=true,nil
        if action=="lock" then c.lock[id]=not c.lock[id] or nil end
    else W.note(row.s.status); return end
    W.job,W.report=nil,nil
    W.refresh()
    c.signature=W.model.signature
    W.resum()
    W.draw()
end
function W.message(s)
    W.status=s
    if W.visible() then W.draw() else W.note(s) end
end
function W.solve(preview)
    local m=W.model
    if W.char.useGold and not m.ctx.gold then return W.message("Current gold unavailable.") end
    local opt=W.copy(m.opt)
    if preview then
        opt.goal=W.goal(m.ctx.rep,"Next")
        opt.objective,opt.policy,opt.lock="Upfront","Include",{}
        if not opt.goal then W.preview={error="Reputation unavailable. Set it in Settings."}; return end
    end
    local co=coroutine.create(function()
        return W.optimize(m.rows,opt,coroutine.yield)
    end)
    W.job=co
    local function step()
        if W.job~=co or not W.visible() then return end
        local ok,rows,report=coroutine.resume(co)
        if not ok then
            W.job=nil
            W.preview={error="Calculation failed."}
            return W.message("Calculation failed. "..tostring(rows))
        end
        if coroutine.status(co)~="dead" then C_Timer.After(0,step); return end
        W.job=nil
        if preview then
            W.preview={rows=rows,report=report,error=not rows and report or nil,
                total=rows and W.totals(rows,m.ctx,opt.policy)}
        elseif rows then
            W.char.selected={}
            for _,x in ipairs(rows) do W.char.selected[x.r.id]=true end
            W.char.signature=m.signature
            W.report=report
            W.status=nil
            W.resum()
        else return W.message(report) end
        W.draw()
    end
    C_Timer.After(0,step)
end
function W.export(copy)
    -- Re-read live state immediately before creating a shopping list.
    W.AH.invalidate()
    W.refresh()
    local m=W.model
    if m.unconfirmed and not copy then return W.message("Cannot verify budget. Supply missing prices or turn off the budget.") end
    if m.changed or m.over then return W.message("Review changed inputs or budget before shopping. Recalculate or save the reviewed plan.") end
    local list,txt=W.shopping(m.total,W.kind or "All")
    if #list==0 then return W.message("Nothing missing. Ignore any older list in Auctionator.") end
    if copy then return W.prompt("Shopping list  /  Ctrl+A, Ctrl+C",txt,nil,true) end
    local ok,msg=W.AH.export(list)
    W.message(msg or (ok and "List updated." or "List unavailable."))
end
