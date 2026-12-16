local W,count={},0
for path in io.lines("WritPlanner/WritPlanner.toc") do
    if path:match("%.lua$") and not path:match("Events.lua") then
        assert(loadfile("WritPlanner/"..path:gsub("\\","/")))("WritPlanner",W)
    end
end
local function eq(a,b,label)
    assert(a==b,(label or "check").." expected "..tostring(b).." got "..tostring(a))
end
local function test(label,fn)
    local ok,e=pcall(fn)
    if not ok then error(label.." -> "..tostring(e)) end
    count=count+1; print("ok",count,label)
end
local function row(id,rep,a,b,reward,item,n)
    local r={id=id,item=item or id+500,qty=n or 1}
    local q={r=r,rep=rep,wp={value=a},ip={value=b},s={eligible=true},reward={value=reward,avg=reward},
        stop={id=id,map=1416},zone="Alterac",continent="Eastern"}
    q.c=W.cost(q,0,"Include")
    return q
end
local function plan(rows,o)
    local selected,report=W.optimize(rows,o)
    assert(selected,report)
    local totals=W.totals(selected,o,o.policy)
    return totals,report,selected
end
test("catalog integrity, all objectives and delivery references",function()
    eq(#W.writs,150)
    local seen,quests,items,totals,location,zone={},{},{},{},{},{}
    for _,r in ipairs(W.writs) do
        assert(W.int(r.id,1) and W.int(r.item,1) and W.int(r.quest,1))
        assert(not seen[r.id] and not quests[r.quest] and not items[r.item])
        seen[r.id],quests[r.quest],items[r.item]=true,true,true
        eq(W.byQuest[r.quest],r); eq(W.byID[r.id],r)
        eq(r.qty,r.id==264037 and 200 or 1)
        eq(r.level,({Journeyman=10,Expert=20,Artisan=35})[r.tier])
        eq(r.base,({Journeyman=175,Expert=225,Artisan=300})[r.tier])
        eq(r.pouch,({Journeyman=284584,Expert=284585,Artisan=284586})[r.tier])
        totals[r.tier]=(totals[r.tier] or 0)+1
        assert(r.proof and r.source and r.profession and not r.faction)
        local d=W.stops[r.dest]; assert(W.validStop(d) and W.maps[d.map])
        location[d.id]=true; zone[d.map]=true
    end
    local function size(t) local n=0; for _ in pairs(t) do n=n+1 end; return n end
    eq(size(location),103); eq(size(zone),30)
    eq(totals.Journeyman,45); eq(totals.Expert,60); eq(totals.Artisan,45)
    eq(W.factions.Horde.id,2587); eq(W.factions.Alliance.id,2586)
end)
test("gross net and inverse example",function()
    local c=row(1,225,3000,9000,8000).c
    eq(c.gross,12000); eq(c.net,4000); eq(c.grossRate,187.5); eq(c.netRate,562.5)
    eq(c.per100,5333); eq(c.net100,1778)
end)
test("money boundaries and exact parsing",function()
    eq(W.parseMoney("1g 2s 3c"),10203); eq(W.parseMoney("0.0001"),1)
    eq(W.parseMoney("1.99999"),nil); eq(W.parseMoney("-1"),nil); eq(W.parseMoney(""),nil)
    eq(W.money(-403),"-4s 3c"); eq(W.money(nil),"?"); eq(W.parseMoney("0"),0)
end)
test("partial shared stack and active quest",function()
    local x=row(1,225,nil,2,50,9,200); x.s.active=true
    local c=W.cost(x,127)
    eq(c.mw,0); eq(c.up,146); eq(c.gross,nil); eq(c.net,96)
    eq(W.cost(x,127,"Ignore").basis,400); eq(W.cost(x,127,"Market").basis,nil)
end)
test("owned and negative cost safe rates",function()
    local x=row(1,175,nil,nil,75); x.s.owned=true
    local c=W.cost(x,1)
    eq(c.up,0); eq(c.net,-75); eq(c.netRate,math.huge); eq(c.per100,0)
    eq(c.profit,"Expected profit")
end)
test("missing cost propagates including net",function()
    local c=row(1,10,nil,10,nil).c
    eq(c.up,nil); eq(c.rate,nil); eq(c.net,nil); eq(c.profit,"Unknown")
end)
test("profit classifications",function()
    eq(W.profit(10,{min=11}),"Guaranteed profit"); eq(W.profit(10,{avg=11}),"Expected profit")
    eq(W.profit(10,{max=11}),"Potential profit"); eq(W.profit(10,{avg=4}),"Expected loss")
end)
test("no invented averages, observations and scenario bounds",function()
    local db=W.restore()
    eq(W.reward(db,"Expert","Expected").value,nil); eq(W.reward(db,"Expert","Conservative").value,nil)
    eq(W.reward(db,"Expert","Optimistic").value,25000); eq(W.reward(db,"Expert","Ignore").value,0)
    assert(not W.observe(db,"Expert",25001)); W.observe(db,"Expert",10); W.observe(db,"Expert",13)
    local r=W.reward(db,"Expert","Expected"); eq(r.avg,12); eq(r.n,2); eq(r.low,10); eq(r.high,13); eq(r.min,nil)
end)
local offers={row(1,175,6,0,1),row(2,225,8,0,3),row(3,300,10,0,4)}
test("minimum combination beats greedy",function()
    local t=plan(offers,{goal=400}); eq(t.up,14); eq(t.rep,400); eq(t.count,2)
end)
test("overshoot and deterministic tie",function()
    local t,_,a=plan({row(6,175,1,0),row(2,175,1,0)},{goal=160})
    eq(t.rep,175); eq(a[1].r.id,2)
end)
test("hard upfront cap before payouts",function()
    local x=row(1,400,20,0,99)
    local t,r=plan({x},{goal=100,objective="Net",budget=19})
    eq(t.count,0); eq(r.reached,false); eq(r.max,0)
end)
test("within budget maximum",function()
    local t=plan(offers,{objective="Budget",budget=16}); eq(t.rep,475); eq(t.up,16)
    eq(W.optimize(offers,{objective="Budget"}),nil)
end)
test("locked mandatory and insufficient",function()
    local t=plan(offers,{goal=200,lock={[3]=true}}); eq(t.rep,300)
    eq(W.optimize(offers,{goal=100,lock={[3]=true},budget=9}),nil)
end)
test("unique incomplete and eligible only",function()
    local done=row(8,900,0,0); done.s={done=true,eligible=false}
    local locked=row(9,900,0,0); locked.s.eligible=false
    local t,r=plan({offers[1],offers[1],done,locked,offers[3]},{goal=500,exclude={[3]=true}})
    eq(t.count,1); eq(t.rep,175); eq(r.max,175); eq(r.reached,false)
end)
test("negative net extras and zero costs",function()
    local x=row(4,40,5,0,10)
    local t=plan({offers[1],x,row(5,10,0,0,0)},{goal=175,objective="Net"})
    eq(t.net,0); eq(t.up,11)
    local p=plan({offers[1],x},{objective="Profit"}); eq(p.count,1); eq(p.net,-5)
end)
test("unknown prices never guessed",function()
    local t,r=plan({row(4,100,0,nil)},{goal=10}); eq(t.count,0); eq(r.price,1)
    local a,b=plan({row(4,100,0,1)},{goal=10,objective="Net"}); eq(a.count,0); eq(b.reward,1)
end)
test("one stock pool with missing aggregation and active writ",function()
    local a,b=row(1,50,1,10,0,99,3),row(2,50,1,10,0,99,5)
    a.s.owned=true; b.s.active=true
    local t=plan({a,b},{stock={[99]=4},goal=100,budget=40})
    eq(t.up,40); eq(t.count,2); eq(t.missing,4); eq(t.shopping[99].qty,4)
    eq(#W.shopping(t,"Writs"),0); eq(#W.shopping(t,"Items"),1)
    local low=plan({a,b},{stock={[99]=4},goal=100,budget=39}); eq(low.rep,50)
end)
test("shared inventory works with missing price",function()
    local x,y=row(1,50,1,nil,0,88),row(2,150,1,nil,0,88)
    local t=plan({x,y},{goal=200,stock={[88]=1}}); eq(t.rep,150); eq(t.count,1)
end)
test("standing cap and unreachable custom target",function()
    local t,r=plan(offers,{goal=300,cap=180}); eq(t.rep,180); eq(r.max,180); eq(t.up,8)
    eq(W.goal(8000,"Next"),1000); eq(W.goal(nil,"Custom",333),333); eq(W.goal(42000,"Next"),0)
end)
test("bonus counted once with accepted progress",function()
    local t=plan(offers,{goal=4200,special={need=2,rep=4000}}); eq(t.rep,4400); eq(t.count,2)
    eq(W.bonus({need=3,rep=4000},2),0); eq(W.bonus({},5),0)
    local u=plan(offers,{goal=3500,special={need=0,rep=4000}}); eq(u.count,0); eq(u.rep,4000)
end)
test("character migration, sanitation, separation",function()
    local a,b=W.restore({schema=1,staleDays=7,obs=7,fixes={bad="x"}},{schema=1,plan={[264011]=true},prices={bad=true},bank=false})
    local _,c=W.restore(a,nil)
    eq(a.days,7); eq(b.selected[264011],true); eq(c.selected[264011],nil); eq(b.schema,3); eq(next(b.prices),nil)
    local d=W.restore({scale=-1,days=99,inventory="oops"},"bad"); eq(d.scale,100); eq(d.days,2); eq(d.inventory,"Include")
end)
test("character state and overrides cannot reopen confirmed turn-in",function()
    local _,c=W.restore()
    local r=W.writs[1]
    local ctx={faction="Alliance",level=60,stock={},bags={},inventoryOK=true}
    local C=W.Character
    eq(C.state(r,ctx,c).status,"Unknown completion")
    c.override[r.id]=false; eq(C.state(r,ctx,c).status,"Available")
    C_QuestLog={IsQuestFlaggedCompleted=function() return true end}
    eq(C.state(r,ctx,c).status,"Completed")
    C_QuestLog.IsQuestFlaggedCompleted=function() return false end
    local v=W.copy(r); v.faction="Horde"; eq(C.state(v,ctx,c).status,"Faction restricted")
    v.faction=nil; v.requires=1; eq(C.state(v,ctx,c).status,"Prerequisite locked")
    ctx.level=1; eq(C.state(r,ctx,c).status,"Level locked")
    ctx.level=60; ctx.stock[r.id]=1; ctx.bags[r.id]=1; ctx.bags[r.item]=1; eq(C.state(r,ctx,c).status,"Ready to accept")
    C_QuestLog.IsOnQuest=function() return true end; eq(C.state(r,ctx,c).status,"Quest accepted")
    C_QuestLog.ReadyForTurnIn=function() return true end; eq(C.state(r,ctx,c).status,"Ready to turn in")
    C_QuestLog=nil
end)
test("bank snapshot versus bags",function()
    local _,c=W.restore()
    local id=W.writs[1].id
    GetItemCount=function(i,bank) return i==id and (bank and 3 or 1) or 0 end
    eq(W.Character.inventory(c,"Live bank",true)[id],3)
    eq(W.Character.inventory(c,"Cached bank",false)[id],3)
    eq(W.Character.inventory(c,"Bags",false)[id],1); GetItemCount=nil
end)
test("no provider, manual zero and changed API",function()
    eq(W.AH.available(),false); eq(W.AH.quote(1,nil,2).value,nil); eq(W.AH.quote(1,0,2).value,0)
    Auctionator={API={v1={GetAuctionPriceByItemID=function() error("mock failure") end}}}
    eq(W.AH.quote(2,nil,2).source,"API error"); eq(W.AH.export({{id=1,qty=2}}),false)
end)
test("Auctionator v1 price, age, DB update and quantity-bearing export",function()
    local event,updated,name,terms
    local v={GetAuctionPriceByItemID=function(c,id) eq(c,"WritPlanner"); if id==1 then return 333 end end,
        GetAuctionAgeByItemID=function() return 4 end,RegisterForDBUpdate=function(_,fn) event=fn end,
        ConvertToSearchString=function(_,term) assert(term.isExact); return term.searchString..":"..term.quantity end,
        CreateShoppingList=function(_,n,t) name,terms=n,t end}
    Auctionator={API={v1=v}}
    eq(W.AH.available(),true); eq(W.AH.quote(1,nil,2).value,333); eq(W.AH.quote(1,nil,2).stale,true)
    eq(W.AH.quote(2,nil,4).value,nil)
    W.AH.listen(function() updated=true end); event(); eq(updated,true)
    eq(W.AH.export({{id=8069,qty=127}}),true); eq(name,"Writ Planner"); eq(terms[1],"Crafted Solid Shot:127")
    W.AH.listening=nil; Auctionator=nil
end)
test("route order and waypoint fallback",function()
    local a,b,c=row(1,1,2,3),row(2,1,2,3),row(3,1,2,3)
    b.stop.id=3
    eq(#W.route({a,b,c})[1].rows,2)
    W.db=W.restore(); eq(W.pin({}),false); eq(W.pin(W.stops[8305]),false)
    eq(W.coords(nil),"Unknown")
end)
test("exhaustive comparison of 120 small instances",function()
    local seed=41
    local function rand(n) seed=(seed*16807)%2147483647; return seed%n end
    for i=1,120 do
        local rows={}
        for j=1,7 do rows[j]=row(j,({175,225,300})[rand(3)+1],rand(9),rand(13),rand(22),rand(4)+90,1+rand(3)) end
        local o={goal=1+rand(1300),budget=rand(90),stock={[90]=rand(4),[91]=rand(4)},cap=200+rand(1500),
            objective=({"Budget","Upfront","Net"})[i%3+1],special=i%4==0 and {need=2,rep=4000} or nil}
        local best,score=-1,math.huge
        for mask=0,127 do
            local list={}
            for j=1,7 do if math.floor(mask/2^(j-1))%2==1 then list[#list+1]=rows[j] end end
            local t=W.totals(list,o)
            if t.up<=o.budget then
                local rep=math.min(t.rep,o.objective=="Budget" and o.cap or o.goal)
                local cost=o.objective=="Net" and t.net or t.up
                if rep>best or (rep==best and cost<score) then best,score=rep,cost end
            end
        end
        local got=plan(rows,o)
        eq(math.min(got.rep,o.objective=="Budget" and o.cap or o.goal),best,"rep "..i)
        eq(o.objective=="Net" and got.net or got.up,score,"cost "..i)
    end
end)
test("expected loss and break-even take precedence over ceiling",function()
    eq(W.profit(8000,{avg=5000,max=10000}),"Expected loss")
    eq(W.profit(5000,{avg=5000,max=10000}),"Break-even")
    eq(W.profit(4999,{avg=5000,max=10000}),"Expected profit")
end)
test("zone then value uses rating order, reverses only within zones",function()
    local saved={W.db,W.char,W.model}
    W.db,W.char=W.restore()
    local U=W.ui
    W.model={rows={}}
    for i,label in ipairs({"Average value","Excellent value","Good value","Poor value","Excellent value","Missing pricing data"}) do
        local v=row(i,175,30,100)
        v.rec=label; v.zone=i%2==0 and "Winterspring" or "Alterac Mountains"; v.search=""
        W.model.rows[i]=v
    end
    U.sortColumn("zone"); U.sortColumn("rec")
    local a=U.sorted()
    for i,id in ipairs({5,3,1,2,4,6}) do eq(a[i].r.id,id) end
    U.sortColumn("rec"); a=U.sorted()
    for i,id in ipairs({1,3,5,4,2,6}) do eq(a[i].r.id,id) end
    W.db.byZone=false; U.sortColumn("rec"); a=U.sorted()
    eq(a[1].rec,"Excellent value"); eq(a[2].rec,"Excellent value")
    W.db,W.char,W.model=saved[1],saved[2],saved[3]
end)
test("writ ceiling is in copper and accounts for remaining stack",function()
    local x=row(1,225,4300,6500)
    local p=W.priceLimit(x,200)
    eq(p.total,11250); eq(p.max,4750); eq(p.margin,450)
    local q=row(1,175,nil,100,nil,9,200)
    q.c=W.cost(q,127); eq(W.priceLimit(q,200).max,1450)
    q.s.active=true; q.c=W.cost(q,127); eq(W.priceLimit(q,200),nil)
    eq(W.priceLimit(row(1,225,100,nil),200).max,nil)
    eq(W.priceLimit(row(1,225,100,12000),200).text,"Items exceed target")
end)
test("cheapest and actual clustered stops, budget and locks",function()
    local rows={}
    for i=1,4 do
        local x=row(i,175,1000+100*i,0)
        x.stop.id=i%2+1; x.stop.map=i%2+1; x.zone="Zone "..x.stop.map
        rows[i]=x
    end
    local m={rows=rows,opt={goal=350,cap=42000},ctx={}}
    local choices=W.comparePlans(m)
    eq(choices[1].total.up,2300); eq(choices[1].total.zones,2)
    eq(choices[3].total.up,2400); eq(choices[3].total.stops,1)
    eq(choices[2].total.up,2400)
    m.opt.budget=2300
    eq(W.comparePlans(m)[3].total.up,2300)
    m.opt.lock={[4]=true}
    local locked=W.comparePlans(m)[3]
    eq(locked.total.rep,175); eq(locked.rows[1].r.id,4)
end)
test("bonus turn-in has a separate zone and counts even with zero writs",function()
    local ctx={info=W.factions.Horde,special={need=1,rep=4000}}
    local t=W.totals({offers[1]},ctx)
    eq(t.rep,4175); eq(t.stops,2); eq(t.zones,2); eq(t.returnTo.contact,"Dokimi")
    ctx.special.need=0; t=W.totals({},ctx)
    eq(t.count,0); eq(t.rep,4000); eq(t.stops,1)
    ctx.special={}; eq(W.totals({},ctx).returnTo,nil)
end)
test("milestones distinguish reached, budget, eligibility, quotes, absolute shortfall",function()
    local m={rows=offers,opt={cap=33300,budget=10},ctx={rep=8700,cap=33300},possible=13000,available=700,priced=700}
    local p=W.standingPlans(m)
    eq(p[1].reason,"Reached"); eq(p[2].goal,300); eq(p[2].total.count,1); eq(p[2].total.up,10)
    eq(p[3].reason,"Locked / excluded"); eq(p[4].reason,"Unreachable")
    m.opt.budget=8; p=W.standingPlans(m)
    eq(p[2].reason,"Budget limit"); eq(p[2].short,75)
    m.rows={offers[1]}; m.priced=175; p=W.standingPlans(m)
    eq(p[2].reason,"Missing prices")
end)
test("pouches require one matching use, one loot credit and no trade",function()
    local a={Journeyman=2,Expert=1,Artisan=1,gold=1000}
    local b={Journeyman=1,Expert=1,Artisan=1,gold=3500}
    local f=W.pouches.detect
    local t,n,auto=f(a,b,1,1,false,"Journeyman")
    eq(t,"Journeyman"); eq(n,2500); eq(auto,true)
    eq(select(3,f(a,b,1,1,false)),false)
    eq(select(3,f(a,b,2,1,false,"Journeyman")),false)
    eq(f(a,b,1,1,true),nil)
    b.Journeyman=2; eq(f(a,b),nil)
    b.Journeyman=0; eq(f(a,b),nil)
    b.Journeyman=1; b.gold=11001; eq(f(a,b),nil)
    b.gold=3000; b.Artisan=0; eq(f(a,b),nil)
end)
test("only learned writ recipes, minimum batch, vendor, stock and missing quotes",function()
    local db,c=W.restore()
    local r=W.byID[264037]
    local v=row(r.id,225,3000,100,0,r.item,200)
    v.c=W.cost(v,73)
    local m={listByID={[51]={need=2}}}
    local s={outputItemID=r.item,quantityMin=100,reagentSlotSchematics={
        {required=true,quantityRequired=5,reagents={{itemID=51}}},
        {required=true,quantityRequired=2,reagents={{itemID=52}}},
        {required=false,quantityRequired=100,reagents={{itemID=53}}}}}
    C_TradeSkillUI={GetAllRecipeIDs=function() return {15,16} end,
        GetRecipeInfo=function(id) return {learned=id==15} end,GetRecipeSchematic=function() return s end}
    GetItemCount=function(id) return id==51 and 9 or 0 end
    eq(W.scanRecipes(c),1)
    c.prices[51],c.prices[52]=200,100
    c.vendor[52]=50
    local est=W.craft(v,m,c,db)
    eq(est.count,2); eq(est.buy,12700); eq(est.all,2200); eq(est.cash,800); eq(est.savings,11900)
    eq(#est.lines,2)
    c.prices[51]=nil; eq(W.craft(v,m,c,db).cash,nil)
    s.reagentSlotSchematics[1].reagents[2]={itemID=54}; eq(W.scanRecipes(c),0)
    C_TradeSkillUI.IsTradeSkillLinked=function() return true end; eq(W.scanRecipes(c),0)
    C_TradeSkillUI=nil; GetItemCount=nil
end)
test("paid mail is counted only until it arrives, including on reload",function()
    local c=select(2,W.restore(nil,{paid={[8069]={qty=127,pending=127,bags=73,amount=1800}}}))
    for _,n in ipairs({73,161,200,200}) do
        local ctx={inventoryOK=true,bags={[8069]=n},stock={[8069]=n}}
        W.applyPending(c,ctx)
        eq(ctx.stock[8069],200); eq(ctx.spent,1800); eq(ctx.pending,200-n)
    end
    local ctx={inventoryOK=true,bags={},stock={}}
    W.applyPending(c,ctx); eq(ctx.stock[8069],0)
end)

print(count.." unit groups passed")
_G.WritTest=W
