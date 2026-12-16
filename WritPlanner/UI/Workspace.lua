local _,W=...
local U=W.ui
local function use(v,target)
    local sig=W.model.signature
    W.AH.invalidate(); W.refresh()
    if sig~=W.model.signature then return W.message("Inputs changed. Review the updated plans.") end
    W.db.target,W.db.inventory,W.db.objective=target,"Include",v.objective or "Upfront"
    W.refresh(); W.usePlan(v.rows,v.report); U.open(3)
end
function U.budget()
    local c=W.char
    W.prompt("Total gold budget including logged spending. Blank clears.",c.budget and W.money(c.budget) or "",function(s)
        local n=W.parseMoney(s)
        if s~="" and not n then return end
        c.budget,c.useGold=n,false
        return true
    end)
end
local function header(label)
    local m,w=W.model,U.w
    U.text(22,98,w-318,label,U.gold,16)
    U.action(w-276,98,122,"Edit goal",function() U.open(3) end)
    U.action(w-147,98,125,"Edit budget",U.budget)
    U.text(22,129,w-44,"Cash remaining    "..(m.opt.budget and U.coin(m.opt.budget) or "Unlimited").."    /    Owned items included    /    Locks, paid writs and exclusions respected",U.muted)
end
function U.compare()
    local m,w=W.model,U.w
    header("Compare    /    "..W.db.target.."    /    +"..tostring(m.opt.goal or "?").." rep needed")
    W.analyze("compare",W.comparePlans)
    if not W.compare then U.text(22,170,w-44,W.analysisError or "Calculating alternatives...",U.gold); return end
    local base=W.compare[1].total
    local step=(w-34)/3
    for i,v in ipairs(W.compare) do
        local x,t=22+(i-1)*step,v.total
        local width=step-10
        U.rect(x,161,width,266)
        U.text(x+13,170,width-26,({"Cheapest","Balanced","Fewer zones"})[i],U.gold,16)
        U.text(x+13,200,width-26,t.count.." writs    /    +"..t.rep.." rep",U.teal,14)
        local function line(j,label,amount)
            U.text(x+13,226+j*23,96,label,U.muted)
            U.text(x+100,226+j*23,width-112,amount,U.ink,12,"RIGHT")
        end
        line(0,"Upfront",U.coin(t.up))
        line(1,"Est. payout",U.coin(t.estimate))
        line(2,"Est. net",U.coin(t.expected))
        line(3,"Zones / stops",t.zones.." / "..t.stops)
        line(4,"Continents",t.continents)
        local delta=t.up-base.up
        local saved=base.zones-t.zones
        local diff=(delta==0 and "Same cost" or "+"..U.coin(delta)).."   /   "..math.abs(saved)..(saved>=0 and " fewer zones" or " more zones")
        U.text(x+13,351,width-26,i==1 and "Lowest upfront cost" or diff,U.teal,11)
        U.btn(x+12,386,width-24,"Use plan",function() use(v,W.db.target) end,"Replace the selection and open Planner.",true)
    end
    local note=W.compare[1].report.reason
    U.text(23,435,w-46,note or "Balanced values each zone at 25s, each stop at 5s and each continent at 50s. Zone plans are estimates.",note and U.gold or U.muted,11)
    U.text(23,459,w-46,"Expected payout uses your pouch samples. A bonus return counts as a separate stop.",U.muted,11)
end

function U.milestones()
    local m,w=W.model,U.w
    header("Reputation milestones    /    "..(W.standing(m.ctx.rep)))
    W.analyze("milestones",W.standingPlans)
    local result=W.milestones
    if not result then U.text(23,174,w-46,W.analysisError or "Checking all standings...",U.gold); return end
    U.rect(22,160,w-44,58)
    U.text(33,165,w-66,"Remaining potential  +"..m.possible.."    /    Eligible  +"..m.available.."    /    Priced  +"..m.priced.."    /    Affordable  +"..result.affordable,U.teal,13)
    U.text(33,189,w-66,"Special Deliveries    "..m.ctx.special.text.."    /    Bonus counted once when confirmed    /    "..m.missing.." missing prices",U.muted,11)
    local function labels(y,a,col,size)
        for i,x in ipairs({33,160,253,331,458,586}) do
            local width=({121,89,74,124,124,w-727})[i]
            U.text(x,y,width,a[i],col,size)
        end
    end
    labels(225,{"TARGET","NEEDED","WRITS","UPFRONT","EXP. NET","SHORT"},U.gold,11)
    local step=math.min(55,math.floor((U.h-327)/#result))
    for i,v in ipairs(result) do
        local y=252+(i-1)*step
        local t=v.total
        U.rect(22,y,w-44,step-3)
        local top=y+math.floor((step-25)/2)
        labels(top,{v.name,v.goal,t and t.count or "-",t and U.coin(t.up) or "-",t and U.coin(t.expected) or "-",v.short>0 and v.short or "-"},t and U.ink or U.muted,12)
        if t then
            U.btn(w-139,top-2,108,"Plan",function() use(v,v.name) end,"Use the cheapest eligible plan for "..v.name,true)
        else
            U.text(w-153,top,122,v.reason,v.goal==0 and U.teal or U.gold,11,"RIGHT")
        end
    end
    U.text(23,U.h-65,w-46,"Short is the gap after affordable writs. Unreachable means even all remaining one-time writs fall short.",U.muted,11)
end

local function search(id)
    local ok,msg=W.AH.search(id)
    if not ok then W.message(msg or "Open Auctionator first.") end
end
local function record(line)
    W.prompt("Quantity, total paid, mail or bags. Blank removes this entry.",(line.buy>0 and line.buy or line.owned)..", , "..(line.buy>0 and "mail" or "bags"),function(s)
        if s=="" then W.char.paid[line.id]=nil; return true end
        local n,amount,where=s:match("^%s*(%d+)%s*,%s*(.-)%s*,%s*(%a+)%s*$")
        if where~="bags" and where~="mail" then return end
        return W.purchase(line.id,tonumber(n),W.parseMoney(amount),where=="mail")
    end)
end
function U.shopping()
    local w,m,c=U.w,W.model,W.char
    local t=m.total
    U.text(22,98,w-263,"Shopping    /    "..t.missing.." missing    /    "..U.coin(t.up).." remaining    /    "..U.coin(m.ctx.spent).." paid",U.gold,14)
    U.action(w-246,98,107,"Clear paid",function()
        W.prompt("Type CLEAR to forget spending and pending deliveries.","",function(s)
            if s=="CLEAR" then c.paid={}; return true end
        end)
    end)
    U.action(w-133,98,111,"Planner",function() U.open(3) end)
    W.kind=W.kind or "All"
    U.cycle(22,134,99,{"All","Writs","Items"},"kind",W,W.draw)
    U.btn(128,134,130,U.showOwned and "Hide covered" or "Show covered",function() U.showOwned=not U.showOwned; U.page=1; W.draw() end,nil,U.showOwned==true)
    U.action(265,134,119,"Auctionator",function() W.export(false) end)
    U.action(391,134,98,"Copy list",function() W.export(true) end)
    U.action(496,134,130,"Accept prices",function()
        W.refresh()
        if W.model.over or W.model.unconfirmed or W.model.blocked>0 then return W.message("Resolve the budget and unavailable entries first.") end
        W.review(); W.message("Remaining prices accepted.")
    end)
    U.action(w-186,134,164,"Recalculate",function() U.open(3); W.refresh(); W.solve(false); W.draw() end,"Paid selections stay in your plan.")
    local msg=m.ctx.pending.." in mail    /    "..t.stale.." stale    /    "..t.unknown.." unpriced    /    Paid records a manual purchase. Verify listings before buying."
    if m.changed then msg="Review changed purchases below. Accept prices to continue or choose a replacement." end
    if m.over or m.unconfirmed then msg="Budget exceeded or unknown. Review spending, price overrides and your budget." end
    U.text(23,166,w-46,msg,(m.changed or m.over or m.unconfirmed) and U.red or U.muted,11)
    local list={}
    for _,v in ipairs(m.list) do
        if (v.buy>0 or U.showOwned) and (W.kind=="All" or W.kind==v.kind) then list[#list+1]=v end
    end
    local first,last=U.pager(#list,197,69,"shopping lines")
    if #list==0 then U.text(23,213,w-46,#m.plan==0 and "Choose a plan to see its shopping list." or "Nothing missing for this filter. Show covered to review purchases.",U.teal) end
    for i=first,last do
        local a,y=list[i],197+(i-first)*69
        local x=a.row
        local label=a.kind=="Writs" and "Writ / "..x.r.label or x.r.label
        U.rect(22,y,w-44,65)
        U.icon(29,y+5,a.id,23)
        U.btn(58,y+3,w-546,label,function() U.show(x.r.id) end,label,nil,26,U.gold,"LEFT")
        U.text(w-480,y+6,245,"Need "..a.need.."    Have "..a.owned.."    Buy "..a.buy,U.ink)
        U.text(w-235,y+6,195,U.coin(a.cost).." remaining",U.teal,12,"RIGHT")
        local note=a.warning or a.quote.source
        if a.paid then note=note.."    Paid "..U.coin(a.paid.amount).."  ("..a.paid.pending.." mail)" end
        if a.warning=="Over plan" then note=note.."    Was "..U.coin(c.review[a.id].price) end
        U.text(33,y+35,w-429,U.coin(a.quote.value).." each    /    "..note,(a.warning or a.quote.stale) and U.red or U.muted,11)
        U.action(w-385,y+33,75,"Search",function() search(a.id) end)
        U.action(w-305,y+33,67,"Paid",function() record(a) end,"Log actual spending. Mail reserves items before pickup. Bags records items already received.")
        U.action(w-233,y+33,92,"Buy/craft",function() U.craftID=x.r.id; W.draw() end)
        local alt=W.alternative(x,m,c)
        if alt then
            U.action(w-136,y+33,103,"Replace",function()
                W.prompt("Type SWAP for "..alt.r.label.." (+"..alt.rep..", "..U.coin(alt.c.up)..")","",function(s)
                    if s=="SWAP" then W.replace(x.r.id,alt.r.id); return true end
                end)
            end,alt.r.label.."  /  "..alt.zone.."  /  "..U.coin(alt.c.up).." for +"..alt.rep.." rep")
        end
    end
end
function U.crafting()
    local w,m,c=U.w,W.model,W.char
    local x=m.lookup[U.craftID]
    local t=W.craft(x,m,c,W.db)
    U.action(22,100,76,"< Back",function() U.craftID=nil; U.page=1; W.draw() end)
    U.text(110,102,w-275,x.r.label.."    /    "..x.r.profession,U.gold,15)
    U.action(w-148,100,126,"Read recipes",function() local n=W.scanRecipes(c); W.message(n.." writ recipes read from your open profession.") end)
    if not t then
        U.text(22,153,w-44,"Buy "..x.c.mi.." finished units for "..U.coin(x.c.goods).."    /    No supported learned recipe available.",U.gold)
        U.text(22,188,w-44,"Open your own profession window and click Read recipes. Only recipes for writ items are kept.",U.ink)
        U.text(22,215,w-44,"A recipe with missing or interchangeable required reagents has no reliable single cost.",U.muted)
        return
    end
    U.text(23,137,w-46,x.c.mi.." missing    /    "..t.count.." crafts at "..t.yield.." minimum output    /    Writ cost is the same either way.",U.muted)
    local step=(w-36)/4
    for i,v in ipairs({{"BUY FINISHED",t.buy},{"ALL MATERIALS",t.all},{"USING OWNED",t.cash},{"CASH SAVED",t.savings}}) do
        U.cardText(22+(i-1)*step,169,step-8,59,v[1],U.coin(v[2]),nil,i==4 and t.savings and (t.savings>0 and U.teal or U.gold) or U.ink)
    end
    U.text(22,238,w-44,"Per writ only. Materials use bags and open bank when enabled. Shopping still lists finished items until crafted.",U.muted,11)
    U.text(22,263,w-44,"Vendor uses the last seen unit price or a manual quote. Check bundle sizes and stock.",U.muted,11)
    local first,last=U.pager(#t.lines,295,53,"materials")
    for i=first,last do
        local v,y=t.lines[i],295+(i-first)*53
        local name=W.AH.item(v.id) or ("Item #"..v.id)
        U.rect(22,y,w-44,49)
        U.icon(30,y+9,v.id,29)
        U.text(68,y+3,w-501,name,U.gold)
        U.text(68,y+24,w-501,"Need "..v.need.."    Have "..(v.have or "?").."    Buy "..(v.missing or "?"),U.ink)
        U.text(w-422,y+3,216,U.coin(v.unit).." each    /    "..v.source,U.muted)
        U.text(w-422,y+24,216,U.coin(v.cost).." remaining",U.teal)
        U.action(w-203,y+12,82,"Search",function() search(v.id) end)
        U.action(w-114,y+12,82,"Vendor",function() U.amount("Vendor unit price",c.vendor,v.id,1,10000000000,true) end)
    end
end
