local _,W=...
local U=W.ui
local function repLabel(n)
    if not n then return "Unknown" end
    local name,progress,total=W.standing(n)
    return name..(total and ("  "..progress.."/"..total) or "")
end
function U.overview()
    local m,w,h=W.model,U.w,U.h
    local ctx=m.ctx
    local _,progress,total,nextName=W.standing(ctx.rep)
    U.text(23,97,w-350,ctx.info and ctx.info.name or "Faction unknown",U.gold,16)
    U.text(w-345,97,320,repLabel(ctx.rep),U.ink,14,"RIGHT")
    U.rect(23,125,w-46,6,U.line)
    if ctx.rep and (not total or progress>0) then U.rect(23,125,(w-46)*(total and progress/total or 1),6,"4dc6af") end
    local step=(w-36)/4
    U.cardText(22,140,step-8,77,"ONE-TIME WRITS",m.done.." / "..#m.rows,m.left.." remaining")
    U.cardText(22+step,140,step-8,77,"ELIGIBLE",m.usable.." writs","Up to +"..m.available.." rep",U.teal)
    U.cardText(22+2*step,140,step-8,77,"READY TO TURN IN",m.ready,m.owned.." need no purchases")
    U.cardText(22+3*step,140,step-8,77,"EXPECTED PROFIT",m.profitable.." writs","Based on pouch samples","8fc5ff")
    U.rect(22,225,w-44,72)
    U.text(32,228,w-209,nextName and (nextName.."   /   +"..(total-progress).." needed") or (ctx.rep and "Exalted" or "Current reputation unknown"),U.gold,14)
    local p=W.preview
    if not p and not W.job then W.solve(true); p=W.preview end
    local info="Calculating..."
    if p then
        local t=p.total
        info=p.error or p.report.reason or (t.count.." writs   /   "..U.coin(t.up).." upfront   /   "..U.coin(t.expected).." expected net")
    end
    U.text(32,250,w-210,info,U.ink)
    U.text(32,272,w-65,"Special Deliveries    "..ctx.special.text.."    /    +4,000 once for 3 writs"..(p and p.total and p.total.bonus>0 and "    /    Return included" or ""),U.muted)
    U.btn(w-175,237,141,"Next standing",function()
        W.db.objective,W.db.target,W.db.inventory="Upfront","Next","Include"
        U.open(3); W.refresh(); W.solve(false); W.draw()
    end,"Cheapest cash plan including purchases, exclusions and locks.",true)
    local unit=(w-37)/5
    local function quick(i,label,fn,tip) U.action(22+i*unit,305,unit-7,label,fn,tip) end
    quick(0,"Spend budget",function()
        W.db.objective,W.db.inventory="Budget","Include"
        U.open(3); W.refresh()
        if W.model.opt.budget then W.solve(false); W.draw()
        else U.budget() end
    end)
    quick(1,"Show profitable",function() U.clearFilters(); U.filter="Expected profit"; U.open(2) end)
    quick(2,"Complete owned",function()
        local list={}
        for _,x in ipairs(m.rows) do
            if x.s.eligible and not W.char.exclude[x.r.id] and (x.c.up==0 or m.opt.lock[x.r.id]) then list[#list+1]=x end
        end
        if #list==0 then return W.message("No eligible writs with zero upfront cost.") end
        W.usePlan(list); U.open(3)
    end,"Plan zero-cash writs plus your existing locks and recorded purchases.")
    quick(3,"Shopping list",function() U.open(8) end)
    quick(4,"By zone",function() U.clearFilters(); W.db.sort="rate"; U.sortColumn("zone"); U.open(2) end)
    U.text(23,338,w-46,"Ready & best value    /    "..m.missing.." missing prices    /    "..m.stale.." stale    /    "..(m.oldest and ("Oldest needed quote "..m.oldest.."d") or "Quote ages unknown"),U.muted)
    U.text(27,362,w-606,"WRIT",U.gold,11)
    for _,v in ipairs({{567,"REP"},{505,"UPFRONT"},{389,"EXP. NET"},{274,"REP/G"},{175,"VALUE"}}) do
        U.text(w-v[1],362,132,v[2],U.gold,11)
    end
    local rows={}
    for _,x in ipairs(m.rows) do
        if x.s.eligible and (x.score or x.s.ready) and not W.char.exclude[x.r.id] then rows[#rows+1]=x end
    end
    table.sort(rows,function(a,b) return W.valueBefore(a,b) end)
    if #rows==0 then
        U.text(25,391,w-50,m.eligible==0 and "Check level, completion and faction in All Writs." or "Scan with Auctionator and refresh, or set manual prices in All Writs.",U.muted)
    end
    for i=1,math.min(#rows,math.floor((h-425)/30)) do
        local x,y=rows[i],386+(i-1)*30
        U.rect(22,y,w-44,28)
        U.icon(26,y+4,x.r.id,20)
        U.btn(52,y,w-625,x.r.label,function() U.show(x.r.id) end,x.r.name.."  /  "..x.zone.."\n"..x.why,nil,28,U.ink,"LEFT")
        U.text(w-567,y+3,60,"+"..x.rep,U.teal)
        U.text(w-505,y+3,114,U.coin(x.c.up))
        U.text(w-389,y+3,113,U.coin(x.c.expected),x.c.expected and x.c.expected<0 and U.teal or U.ink)
        U.text(w-274,y+3,95,W.rate(x.c.upRate),U.muted)
        U.btn(w-182,y,160,x.rec,function() U.show(x.r.id) end,x.why,nil,28,W.colors[x.rec] or U.muted,"LEFT")
    end
end
local objectives="Upfront minimizes cash. Budget maximizes rep. Net uses modeled payouts. Profit needs observed profit. Travel favors fewer zones and stops. Balanced also weighs cost."
function U.planner()
    local m,c,db,w=W.model,W.char,W.db,U.w
    local t,ctx,o=m.total,m.ctx,m.opt
    local unit=(w-39)/6
    U.cycle(22,100,unit-5,W.objectives,"objective",db,U.change,objectives)
    U.cycle(22+unit,100,unit-5,W.targets,"target",db,U.change,"Reputation target. Custom means additional reputation.")
    U.action(22+2*unit,100,unit-5,"+"..tostring(o.goal or "?").." rep",function()
        W.prompt("Custom additional rep   /   1 to 84000",tostring(c.custom),function(txt)
            if W.int(tonumber(txt),1,84000) then db.target="Custom"; c.custom=tonumber(txt); return true end
        end)
    end,"Enter a custom reputation gain")
    U.action(22+3*unit,100,unit-5,o.budget and U.coin(o.budget) or "Set budget",function()
        U.budget()
    end,"Maximum gold to spend before any payouts. Blank for unlimited.")
    U.btn(22+4*unit,100,unit-5,c.useGold and "Using gold" or "Use my gold",function() c.useGold=not c.useGold; U.change() end,nil,c.useGold)
    U.btn(22+5*unit,100,unit-5,W.job and "Solving..." or "Calculate",function()
        W.status=nil; W.refresh(); W.solve(false); W.draw()
    end,objectives,true)
    local step=(w-36)/4
    U.cardText(22,138,step-8,78,"REPUTATION","+"..t.rep,t.count.." writs   /   "..math.max(0,t.rep-(o.goal or t.rep)).." excess",U.teal)
    U.cardText(22+step,138,step-8,78,"UPFRONT",U.coin(t.up),W.rate(t.rate).." rep/g",m.over and U.red or U.ink)
    U.cardText(22+step*2,138,step-8,78,db.mode:upper().." PAYOUT",U.coin(t.reward),"Observed avg sum "..U.coin(t.estimate))
    U.cardText(22+step*3,138,step-8,78,"NET COST",U.coin(t.net),W.rate(t.netRate).." net rep/g",t.net and t.net<=0 and U.teal or U.gold)
    local final=ctx.rep and math.min(42000,ctx.rep+t.rep)
    U.text(24,222,w-48,repLabel(ctx.rep).."   >   "..repLabel(final).."    /    Bonus +"..t.bonus.."    /    "..t.stops.." stops in "..t.zones.." zones    /    "..t.owned.." covered, "..t.missing.." missing",U.ink)
    local conf={}
    for k in pairs(t.quality) do conf[#conf+1]=k end
    table.sort(conf)
    U.text(24,245,w-48,"Writs "..U.coin(t.writ).."   /   Items "..U.coin(t.goods).."   /   Market "..U.coin(t.gross).."   /   "..t.stale.." stale, "..t.unknown.." unpriced, "..t.manual.." manual   /   "..table.concat(conf,", "),U.muted,11)
    local r=W.report
    local note="Select writs in All Writs or calculate a plan. Changes save on logout."
    if r then note=r.reason or ((r.heuristic and "Heuristic" or "Exact for eligible inputs").."   /   Skipped "..r.price.." unpriced, "..r.reward.." without payouts, "..r.profit.." outside profit rules.") end
    if t.unknownReward>0 and not r then note="Payout unknown. Record Coin Pouches in Settings or use Upfront." end
    if m.advisory and not m.changed then note="Other inputs changed. You can still shop or compare updated plans." end
    if m.changed then note="Inputs changed. Recalculate or review and save. Unavailable selections omitted: "..m.blocked end
    if m.over then note="Over budget. Reduce the selection before shopping." end
    if m.unconfirmed then note="Budget unverified. Check gold and missing prices before shopping." end
    U.text(24,267,w-48,note,(m.changed or m.over) and U.red or U.gold,12)
    local function act(i,label,fn,hint) U.action(22+i*unit,296,unit-5,label,fn,hint) end
    act(0,"+ Add",function() U.clearFilters(); U.open(2) end)
    act(1,"Save",function()
        W.refresh()
        if W.model.over or W.model.blocked>0 then return W.message("Resolve unavailable writs or budget first.") end
        W.review(); W.message("Plan retained on this character. WoW writes saves at logout or reload.")
    end)
    W.kind=W.kind or "All"
    act(2,"List: "..W.kind,function() W.kind=W.next({"All","Writs","Items"},W.kind); W.draw() end,"All missing purchases, writs only or crafted items only")
    act(3,"Auctionator",function() W.export(false) end,"Create or replace only the Writ Planner list. May open the Shopping search at the AH.")
    act(4,"Copy list",function() W.export(true) end)
    act(5,"Delivery",function() U.open(4) end)
    local first,last=U.pager(#m.plan,335,32,"selected writs")
    if #m.plan==0 then U.text(24,347,w-48,t.returnTo and ("Return Special Deliveries to "..t.returnTo.contact.." in "..t.returnTo.zone..".") or "Your plan is empty. Set a goal and click Calculate.",U.muted) end
    for i=first,last do
        local x,y=m.plan[i],335+(i-first)*32
        local id=x.r.id
        local line=t.lines[id]
        U.rect(22,y,w-44,30)
        U.icon(26,y+4,id,22)
        U.btn(53,y,w-591,x.r.label,function() U.show(id) end,x.s.status.."   /   "..x.zone,nil,30,U.ink,"LEFT")
        U.text(w-530,y+4,66,"+"..x.rep,U.teal)
        U.text(w-466,y+4,112,U.coin(line.up),U.gold)
        U.text(w-351,y+4,97,line.mw+line.mi.." missing",U.muted)
        U.btn(w-251,y+2,72,c.lock[id] and "Locked" or "Lock",function() W.select(id,"lock") end,"Always include in new plans",c.lock[id]==true)
        U.action(w-174,y+2,77,"Exclude",function() W.select(id,"exclude") end)
        U.action(w-92,y+2,70,"Remove",function() W.select(id,"remove") end)
    end
end
function U.delivery()
    local m,w=W.model,U.w
    local zones,lookup=W.zoneGroups(m.plan,W.try(C_Map and C_Map.GetBestMapForUnit,"player"))
    local focus=lookup[U.zoneFocus]
    if not focus then U.zoneFocus=nil end
    local t=m.total
    U.text(23,100,w-355,focus and (focus.zone.."    /    "..#focus.rows.." writs    /    +"..focus.rep.." rep") or
        (t.count.." writs    /    "..#zones.." delivery zones    /    "..t.stops.." total stops"),U.gold,15)
    U.action(w-316,99,141,focus and "All zones" or "Browse by zone",function()
        if focus then U.zoneFocus=nil; U.page=1; W.draw()
        else U.clearFilters(); W.db.sort="rate"; U.sortColumn("zone"); U.open(2) end
    end)
    U.action(w-168,99,146,"Back to planner",function() U.open(3) end)
    local f=t.returnTo
    local y=134
    if f then
        U.rect(22,y,w-44,32,"223e41")
        U.text(32,y+5,w-65,"Final return    /    Special Deliveries    +"..t.bonus.."    /    "..f.contact.."    /    "..f.zone.."    "..(f.coords or ""),U.teal)
        y=y+40
    end
    if not focus then
        U.text(23,y,w-46,"Pick a zone to see its recipients and items. Your current zone appears first, then the largest groups.",U.muted)
        y=y+32
        if #zones==0 then U.text(23,y,w-46,f and "Your bonus quest is ready to turn in." or "Add writs in All Writs or calculate a plan.",U.muted) end
        local first,last=U.pager(#zones,y,48,"zones")
        for i=first,last do
            local g,top=zones[i],y+(i-first)*48
            U.rect(22,top,w-44,44)
            U.btn(26,top,w-558,g.zone,function() U.zoneFocus=g.zone; U.page=1; W.draw() end,g.continent,nil,44,U.gold,"LEFT")
            U.text(w-525,top+11,91,#g.rows.." writs",U.ink,14)
            U.text(w-432,top+11,115,g.ready.." ready",U.teal)
            U.text(w-315,top+11,93,g.stops.." stops",U.muted)
            U.text(w-221,top+11,102,"+"..g.rep.." rep",U.ink)
            U.action(w-119,top+9,87,"View",function() U.zoneFocus=g.zone; U.page=1; W.draw() end)
        end
        return
    end
    U.text(23,y,w-46,focus.continent.."   /   "..focus.ready.." ready    /    Ticks are reminders. Confirmed turn-ins clear automatically.",U.muted)
    y=y+31
    local first,last=U.pager(#focus.rows,y,63,"deliveries")
    for i=first,last do
        local x,top=focus.rows[i],y+(i-first)*63
        local id=x.r.id
        U.rect(22,top,w-44,60)
        U.text(33,top+4,w-280,x.npc.."    /    "..W.coords(x.stop).."    /    "..x.rec,U.gold)
        U.action(w-255,top+3,117,"Zone writs",function() U.clearFilters(); U.zone=x.zone; W.db.sort="rec"; W.db.desc=false; U.open(2) end)
        U.action(w-131,top+3,98,"Map pin",function() local _,msg=W.pin(x.stop); W.message(msg) end)
        U.btn(32,top+30,34,W.char.check[id] and "x" or "-",function() W.char.check[id]=not W.char.check[id] or nil; W.draw() end,"Reminder only",W.char.check[id]==true)
        U.icon(75,top+32,x.r.item,22)
        U.btn(103,top+30,w-407,x.r.qty.." x "..x.r.label,function() U.show(id) end,x.r.name,nil,26,U.ink,"LEFT")
        U.text(w-289,top+31,256,x.s.status.."   /   +"..x.rep.." rep",x.s.ready and U.teal or U.muted,12,"RIGHT")
    end
end
