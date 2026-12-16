local _,W=...
local U={pool={},used={},page=1,tab=1,filter="All",tier="All tiers",zone="All zones",prof="All trades",query=""}
W.ui=U
U.ink="e8edf2"; U.gold="efc57e"; U.muted="a2b4c7"; U.teal="68dbc5"; U.red="ff9086"
U.card="182636"; U.bg="101a27"; U.line="2a3d50"
local function rgb(h)
    return tonumber(h:sub(1,2),16)/255,tonumber(h:sub(3,4),16)/255,tonumber(h:sub(5,6),16)/255
end
function U.tint(t,h,opacity)
    local r,g,b=rgb(h); t:SetColorTexture(r,g,b,opacity or 1)
end
function U.back(f,h)
    local t=f:CreateTexture(nil,"BACKGROUND"); t:SetAllPoints(); U.tint(t,h); return t
end
function U.hover(self)
    if not self.tip then return end
    GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
    if self.item and GameTooltip.SetItemByID then GameTooltip:SetItemByID(self.item)
    else GameTooltip:AddLine(self.tip,1,0.87,0.62,true) end
    GameTooltip:Show()
end
local function leave() GameTooltip:Hide() end
local function click(self,button) if self.action then self.action(button) end end
local function take(kind,x,y,w,h)
    local pool=U.pool[kind] or {}
    U.pool[kind]=pool
    local i=(U.used[kind] or 0)+1
    U.used[kind]=i
    local f=pool[i]
    if not f then
        if kind=="text" then
            f=U.frame:CreateFontString(nil,"OVERLAY","GameFontNormal")
            f:SetWordWrap(false); f:SetJustifyV("MIDDLE")
        elseif kind=="rect" then f=U.frame:CreateTexture(nil,"ARTWORK")
        else
            f=CreateFrame("Button",nil,U.frame)
            f:RegisterForClicks("LeftButtonUp","RightButtonUp")
            f.bg=U.back(f,U.line)
            f.hl=f:CreateTexture(nil,"HIGHLIGHT"); f.hl:SetAllPoints(); U.tint(f.hl,"85c9e6",0.14)
            f.label=f:CreateFontString(nil,"OVERLAY","GameFontNormal")
            f.label:SetPoint("LEFT",7,0); f.label:SetPoint("RIGHT",-7,0); f.label:SetWordWrap(false)
            f:SetScript("OnClick",click); f:SetScript("OnEnter",U.hover); f:SetScript("OnLeave",leave)
            f.icon=f:CreateTexture(nil,"ARTWORK"); f.icon:SetAllPoints(); f.icon:SetTexCoord(.07,.93,.07,.93)
        end
        pool[i]=f
    end
    f:ClearAllPoints(); f:SetPoint("TOPLEFT",U.frame,"TOPLEFT",x,-y)
    f:SetSize(math.max(1,w),math.max(1,h)); f:Show()
    return f
end
function U.rect(x,y,w,h,color)
    local f=take("rect",x,y,w,h); U.tint(f,color or U.card); return f
end
local function style(f,text,color,size,align)
    f:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF",size or 12,"")
    f:SetTextColor(rgb(color or U.ink)); f:SetJustifyH(align or "LEFT")
    f:SetText(tostring(text or ""))
end
function U.text(x,y,w,text,color,size,align,h)
    style(take("text",x,y,w,h or 22),text,color,size,align)
end
function U.btn(x,y,w,text,action,tip,active,h,color,align)
    local f=take("button",x,y,w,h or 26)
    f.action,f.tip,f.item=action,tip,nil
    f.icon:Hide()
    U.tint(f.bg,active and "205451" or "26394d",active==nil and 0 or 1)
    style(f.label,text,color or (active and U.teal or U.ink),12,align or "CENTER")
    return f
end
function U.action(x,y,w,label,fn,hint) return U.btn(x,y,w,label,fn,hint,false) end
function U.icon(x,y,id,size)
    local _,link,icon=W.AH.item(id)
    local f=U.btn(x,y,size,"",function()
        if link and IsShiftKeyDown() and ChatEdit_InsertLink then ChatEdit_InsertLink(link)
        elseif link and SetItemRef then SetItemRef("item:"..id,link,"LeftButton")
        else W.note((W.itemNames[id] or "Item").."  #"..id) end
    end,"Item #"..id,nil,size)
    f.icon:SetTexture(icon or 134400); f.icon:Show(); f.item=id
end
function U.cycle(x,y,w,items,key,obj,callback,tip)
    U.action(x,y,w,tostring(obj[key]).."  >",function()
        obj[key]=W.next(items,obj[key]); U.page=1; callback()
    end,tip)
end
function U.coin(n) return W.money(n,W.db.currency) end
function U.reset()
    for k,pool in pairs(U.pool) do for i=1,(U.used[k] or 0) do pool[i]:Hide() end end
    U.used={}
    if U.tab~=2 or U.detail or U.columns or U.zonePicker then U.search:Hide() end
    U.pages=1
end
function U.pager(count,y,step,noun)
    local per=math.max(1,math.floor((U.h-78-y)/step))
    U.pages=math.max(1,math.ceil(count/per))
    U.page=math.max(1,math.min(U.page,U.pages))
    local start=(U.page-1)*per+1
    local function move(n) U.page=U.page+n; W.draw() end
    U.text(22,U.h-68,U.w-245,count.." "..noun.."   /   Mouse wheel to page",U.muted)
    U.action(U.w-203,U.h-71,46,"<",function() move(-1) end)
    U.text(U.w-151,U.h-69,77,U.page.." / "..U.pages,U.gold,12,"CENTER")
    U.action(U.w-68,U.h-71,46,">",function() move(1) end)
    return start,math.min(count,start+per-1)
end
function U.change()
    W.status=nil; W.refresh(); W.draw()
end
function U.open(tab)
    W.status=nil; U.tab=tab; U.detail=nil; U.page=1; U.columns=nil
    U.craftID=nil; U.zonePicker=nil; U.zoneFocus=nil
    W.job=nil; W.analysisError=nil
    W.draw()
end
function U.show(id)
    U.detail=id; W.status=nil; W.draw()
end
function U.returnToList() U.detail=nil; W.status=nil; W.draw() end
function U.cardText(x,y,w,h,label,val,detail,col)
    U.rect(x,y,w,h)
    U.text(x+12,y+6,w-24,label,U.muted,12)
    U.text(x+12,y+29,w-24,val,col or U.ink,17)
    if detail then U.text(x+12,y+53,w-24,detail,U.muted,11) end
end
local function edit(parent)
    local e=CreateFrame("EditBox",nil,parent)
    U.back(e,"0a1421")
    e:SetAutoFocus(false); e:SetFontObject(ChatFontNormal or GameFontNormal)
    e:SetTextInsets(8,8,3,3)
    return e
end
function U.inputSetup()
    local e=edit(U.frame); U.search=e
    e:SetPoint("TOPLEFT",22,-100); e:SetSize(220,28)
    e:SetScript("OnEnterPressed",function(self)
        U.query=self:GetText():lower(); self:ClearFocus(); U.page=1; W.draw()
    end)
    e:SetScript("OnEscapePressed",function(self)
        U.query=""; self:SetText(""); self:ClearFocus(); U.page=1; W.draw()
    end)
    local p=CreateFrame("Frame",nil,U.frame)
    U.prompt=p
    p:SetSize(505,174); p:SetPoint("CENTER"); p:SetFrameStrata("FULLSCREEN_DIALOG")
    p:EnableMouse(true); U.back(p,"263b50")
    p.title=p:CreateFontString(nil,"OVERLAY","GameFontNormal")
    p.title:SetPoint("TOPLEFT",14,-11); p.title:SetWidth(475); p.title:SetJustifyH("LEFT")
    local viewport=CreateFrame("ScrollFrame",nil,p)
    viewport:SetPoint("TOPLEFT",14,-46); viewport:SetSize(477,70)
    local box=edit(viewport); p.box=box; p.viewport=viewport
    box:SetSize(477,70); viewport:SetScrollChild(box)
    viewport:EnableMouseWheel(true)
    viewport:SetScript("OnMouseWheel",function(self,delta)
        self:SetVerticalScroll(math.max(0,math.min(self:GetVerticalScrollRange(),self:GetVerticalScroll()-delta*36)))
    end)
    local function close() box:ClearFocus(); p:Hide() end
    local function submit()
        if p.save and not p.save(box:GetText()) then
            p.title:SetText("Invalid entry. "..p.hint); return
        end
        close(); U.change()
    end
    box:SetScript("OnEnterPressed",function() if p.save then submit() end end)
    box:SetScript("OnEscapePressed",close)
    local function button(label,x,fn)
        local b=CreateFrame("Button",nil,p,"UIPanelButtonTemplate")
        b:SetPoint("BOTTOMRIGHT",x,13); b:SetSize(106,26); b:SetText(label); b:SetScript("OnClick",fn)
        return b
    end
    p.ok=button("Apply",-128,submit); button("Close",-14,close); p:Hide()
end
function W.prompt(label,def,save,copy)
    local p=U.prompt
    p.save,p.hint=save,label
    p.title:SetText(label)
    if save then p.ok:Show() else p.ok:Hide() end
    p.box:SetMultiLine(copy or false)
    p.box:SetMaxLetters(copy and 30000 or 130)
    p.box:SetText(def or "")
    p.viewport:SetVerticalScroll(0)
    p:Show(); p.box:SetFocus(); p.box:HighlightText()
end
function U.amount(label,obj,key,lo,hi,currency)
    local hint=currency and "Gold (1.25 or 1g 25s)" or (lo.." to "..hi)
    W.prompt(label.."   /   "..hint..". Blank clears.",obj[key] and (currency and W.money(obj[key]) or tostring(obj[key])),function(txt)
        if txt=="" then obj[key]=nil; return true end
        local v
        if currency then v=W.parseMoney(txt) else v=tonumber(txt) end
        if W.int(v,lo,hi) then obj[key]=v; return true end
    end)
end
