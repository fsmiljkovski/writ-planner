local _, W = ...
local floor,format=math.floor,string.format
function W.int(x,lo,hi)
    return type(x)=="number" and x>=lo and x<=(hi or 10000000000) and floor(x)==x
end
function W.copy(t)
    local r={}
    for k,v in pairs(t or {}) do r[k]=v end
    return r
end
function W.index(t,x)
    for i,v in ipairs(t) do if x==v then return i end end
end
function W.next(t,x) return t[(W.index(t,x) or 0)%#t+1] end
function W.money(n,style)
    if n==nil then return "?" end
    local sign=n<0 and "-" or ""
    n=math.abs(n)
    if style=="Gold" then return sign..format("%.4fg",n/10000) end
    local g,s,c=floor(n/10000),floor(n/100)%100,n%100
    local a={}
    if g>0 then a[#a+1]=g.."g" end
    if s>0 then a[#a+1]=s.."s" end
    if c>0 or n==0 then a[#a+1]=c.."c" end
    return sign..table.concat(a," ")
end
-- Decimal gold or explicit g/s/c. Never convert fractional gold through a float.
function W.parseMoney(s)
    s=(s or ""):lower():gsub("^%s+",""):gsub("%s+$","")
    local g,f=s:match("^(%d+)%.?(%d*)$")
    if g then
        if #f>4 then return end
        local n=tonumber(g)*10000+tonumber((f.."0000"):sub(1,4))
        if W.int(n,0) then return n end
    else
        local n,seen=0,{}
        while #s>0 do
            local a,u,rest=s:match("^(%d+)%s*([gsc])%s*(.*)$")
            if not a or seen[u] then return end
            n=n+tonumber(a)*({g=10000,s=100,c=1})[u]
            seen[u],s=true,rest
        end
        if next(seen) and W.int(n,0) then return n end
    end
end
function W.ratio(rep,cost)
    if cost==nil or not rep or rep<=0 then return nil end
    if cost<=0 then return math.huge,0 end
    return rep*10000/cost, floor(cost*100/rep+0.5)
end
function W.rate(x)
    if not x then return "?" end
    return x==math.huge and "No cost" or format("%.1f",x)
end
function W.note(s)
    if print then print("|cff66d6c1Writ Planner|r  "..tostring(s)) end
end
function W.try(fn,...)
    if type(fn)~="function" then return nil end
    local ok,a,b,c,d,e,f,g,h,i,j=pcall(fn,...)
    if ok then return a,b,c,d,e,f,g,h,i,j end
    if W.db and W.db.debug and W.lastError~=a then W.lastError=a; W.note(a) end
end
function W.coords(d)
    return d and d.x and d.y and format("%.1f, %.1f",d.x,d.y) or "Unknown"
end
function W.validStop(d)
    return type(d)=="table" and W.int(d.map,1) and type(d.x)=="number" and type(d.y)=="number"
        and d.x>0 and d.y>0 and d.x<=100 and d.y<=100 and type(d.name)=="string" and #d.name>0
end
