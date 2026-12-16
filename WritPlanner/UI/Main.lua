local _,W=...
local U=W.ui
local tabs={"Overview","All Writs","Planner","Delivery","Settings","Compare","Milestones","Shopping"}
local function bounds()
    return UIParent:GetWidth(),UIParent:GetHeight()
end
function U.applySize()
    local w,h=bounds()
    local db,f=W.db,U.frame
    local scale=math.min(db.scale/100,(w-8)/820,(h-8)/530)
    f:SetScale(scale)
    local mw,mh=math.max(820,math.floor((w-8)/scale)),math.max(530,math.floor((h-8)/scale))
    if f.SetResizeBounds then f:SetResizeBounds(820,530,mw,mh)
    elseif f.SetMinResize then f:SetMinResize(820,530); f:SetMaxResize(mw,mh) end
    f:SetSize(math.min(mw,db.width),math.min(mh,db.height))
    f:ClearAllPoints(); f:SetPoint("CENTER",UIParent,"CENTER",db.x,db.y)
end
local function saveSize(f)
    f:StopMovingOrSizing()
    local x,y=f:GetCenter()
    if x and y then
        W.db.x=math.floor(x-UIParent:GetWidth()/f:GetScale()/2+.5)
        W.db.y=math.floor(y-UIParent:GetHeight()/f:GetScale()/2+.5)
    end
    W.db.width=math.floor(f:GetWidth()+.5); W.db.height=math.floor(f:GetHeight()+.5)
    W.draw()
end
function W.visible() return U.frame and U.frame:IsShown() end
function W.draw()
    if not W.visible() or not W.model then return end
    local m,w,h=W.model,math.floor(U.frame:GetWidth()),math.floor(U.frame:GetHeight())
    U.w,U.h=w,h; U.reset()
    U.rect(0,0,w,3,"4ccab4")
    U.text(22,14,192,"Writ Planner",U.gold,20,"LEFT",27)
    local state=W.AH.failure and "API error" or (W.AH.available() and "Auctionator" or "Manual pricing")
    U.text(208,16,w-360,state.."   /   "..m.known.."/"..#m.rows.." priced   /   "..W.db.mode.."   /   "..W.db.inventory,U.muted,12)
    U.action(w-152,14,89,"Refresh",function() W.AH.invalidate(); W.Character.cachedRank=nil; U.change() end,"Refresh inventory, quests and Auctionator prices")
    U.btn(w-56,14,34,"X",function() U.frame:Hide() end,"Close",false,26,U.gold)
    local width=(w-38)/#tabs
    for j,i in ipairs({1,2,3,6,7,8,4,5}) do U.btn(22+(j-1)*width,52,width-6,tabs[i],function() U.open(i) end,nil,U.tab==i,31) end
    U.rect(22,90,w-44,1,U.line)
    if U.craftID then U.crafting()
    elseif U.zonePicker then U.chooseZone()
    elseif U.detail then U.details()
    elseif U.columns then U.preferences()
    else ({U.overview,U.browse,U.planner,U.delivery,U.settings,U.compare,U.milestones,U.shopping})[U.tab]() end
    U.rect(22,h-38,w-44,1,U.line)
    local bank=m.ctx.cached and ("Cached bank "..(W.try(date,"%d %b %H:%M",m.ctx.cached) or "").."   /   ") or ""
    local msg=bank.."AH estimates only. Check stock and prices before buying.    ? = unknown"
    if m.changed then msg=bank.."Plan inputs changed. Review in Planner before shopping." end
    U.text(22,h-32,w-74,W.status or msg,(W.status or m.changed) and U.gold or U.muted,11)
    U.syncMinimap()
end

-- Save an angle, not screen coordinates. The minimap may change size or
-- switch between round and square during the session.
function U.rim(angle,w,h,square)
    local r=math.rad(angle)
    local x,y=math.cos(r),math.sin(r)
    local scale=square and math.max(math.abs(x),math.abs(y)) or 1
    return (w/2+3)*x/scale,(h/2+3)*y/scale
end
local function place(b)
    if b:GetParent()~=U.mount then return end
    local x,y=U.rim(W.db.miniAngle,Minimap:GetWidth(),Minimap:GetHeight(),W.try(GetMinimapShape)=="SQUARE")
    b:ClearAllPoints()
    b:SetPoint("CENTER",U.mount,"CENTER",x,y)
end
local function follow(b)
    local cx,cy=Minimap:GetCenter()
    if not cx then return end
    local x,y=GetCursorPosition()
    local scale=Minimap:GetEffectiveScale()
    x,y=x/scale-cx,y/scale-cy
    if x*x+y*y<4 then return end
    local angle=math.floor(math.deg(math.atan2(y,x))+0.5)%360
    if angle~=W.db.miniAngle then
        W.db.miniAngle=angle
        place(b)
    end
end
local function stopDrag(b)
    if b.dragging then
        b.dragging=nil
        b:SetScript("OnUpdate",nil)
    end
end
function U.syncMinimap()
    local b=U.mini
    if not b then return end
    if W.db.miniLocked or not W.db.mini then stopDrag(b) end
    if b:IsShown()~=W.db.mini then b:SetShown(W.db.mini) end
    if b.lastAngle~=W.db.miniAngle then place(b); b.lastAngle=W.db.miniAngle end
end
function W.minimap()
    if not Minimap or U.mini then return end
    -- A separate mount inherits minimap visibility and scale without having
    -- button collectors take over dragging. Respect explicit reparenting.
    U.mount=CreateFrame("Frame",nil,Minimap)
    U.mount:SetAllPoints(Minimap)
    local b=CreateFrame("Button","WritPlannerMinimap",U.mount)
    U.mini=b; b:SetSize(32,32)
    b:SetFrameStrata("MEDIUM")
    b:SetFrameLevel(Minimap:GetFrameLevel()+8)
    local back=b:CreateTexture(nil,"BACKGROUND")
    back:SetTexture(136467); back:SetSize(24,24); back:SetPoint("CENTER")
    local icon=b:CreateTexture(nil,"ARTWORK")
    icon:SetTexture("Interface\\Icons\\INV_Misc_Note_01")
    icon:SetTexCoord(.07,.93,.07,.93)
    icon:SetSize(21,21); icon:SetPoint("CENTER")
    if b.CreateMaskTexture and icon.AddMaskTexture then
        local mask=b:CreateMaskTexture()
        mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask","CLAMPTOBLACKADDITIVE","CLAMPTOBLACKADDITIVE")
        mask:SetAllPoints(icon); icon:AddMaskTexture(mask)
    else
        icon:SetSize(17,17)
    end
    local ring=b:CreateTexture(nil,"OVERLAY")
    ring:SetTexture(136430); ring:SetSize(53,53); ring:SetPoint("TOPLEFT",0,0)
    b:SetHighlightTexture(136477)
    b:RegisterForClicks("LeftButtonUp","RightButtonUp")
    b:RegisterForDrag("LeftButton")
    b:SetScript("OnMouseDown",function(self) self.moved=nil end)
    b:SetScript("OnDragStart",function(self)
        self.moved=true
        if W.db.miniLocked or self:GetParent()~=U.mount then return end
        GameTooltip:Hide()
        self.dragging=true
        self:SetScript("OnUpdate",follow)
        follow(self)
    end)
    b:SetScript("OnDragStop",stopDrag)
    b:SetScript("OnHide",stopDrag)
    b:SetScript("OnClick",function(self,key)
        if self.moved then return end
        W.open(key=="RightButton" and "settings" or "")
    end)
    b:SetScript("OnEnter",function(self)
        if self.dragging then return end
        self.tip="Writ Planner\nLeft-click to toggle   /   Right-click for settings\n"..
            (W.db.miniLocked and "Position locked" or "Drag around the minimap")..
            "\n/writ reseticon to restore"
        U.hover(self)
    end)
    b:SetScript("OnLeave",function() GameTooltip:Hide() end)
    local function reposition() place(b) end
    Minimap:HookScript("OnSizeChanged",reposition)
    b:SetScript("OnShow",reposition)
    U.syncMinimap()
end
local function build()
    local f=CreateFrame("Frame","WritPlannerWindow",UIParent)
    U.frame=f; f:Hide(); f:SetFrameStrata("DIALOG"); f:SetClampedToScreen(true)
    f:SetMovable(true); f:SetResizable(true); f:EnableMouse(true); f:RegisterForDrag("LeftButton")
    U.back(f,U.bg); U.applySize()
    f:SetScript("OnDragStart",function(self) self:StartMoving() end)
    f:SetScript("OnDragStop",saveSize)
    f:EnableMouseWheel(true)
    f:SetScript("OnMouseWheel",function(_,d)
        if U.pages>1 and not U.prompt:IsShown() then U.page=U.page-d; W.draw() end
    end)
    f:SetScript("OnHide",function() W.job=nil; U.prompt:Hide(); U.search:ClearFocus() end)
    local grip=CreateFrame("Button",nil,f)
    grip:SetSize(22,22); grip:SetPoint("BOTTOMRIGHT",-3,4)
    grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    grip:SetScript("OnMouseDown",function() f:StartSizing("BOTTOMRIGHT") end)
    grip:SetScript("OnMouseUp",function() saveSize(f) end)
    U.inputSetup()
    if UISpecialFrames then table.insert(UISpecialFrames,"WritPlannerWindow") end
end
function W.open(command)
    command=(command or ""):lower():match("^%s*(.-)%s*$")
    if command=="reseticon" then
        W.db.mini,W.db.miniLocked,W.db.miniAngle=true,false,225
        if U.mini then U.mini.lastAngle=nil end
        U.syncMinimap(); W.draw()
        return
    end
    if not U.frame then build() end
    if command=="" and W.visible() then U.frame:Hide(); return end
    if command=="resetwindow" then
        W.db.x,W.db.y,W.db.scale,W.db.width,W.db.height=0,0,100,1000,652; U.applySize()
    end
    if command=="refresh" then W.Character.cachedRank=nil end
    W.AH.invalidate()
    W.status=nil
    W.refresh()
    U.frame:Show()
    local tab=({settings=5,compare=6,milestones=7,shopping=8,planner=3,delivery=4,all=2,overview=1})[command]
    if tab then U.open(tab) else W.draw() end
end
