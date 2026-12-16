local _,W=...
local U=W.ui
function U.preferences()
    local w=U.w
    U.text(23,101,w-260,"Table columns   /   Click to show or hide",U.gold,15)
    U.action(w-182,100,160,"Done",function() U.columns=nil; U.colPage=1; W.draw() end)
    local unit=(w-38)/4
    for i,col in ipairs(U.cols) do
        local k=col[1]
        local function toggle()
            local n=0
            for _,v in ipairs(U.cols) do if U.enabled(v) then n=n+1 end end
            if n==1 and U.enabled(col) then return W.message("Keep one column visible.") end
            W.db.cols[k]=not U.enabled(col); W.draw()
        end
        U.btn(22+(i-1)%4*unit,147+math.floor((i-1)/4)*44,unit-6,(U.enabled(col) and "+  " or "-  ")..col[2],toggle,nil,U.enabled(col),34)
    end
    U.text(23,422,w-46,"Column sets fit your current window. Use Fields in All Writs to switch sets.",U.muted)
end
function U.settings()
    local w,db,c=U.w,W.db,W.char
    local ctx=W.model.ctx
    local unit=(w-38)/3
    local function setting(i,label,val,fn,tip)
        local left,y=22+(i-1)%3*unit,100+math.floor((i-1)/3)*34
        U.text(left+2,y+2,unit*.47,label,U.muted,11)
        U.action(left+unit*.46,y,unit*.54-7,val,fn,tip)
    end
    local function cycle(i,label,k,list,tip)
        setting(i,label,db[k],function() db[k]=W.next(list,db[k]); U.change() end,tip)
    end
    local function bool(i,label,k)
        setting(i,label,db[k] and "On" or "Off",function() db[k]=not db[k]; U.change() end)
    end
    cycle(1,"Objective","objective",W.objectives)
    cycle(2,"Payout","mode",W.modes,"Expected uses your observations. Conservative stays unknown until a minimum is verified.")
    cycle(3,"Target","target",W.targets)
    cycle(4,"Inventory","inventory",W.inventoryModes,"Include uses missing cash. Ignore values required items at full cost. Market includes writ value too. Shopping always deducts owned items.")
    cycle(5,"Bank","bank",{"Bags","Live bank","Cached bank"},"Live uses the open bank. Cached uses the last bank visit. Retrieve bank items before delivering.")
    setting(6,"Stale after",db.days.." days",function() U.amount("Age threshold",db,"days",0,21) end)
    bool(7,"Hide done","hideDone"); bool(8,"Hide locked","hideLocked"); bool(9,"Hide unpriced","hideUnknown")
    bool(10,"Tooltips","tips")
    setting(11,"Minimap",not db.mini and "Hidden" or db.miniLocked and "Locked" or "Movable",function()
        if not db.mini then db.mini,db.miniLocked=true,false
        elseif db.miniLocked then db.mini=false
        else db.miniLocked=true end
        W.draw()
    end,"Cycle Movable, Locked and Hidden. Use /writ reseticon to restore.")
    cycle(12,"Waypoints","pin",{"Auto","TomTom","Map","Off"})
    cycle(13,"Currency","currency",{"Coins","Gold"})
    setting(14,"Scale",db.scale.."%",function() db.scale=W.next({75,85,90,100,110,120},db.scale); U.applySize(); W.draw() end)
    setting(15,"Excellent",db.top.."%",function() U.amount("Top percentile",db,"top",1,25) end)
    setting(16,"Current rep",c.rep and tostring(c.rep) or "Auto",function() U.amount("Absolute standing points (Neutral = 0)",c,"rep",-42000,42000) end)
    setting(17,"Diplomat",c.rank and "Rank "..c.rank or ("Auto "..(ctx.rank or "?")),function() U.amount("Diplomat rank, replaces auto",c,"rank",0,5) end)
    bool(18,"Debug","debug")
    setting(19,"Visible fields","Columns",function() U.columns=true; W.draw() end)
    setting(20,"Sort order",db.sort..(db.desc and " -" or " +"),function() U.open(2) end,"Click a table header to set your saved sort order.")
    setting(21,"Preferences","Reset...",function()
        W.prompt("Type RESET to reset display and planning preferences. No history is lost.","",function(txt)
            if txt=="RESET" then W.resetPreferences(); U.applySize(); return true end
        end)
    end)
    U.action(22,341,139,db.minRate.." rep/g",function()
        W.prompt("Minimum upfront rep/g for writ price limits (1 to 100000)",tostring(db.minRate),function(s)
            if W.int(tonumber(s),1,100000) then db.minRate=tonumber(s); return true end
        end)
    end,"Set the target used for maximum purchase prices.")
    U.btn(167,341,144,db.detect and "Detect pouches" or "Manual pouches",function()
        db.detect=not db.detect; W.pouches.reset(); U.change()
    end,"Detect one pouch at a time. Confirm uncertain gold changes here.",db.detect)
    local pending=W.pouches.queue[1]
    if pending then
        U.text(322,343,w-533,pending.tier.."   "..U.coin(pending.amount).." ?",U.gold)
        U.action(w-207,341,90,"Confirm",function() W.pouches.review(true); U.change() end)
        U.action(w-110,341,88,"Dismiss",function() W.pouches.review(false); W.draw() end)
    else U.text(322,343,w-350,"Coin Pouches    /    Record only payouts that were not detected.",U.gold,11) end
    for i,tier in ipairs(W.tiers) do
        local y=370+33*(i-1)
        local r=W.reward(db,tier,db.mode)
        U.rect(22,y,w-44,31)
        U.text(30,y+4,105,tier,U.ink)
        U.text(143,y+4,w-330,r.n.." ("..r.sample..")   avg "..U.coin(r.avg).. "    range "..U.coin(r.low).." - "..U.coin(r.high).."    cap "..U.coin(r.max),U.muted,11)
        U.action(w-172,y+2,83,"Record",function()
            W.prompt(tier.."   /   Payout in gold or coins, e.g. 54s 23c","",function(txt)
                return W.observe(db,tier,W.parseMoney(txt))
            end)
        end)
        U.action(w-83,y+2,55,"Clear",function()
            W.prompt("Type CLEAR to remove "..tier.." payout observations.","",function(txt)
                if txt=="CLEAR" then db.obs[tier]=nil; return true end
            end)
        end)
    end
end
