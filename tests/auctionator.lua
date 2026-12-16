-- Optional integration. Supply a local Auctionator addon root via arg[1].
-- Only the installed v1 functions are used. No SavedVariables or game connection.
local root=assert(arg[1],"Pass Auctionator directory").."/"
local W={}
assert(loadfile("WritPlanner/Services/Auctionator.lua"))("WritPlanner",W)
W.int=function(n,min) return type(n)=="number" and n%1==0 and n>=min end
W.try=function(fn,...) if fn then return fn(...) end end
GetItemInfo=function(id) if id==8069 then return "Crafted Solid Shot" end end
strjoin=function(sep,...) return table.concat({...},sep) end
local lists,callback={},nil
local manager={}
function manager:GetIndexForName(name) return lists[name] and 1 end
function manager:Delete(name) lists[name]=nil end
function manager:Create(name)
    lists[name]={AppendItems=function(self,t) self.terms=t end}
end
function manager:GetByName(name) return lists[name] end
Auctionator={
    API={v1={}},Search={Events={PricesProcessed=1}},FullScan={Events={ScanComplete=2}},
    IncrementalScan={Events={PricesProcessed=3}},Shopping={ListManager=manager,Events={ListImportFinished=4}},
    EventBus={Register=function(_,receiver) callback=receiver.ReceiveEvent end,
        RegisterSource=function(self) return self end,Fire=function() end},
    Database={GetPrice=function(_,id) if id=="8069" then return 17 end end,
        GetPriceAge=function(_,id) if id=="8069" then return 4 end end}
}
for _,p in ipairs({"Source/API/Internal.lua","Source/API/v1/GetAuctionPrice.lua","Source/API/v1/GetAuctionAge.lua",
    "Source/Search/Advanced.lua","Source/API/v1/ShoppingLists.lua","Source_LegacyAH/API/v1/RegisterForDBUpdate.lua"}) do
    dofile(root..p)
end
local quote=W.AH.cached(8069,nil,2)
assert(quote.value==17 and quote.stale and not W.AH.quote(1,nil,2).value)
local updated=false
W.AH.listen(function() updated=true end)
callback()
assert(updated and not next(W.AH.cache))
manager:Create("Keep me")
for _,qty in ipairs({200,127}) do
    assert(W.AH.export({{id=8069,qty=qty}}))
    local term=lists["Writ Planner"].terms[1]
    assert(term:match('^"Crafted Solid Shot";') and term:match(";"..qty.."$"))
    assert(lists["Keep me"])
end
print("Installed Auctionator v1 contract passed: price, age, no quote, update, named refresh and exact quantities.")
