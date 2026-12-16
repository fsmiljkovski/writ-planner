local _,W=...
function W.location(r,f)
    local ptr=r.destinations and r.destinations[f] or r.dest
    local stop=W.db.fixes[r.id] or W.stops[ptr]
    if not stop then return nil,"Unknown","Unknown" end
    local map=W.maps[stop.map]
    local live=not map and W.try(C_Map and C_Map.GetMapInfo,stop.map)
    return stop,map and map[1] or (live and live.name) or "Unknown",map and map[2] or "Unknown"
end
function W.route(rows,currentMap)
    local byKey,groups,counts={},{},{}
    for _,x in ipairs(rows) do
        if x.s.eligible then
            local d=x.stop or {}
            local k=x.zone..":"..tostring(d.id or d.name or x.r.id)
            if not byKey[k] then
                byKey[k]={key=k,stop=d,zone=x.zone,continent=x.continent,rows={}}
                groups[#groups+1]=byKey[k]
            end
            table.insert(byKey[k].rows,x)
            counts[x.zone]=(counts[x.zone] or 0)+1
        end
    end
    local map=W.maps[currentMap]
    table.sort(groups,function(a,b)
        if a.continent~=b.continent then
            if map and (a.continent==map[2] or b.continent==map[2]) then return a.continent==map[2] end
            return a.continent<b.continent
        end
        if a.zone~=b.zone then
            if map and (a.zone==map[1] or b.zone==map[1]) then return a.zone==map[1] end
            if counts[a.zone]~=counts[b.zone] then return counts[a.zone]>counts[b.zone] end
            return a.zone<b.zone
        end
        if #a.rows~=#b.rows then return #a.rows>#b.rows end
        return a.key<b.key
    end)
    return groups
end
function W.pin(d)
    if not W.validStop(d) then return false,"No known location." end
    local mode=W.db.pin
    if mode=="Off" then return false,"Waypoints are off in Settings." end
    local x,y=d.x/100,d.y/100
    if mode~="Map" and TomTom and TomTom.AddWaypoint then
        local id=W.try(TomTom.AddWaypoint,TomTom,d.map,x,y,{title=d.name,persistent=false})
        if id then return true,"TomTom pin set." end
    end
    if mode~="TomTom" and C_Map and C_Map.SetUserWaypoint and UiMapPoint and UiMapPoint.CreateFromCoordinates
        and W.try(C_Map.CanSetUserWaypointOnMap,d.map)~=false then
        local p=W.try(UiMapPoint.CreateFromCoordinates,d.map,x,y)
        if p and pcall(C_Map.SetUserWaypoint,p) then
            if C_SuperTrack then W.try(C_SuperTrack.SetSuperTrackedUserWaypoint,true) end
            return true,"Map waypoint requested."
        end
    end
    return false,"Pin unavailable. "..d.name.." at "..W.coords(d)..". Try TomTom."
end
