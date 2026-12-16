local _,W=...
local U=W.ui
local cols={
    {"label","Writ",175,true},{"item","Required item",175},{"tier","Tier",105},
    {"level","Lvl",48},{"zone","Zone",150,true},{"rec","Value",143,true},{"wp","Writ price",100},
    {"ip","Unit price",100},{"gross","Market",100},{"up","Upfront",100,true},
    {"reward","Payout",98},{"net","Net",98},{"rep","Rep",58,true},
    {"rate","Rep/g",82,true},{"per100","Per 100",100},{"status","Status",151,true},
    {"npc","Recipient",145},{"netRate","Net rep/g",92},
    {"expected","Exp. net",100},{"profit","Profit",142},{"grossRate","Mkt rep/g",98},
    {"marketNet","Net market",114},{"marketRate","Net mkt/g",94},{"upRate","Cash rep/g",96},
}
U.cols=cols
function U.enabled(col)
    local v=W.db.cols[col[1]]
    if type(v)=="boolean" then return v end
    return col[4]==true
end
local function value(x,k)
    local r=x.r
    if k=="item" then return r.label.." x"..r.qty end
    if k=="status" then return x.s.status end
    if k=="wp" or k=="ip" then return x[k].value end
    if k=="reward" then return x.reward.value end
    return x.c[k] or x[k] or r[k]
end
local coin={wp=true,ip=true,gross=true,up=true,reward=true,net=true,per100=true,expected=true,marketNet=true}
local function formatted(x,k)
    local v=value(x,k)
    if coin[k] then return U.coin(v) end
    if k=="rate" or k:find("Rate") then return W.rate(v) end
    return tostring(v or "?")
end
local filters={"All","Completed","Incomplete","Ready","Owned","Expected profit","Known prices","Unknown prices","Level OK","Unavailable","Selected","Excluded"}
local function matches(x,ignoreZone)
    local db,f,r,s=W.db,U.filter,x.r,x.s
    if db.hideDone and s.done and f~="Completed" then return false end
    if db.hideLocked and not s.eligible and not s.done and f~="Unavailable" then return false end
    if db.hideUnknown and not x.c.up and f~="Unknown prices" then return false end
    if U.tier~="All tiers" and U.tier~=r.tier then return false end
    if not ignoreZone and U.zone~="All zones" and x.zone~=U.zone then return false end
    if U.prof~="All trades" and not r.profession:find(U.prof,1,true) then return false end
    if not x.search:find(U.query,1,true) then return false end
    return f=="All" or (f=="Completed" and s.done) or (f=="Incomplete" and not s.done)
        or (f=="Ready" and s.ready) or (f=="Owned" and (s.owned or s.active))
        or (f=="Expected profit" and x.c.expected and x.c.expected<0 and s.eligible and not W.char.exclude[r.id])
        or (f=="Known prices" and x.c.up) or (f=="Unknown prices" and not x.c.up)
        or (f=="Level OK" and W.model.ctx.level>=r.level) or (f=="Unavailable" and not s.eligible)
        or (f=="Selected" and W.char.selected[r.id]) or (f=="Excluded" and W.char.exclude[r.id])
end
function U.sortColumn(key)
    local db=W.db
    if key=="zone" then
        db.zoneDesc=db.sort=="zone" and not db.zoneDesc or false
        db.byZone,db.sort,db.desc=true,"zone",db.zoneDesc
    else
        if db.sort==key then db.desc=not db.desc
        else db.sort,db.desc=key,key=="rate" or key=="rep" end
    end
    U.page=1
end
function U.sorted()
    local out={}
    for _,x in ipairs(W.model.rows) do if matches(x) then out[#out+1]=x end end
    local db=W.db
    table.sort(out,function(a,b)
        if (db.byZone or db.sort=="zone") and a.zone~=b.zone then
            if db.zoneDesc then return a.zone>b.zone end
            return a.zone<b.zone
        end
        if db.sort=="rec" or db.sort=="zone" then return W.valueBefore(a,b,db.sort=="rec" and db.desc) end
        local l,r=value(a,db.sort),value(b,db.sort)
        if l==r then return a.r.id<b.r.id end
        if l==nil then return false elseif r==nil then return true end
        if db.desc then return l>r end
        return l<r
    end)
    return out
end
function U.clearFilters()
    U.filter,U.query,U.tier,U.zone,U.prof="All","","All tiers","All zones","All trades"
    U.search:SetText(""); U.page=1; U.colPage=1
end
function U.chooseZone()
    local z,counts={},{}
    for _,x in ipairs(W.model.rows) do
        if matches(x,true) then
            if not counts[x.zone] then z[#z+1]=x.zone end
            counts[x.zone]=(counts[x.zone] or 0)+1
        end
    end
    table.sort(z)
    local function choose(name)
        U.zonePicker=nil; U.zone=name; U.page=1
        W.db.sort,W.db.desc="rec",false
        W.draw()
    end
    U.text(22,101,U.w-328,"Zones    /    Writs matching your other filters",U.gold,15)
    U.action(U.w-269,99,119,"All zones",function() choose("All zones") end)
    U.action(U.w-143,99,121,"Cancel",function() U.zonePicker=nil; U.page=1; W.draw() end)
    local width=(U.w-37)/3
    local first,last=U.pager(math.ceil(#z/3),147,35,"rows of zones")
    if #z==0 then U.text(23,155,U.w-46,"No matches. Clear the other filters to see more zones.",U.muted) end
    for i=1+3*(first-1),math.min(#z,last*3) do
        local name=z[i]
        local y=147+(math.floor((i-1)/3)-first+1)*35
        U.btn(22+(i-1)%3*width,y,width-7,name.."   ("..counts[name]..")",function() choose(name) end,
            "Show only "..name..", best value first",name==U.zone,30,nil,"LEFT")
    end
end
local function layout()
    local sets={{}}
    local used=0
    for _,col in ipairs(cols) do
        if U.enabled(col) then
            if used+col[3]>U.w-100 then
                used=0; sets[#sets+1]={}
            end
            local group=sets[#sets]
            group[#group+1]=col
            used=used+col[3]
        end
    end
    U.colPage=math.min(#sets,U.colPage or 1)
    return sets[U.colPage],#sets
end
function U.browse()
    local db,w=W.db,U.w
    local list=U.sorted()
    local active,pages=layout()
    U.search:Show()
    U.action(246,101,65,"Search",function() U.query=U.search:GetText():lower(); U.page=1; W.draw() end,"Search writs, items, recipients, zones or IDs. Enter applies.")
    U.cycle(319,101,113,{"All tiers","Journeyman","Expert","Artisan"},"tier",U,W.draw)
    U.cycle(438,101,145,filters,"filter",U,W.draw)
    U.action(589,101,70,"Clear",function() U.clearFilters(); W.draw() end)
    U.action(w-150,101,128,"Columns",function() U.columns=true; W.draw() end)
    U.action(22,134,179,U.zone.."  >",function() U.zonePicker=true; U.page=1; W.draw() end,"Choose a zone by its remaining count")
    U.cycle(207,134,157,{"All trades","Alchemy","Blacksmithing","Engineering","Leatherworking","Tailoring"},"prof",U,W.draw)
    U.action(372,134,120,"Fields "..U.colPage.."/"..pages,function() U.colPage=U.colPage%pages+1; W.draw() end,"Next set of visible columns")
    local grouped=db.byZone or db.sort=="zone"
    U.btn(499,134,math.min(138,w-706),grouped and "Ungroup" or "Group zones",function()
        db.byZone=not grouped
        if db.sort=="zone" then db.sort,db.desc="rec",false end
        U.page=1; W.draw()
    end,"Keep each zone together while sorting another column. Ungroup for a global sort.",grouped)
    U.btn(w-202,134,180,"Plan  ("..W.model.total.count..")",function() U.open(3) end,nil,true)
    U.rect(22,170,w-44,26,U.line)
    local left=83
    for _,col in ipairs(active) do
        local key=col[1]
        U.btn(left,170,col[3]-1,col[2]..(key=="zone" and grouped and (db.zoneDesc and " Z-A" or " A-Z") or db.sort==key and (db.desc and " -" or " +") or ""),function()
            U.sortColumn(key); W.draw()
        end,key=="zone" and "Group by zone, best value first. Click again for Z to A." or key=="rec" and "Best value first. Click again to reverse." or "Sort by "..col[2],nil,25,U.gold,"LEFT")
        left=left+col[3]
    end
    local first,last=U.pager(#list,198,31,"writs")
    for i=first,last do
        local x,y=list[i],198+(i-first)*31
        local id=x.r.id
        U.rect(22,y,w-44,30,i%2==0 and "172738" or "142232")
        U.btn(24,y+2,28,W.char.selected[id] and "x" or "+",function() W.select(id,"toggle") end,"Add or remove this writ",W.char.selected[id]==true,26)
        U.icon(57,y+4,id,22)
        left=83
        for _,col in ipairs(active) do
            local k=col[1]
            local full=formatted(x,k)
            local color=k=="rec" and (W.colors[x.rec] or U.muted) or (k=="rep" or k=="rate") and U.teal or U.ink
            U.btn(left,y,col[3]-1,full,function() U.show(id) end,
                x.r.name.."\n"..col[2].."   "..full.."\n"..x.rec.."   /   "..x.why,nil,30,color,"LEFT")
            left=left+col[3]
        end
    end
    if #list==0 then U.text(30,222,w-60,"No matches. Clear filters or review visibility in Settings.",U.muted) end
end
local function quote(q)
    return U.coin(q.value).."  /  "..q.source..(q.age and (" "..q.age.."d") or q.source=="Auctionator" and " (age ?)" or "")
end
local function pressSearch(id)
    local ok,msg=W.AH.search(id)
    if not ok then W.message(msg or "Open Auctionator at the AH.") end
end
local function fix(id)
    local x=W.model.lookup[id]
    local d=x.stop or {}
    W.prompt("Correct stop   /   mapID, x, y, name     Blank resets",d.map and table.concat({d.map,d.x,d.y,d.name},", "),function(txt)
        if txt=="" then W.db.fixes[id]=nil; return true end
        local m,a,b,name=txt:match("^%s*(%d+)%s*,%s*([%d.]+)%s*,%s*([%d.]+)%s*,%s*(.+)$")
        local v={map=tonumber(m),x=tonumber(a),y=tonumber(b),name=name,source="Manual",id=id}
        if W.validStop(v) and not name:find("|",1,true) then W.db.fixes[id]=v; return true end
    end)
end
function U.details()
    local x=W.model.lookup[U.detail]
    local r,s,c,d=x.r,x.s,x.c,x.stop
    local w,id=U.w,r.id
    U.action(22,99,78,"< Back",U.returnToList)
    U.icon(112,98,id,28)
    U.text(152,100,w-335,r.name,U.gold,16)
    U.btn(w-171,99,149,W.char.selected[id] and "Remove from plan" or "Add to plan",function() W.select(id,"toggle") end,nil,true)
    U.text(22,133,w-44,r.tier.."   /   Level "..r.level.."   /   "..r.profession.."   /   +"..x.rep.." rep   /   "..s.status.."   /   "..x.rec,W.colors[x.rec] or U.muted,13)
    local half=math.floor((w-54)/2)
    local function card(left,lines)
        U.rect(left,164,half,160)
        for i,line in ipairs(lines) do
            U.text(left+10,168+(i-1)*22,half-20,line,i==1 and U.gold or U.ink)
        end
    end
    local function metric(label,n,rate,inv)
        return label.."   "..U.coin(n).."    /    "..W.rate(rate).."    /    "..U.coin(inv)
    end
    card(22,{"Cost     /     rep per gold     /     gold per 100 rep",
        metric("Market",c.gross,c.grossRate,c.gross100),metric("Upfront",c.up,c.upRate,c.up100),
        metric("Net market",c.marketNet,c.marketRate,c.market100),metric("Net cash",c.net,c.netRate,c.net100),
        "Expected net  "..U.coin(c.expected).."   /   "..c.profit,
        "Pouch "..r.pouch.."   "..W.db.mode.." "..U.coin(x.reward.value).."   "..x.reward.confidence})
    card(32+half,{x.npc.."   /   "..x.zone,
        W.coords(d).."   /   Map "..tostring(d and d.map or "?").."   /   "..(d and d.source or "Unknown"),
        "Writ  "..quote(x.wp)..(s.active and "  (accepted)" or s.owned and "  (owned)" or ""),
        "Item  "..quote(x.ip).." each",
        "Need "..r.qty.." x "..r.label.."   /   Missing "..c.mi,
        "Pouch min "..U.coin(x.reward.min).."   avg "..U.coin(x.reward.avg).."   max "..U.coin(x.reward.max),
        "Quest "..s.q.."   /   Writ "..id.."   /   Item "..r.item})
    U.icon(23,337,r.item,24)
    U.text(58,338,w-76,x.why,U.teal)
    local function button(i,y,label,fn,tip)
        local unit=(w-44)/5
        U.action(22+unit*i,y,unit-5,label,fn,tip)
    end
    button(0,371,"Writ price",function() U.amount("Manual writ price",W.char.prices,id,0,10000000000,true) end)
    button(1,371,"Item price",function() U.amount("Manual price per unit",W.char.prices,r.item,0,10000000000,true) end)
    button(2,371,"Search writ",function() if s.eligible and c.mw>0 then pressSearch(id) else W.message("Writ owned, accepted or unavailable.") end end)
    button(3,371,"Search item",function() pressSearch(r.item) end)
    button(4,371,"Waypoint",function() local _,msg=W.pin(d); W.message(msg) end)
    button(0,405,W.char.lock[id] and "Unlock" or "Lock in plan",function() W.select(id,"lock") end)
    button(1,405,W.char.exclude[id] and "Allow" or "Exclude",function() W.select(id,"exclude") end)
    local flag=W.char.override[id]
    button(2,405,flag==nil and "Status: Auto" or flag and "Marked done" or "Marked open",function()
        if flag==nil then W.char.override[id]=true elseif flag then W.char.override[id]=false else W.char.override[id]=nil end
        U.change()
    end,"Cycle Auto, completed, incomplete. A confirmed turn-in cannot be reopened.")
    button(3,405,"Reset status",function() W.char.override[id]=nil; U.change() end)
    button(4,405,"Correct stop",function() fix(id) end)
    local lim=W.priceLimit(x,W.db.minRate)
    local info=lim and ("At "..W.db.minRate.." rep/g    Max writ "..(lim.max and lim.max<0 and "none" or U.coin(lim.max))
        .."    /    "..lim.text..(lim.margin and (" by "..U.coin(math.abs(lim.margin))) or "")) or ("Objective checked with "..r.proof)
    U.text(23,440,w-192,info,U.teal,12)
    U.action(w-162,439,140,"Buy or craft",function() U.craftID=id; W.draw() end)
    U.text(23,464,w-48,"Expected net market  "..U.coin(c.marketExpected).."   /   Expected payout minus cash  "..U.coin(c.expected and -c.expected).."   /   "..(s.done and "Already completed on this character." or x.continent),U.muted,11)
end
