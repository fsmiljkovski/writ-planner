local _,W=...
local U=W.ui
local function repLabel(n)
    if not n then return "Unknown" end
    local name,progress,total=W.standing(n)
    return name..(total and ("  "..progress.."/"..total) or "")
end
local function valueSort(a,b)
    if a.s.ready~=b.s.ready then return a.s.ready end
    if a.score~=b.score then return (a.score or math.huge)<(b.score or math.huge) end
    return a.r.id<b.r.id
end
function U.overview()
    local m,w,h=W.model,U.w,U.h
    local ctx=m.ctx
    local name,progress,total,nextName=W.standing(ctx.rep)
    U.text(23,98,w-375,ctx.info and ctx.info.name or "Faction unknown",U.gold,16)
    U.text(w-350,98,325,repLabel(ctx.rep),U.ink,14,"RIGHT")
    U.rect(23,128,w-46,6,U.line)
    if ctx.rep and (not total or progress>0) then U.rect(23,128,(w-46)*(total and progress/total or 1),6,"4dc6af") end
    local step=(w-36)/4
    U.cardText(22,147,step-8,78,"COMPLETED",m.done.." / "..#m.rows,(#m.rows-m.done).." remaining")
    U.cardText(22+step,147,step-8,78,"ELIGIBLE",m.eligible.." writs","+"..math.min(ctx.cap,m.remaining).." rep before bonus",U.teal)
    U.cardText(22+2*step,147,step-8,78,"READY TO DELIVER",m.ready,"Accepted and ready")
    U.cardText(22+3*step,147,step-8,78,"POSSIBLE PROFIT",m.potential,"Based on payout ceiling","8fc5ff")
    U.rect(22,236,w-44,88)
    U.text(35,241,w-220,nextName and ("Cheapest upfront to "..nextName.."   /   +"..(total-progress).." needed") or (ctx.rep and "Exalted" or "Current reputation unknown"),U.gold,14)
    local p=W.preview
    if not p and not W.job then W.solve(true); p=W.preview end
    local info="Calculating..."
    if p then
        local t=p.total
        info=p.error or p.report.reason or (t.count.." writs   /   "..U.coin(t.up).." upfront   /   "..U.coin(t.reward).." payout   /   "..U.coin(t.net).." net")
    end
    U.text(35,267,w-235,info,U.ink)
    U.text(35,293,w-70,"Special Deliveries    "..ctx.special.text.."    /    +4,000 once for 3 writs"..(p and p.total and p.total.bonus>0 and "    /    Included" or ""),U.muted)
    U.btn(w-185,250,148,"Plan next standing",function()
        W.db.objective,W.db.target,W.db.inventory="Upfront","Next","Include"
        U.open(3); W.refresh(); W.solve(false); W.draw()
    end,"Uses your budget, exclusions and locks. Preview omits locks.",true)
    U.text(22,336,w-300,"Ready now & best value",U.gold,15)
    U.action(w-282,334,122,"Profit possible",function() U.clearFilters(); U.filter="Profit possible"; U.open(2) end)
    U.action(w-153,334,131,"Browse all",function() U.clearFilters(); U.open(2) end)
    local rows={}
    for _,x in ipairs(m.rows) do if x.s.eligible and (x.score or x.s.ready) and not W.char.exclude[x.r.id] then rows[#rows+1]=x end end
    table.sort(rows,valueSort)
    if #rows==0 then
        U.text(25,375,w-50,m.eligible==0 and "No eligible writs. Check level, completion and faction in All Writs." or "Scan with Auctionator and refresh, or set prices under All Writs.",U.muted)
    end
    for i=1,math.min(#rows,math.floor((h-412)/31)) do
        local x,y=rows[i],367+(i-1)*31
        local id=x.r.id
        U.rect(22,y,w-44,29)
        U.icon(27,y+4,id,21)
        U.btn(54,y,w-560,x.r.label,function() U.show(id) end,x.r.name.."\n"..x.why,nil,29,U.ink,"LEFT")
        U.text(w-500,y+3,72,"+"..x.rep,U.teal)
        U.text(w-426,y+3,120,U.coin(x.c.up),U.ink)
        U.text(w-304,y+3,119,x.c.rate==math.huge and "No cost" or W.rate(x.c.rate).." rep/g",U.muted)
        U.btn(w-194,y,170,x.rec,function() U.show(id) end,x.why,nil,29,W.colors[x.rec] or U.muted)
    end
end
local objectives="Upfront minimizes cash. Budget maximizes rep. Net uses modeled payouts. Profit needs observed profit. Travel and Balanced use stop density."
function U.planner()
    local m,c,db,w=W.model,W.char,W.db,U.w
    local t,ctx,o=m.total,m.ctx,m.opt
    local unit=(w-39)/6
    U.cycle(22,100,unit-5,W.objectives,"objective",db,U.change,objectives)
    U.cycle(22+unit,100,unit-5,W.targets,"target",db,U.change,"Reputation target. Custom means additional reputation.")
    U.action(22+2*unit,100,unit-5,"+"..tostring(o.goal or "?").." rep",function()
        db.target="Custom"
        W.prompt("Custom additional rep   /   1 to 84000",tostring(c.custom),function(txt)
            if W.int(tonumber(txt),1,84000) then c.custom=tonumber(txt); return true end
        end)
    end,"Enter a custom reputation gain")
    U.action(22+3*unit,100,unit-5,o.budget and U.coin(o.budget) or "Set budget",function()
        c.useGold=false; U.amount("Upfront budget",c,"budget",0,10000000000,true)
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
    if m.changed then note="Inputs changed. Recalculate or review and save. Unavailable selections omitted: "..m.blocked end
    if m.over then note="Over budget. Reduce the selection before shopping." end
    if m.unconfirmed then note="Budget unverified. Check gold and missing prices before shopping." end
    U.text(24,267,w-48,note,(m.changed or m.over) and U.red or U.gold,12)
    local function act(i,label,fn,hint) U.action(22+i*unit,296,unit-5,label,fn,hint) end
    act(0,"+ Add",function() U.clearFilters(); U.open(2) end)
    act(1,"Save",function()
        W.refresh()
        if W.model.over or W.model.blocked>0 then return W.message("Resolve unavailable writs or budget first.") end
        c.signature=W.model.signature; W.resum(); W.message("Plan retained on this character. WoW writes saves at logout or reload.")
    end)
    W.kind=W.kind or "All"
    act(2,"List: "..W.kind,function() W.kind=W.next({"All","Writs","Items"},W.kind); W.draw() end,"All missing purchases, writs only or crafted items only")
    act(3,"Auctionator",function() W.export(false) end,"Create or replace only the Writ Planner list. May open the Shopping search at the AH.")
    act(4,"Copy list",function() W.export(true) end)
    act(5,"Delivery",function() U.open(4) end)
    local first,last=U.pager(#m.plan,335,32,"selected writs")
    if #m.plan==0 then U.text(24,347,w-48,"Your plan is empty. Set a goal and click Calculate.",U.muted) end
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
    local route=W.route(m.plan,W.try(C_Map and C_Map.GetBestMapForUnit,"player"))
    U.text(23,101,w-226,#route.." stops  /  "..m.total.zones.." zones  /  "..#m.plan.." writs remaining",U.gold,15)
    U.action(w-185,99,163,"Back to planner",function() U.open(3) end)
    U.text(23,133,w-46,m.changed and "The saved route changed. Review your plan before departure." or "Grouped by continent, zone and recipient. Ticks are personal reminders. Turn-ins clear automatically.",U.muted)
    local lines={}
    for i,g in ipairs(route) do for j,x in ipairs(g.rows) do lines[#lines+1]={g=g,x=x,i=i,j=j} end end
    if #lines==0 then U.text(23,178,w-46,"No deliveries. Add writs in All Writs or generate a plan.",U.muted) end
    local first,last=U.pager(#lines,166,65,"deliveries")
    for i=first,last do
        local l,y=lines[i],166+(i-first)*65
        local g,x=l.g,l.x
        local id=x.r.id
        U.rect(22,y,w-44,61)
        U.text(33,y+4,w-163,l.i..". "..x.npc.."    /    "..g.zone.."    "..W.coords(g.stop).."    /    "..g.continent.."   ("..l.j.."/"..#g.rows..")",U.gold)
        U.action(w-123,y+4,89,"Waypoint",function() local _,msg=W.pin(g.stop); W.message(msg) end)
        U.btn(32,y+30,34,W.char.check[id] and "x" or "-",function() W.char.check[id]=not W.char.check[id] or nil; W.draw() end,"Reminder only. Does not mark the quest complete.",W.char.check[id]==true)
        U.icon(75,y+32,x.r.item,22)
        U.btn(103,y+30,w-407,x.r.qty.." x "..x.r.label,function() U.show(id) end,x.r.name,nil,26,U.ink,"LEFT")
        U.text(w-289,y+31,256,x.s.status.."   /   +"..x.rep.." rep",x.s.ready and U.teal or U.muted,12,"RIGHT")
    end
end
