local _,W=...
local A={name="Writ Planner",cache={}}
W.AH=A
local function api()
    local a=type(Auctionator)=="table" and Auctionator.API
    return type(a)=="table" and type(a.v1)=="table" and a.v1 or {}
end
local function call(key,...)
    local f=api()[key]
    if type(f)~="function" then return false,key.." unavailable" end
    return pcall(f,"WritPlanner",...)
end
function A.available() return type(api().GetAuctionPriceByItemID)=="function" end
function A.listen(callback)
    if A.listening or type(api().RegisterForDBUpdate)~="function" then return end
    A.listening=call("RegisterForDBUpdate",function()
        A.invalidate()
        callback()
    end)
end
function A.invalidate() A.cache={}; A.failure=nil end
function A.cached(id,manual,days)
    local v=A.cache[id]
    if not v or v.manual~=manual or v.days~=days or v.provider~=api().GetAuctionPriceByItemID then
        v={manual=manual,days=days,provider=api().GetAuctionPriceByItemID,quote=A.quote(id,manual,days)}
        A.cache[id]=v
    end
    return v.quote
end
function A.quote(id,manual,days)
    if W.int(manual,0) then return {value=manual,source="Manual"} end
    if not A.available() then return {source="No Auctionator"} end
    local ok,p=call("GetAuctionPriceByItemID",id)
    if not ok then A.failure=tostring(p); return {source="API error"} end
    if not W.int(p,1) then return {source="Unknown"} end
    local got,age=call("GetAuctionAgeByItemID",id)
    if not got or not W.int(age,0,36500) then age=nil end
    local stale=age and age>days
    return {value=p,age=age,stale=stale,source=stale and "Stale" or "Auctionator"}
end
function A.item(id)
    local name,link,_,_,_,_,_,_,_,icon=W.try((C_Item and C_Item.GetItemInfo) or GetItemInfo,id)
    if not name and not W.requested[id] then
        W.requested[id]=true
        W.try(C_Item and C_Item.RequestLoadItemDataByID,id)
    end
    local english=not GetLocale or GetLocale()=="enUS" or GetLocale()=="enGB"
    return name or (english and W.itemNames[id] or nil),link,icon
end
W.requested={}
function A.search(id)
    local name=A.item(id)
    if not name then return false,"Item data pending. Try again." end
    if not W.atAH and not (AuctionHouseFrame and AuctionHouseFrame:IsShown())
        and not (AuctionFrame and AuctionFrame:IsShown()) then return false,"Open the Auction House first." end
    if api().MultiSearchExact then return call("MultiSearchExact",{name}) end
    return call("MultiSearch",{name})
end
-- Only ever refresh our own named list. Resolve everything before replacing it.
function A.export(entries)
    if #entries==0 then return false,"No missing items." end
    local terms={}
    for _,e in ipairs(entries) do
        local name=A.item(e.id)
        if not name then return false,"Item data pending. Try again." end
        local ok,term=call("ConvertToSearchString",{searchString=name,isExact=true,quantity=e.qty})
        if not ok or type(term)~="string" or term=="" then return false,"Cannot encode quantities. Use Copy list." end
        terms[#terms+1]=term
    end
    local ok,msg=call("CreateShoppingList",A.name,terms)
    if not ok then return false,"Auctionator list unavailable. Use Copy list. "..tostring(msg) end
    return true,"Updated Writ Planner in Auctionator."
end
