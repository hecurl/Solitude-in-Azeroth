local f = CreateFrame("Frame", nil, UIParent)
f:SetAllPoints(UIParent)
f:SetFrameStrata("BACKGROUND")
f:SetFrameLevel(0)
local veil = f:CreateTexture(nil,"BACKGROUND")
veil:SetAllPoints(f)
veil:SetTexture(1,1,1,1)
veil:SetAlpha(0)
local db, preview, expires
local clock, elapsedFade, duration = 0, 5, 5
local current, start, goal = {0,0,0,0},{0,0,0,0},{0,0,0,0}
local function aim(r,g,b,a,seconds)
    if goal[1]==r and goal[2]==g and goal[3]==b and goal[4]==a then return end
    for i=1,4 do start[i]=current[i] end
    goal[1],goal[2],goal[3],goal[4]=r,g,b,a
    elapsedFade,duration=0,seconds
end
-- Server minutes, RGB and opacity.
local keys={
 {0,.15,.20,.30,.45},{180,.15,.20,.30,.45},
 {240,.19,.23,.34,.30},{300,.50,.41,.51,.15},
 {360,1,.72,.46,.08},{420,1,.72,.46,0},
 {1020,1,.72,.46,0},{1080,1,.68,.33,.08},
 {1140,.95,.42,.20,.12},{1200,.24,.29,.48,.20},
 {1320,.15,.20,.30,.35},{1440,.15,.20,.30,.45}
}
local function mix(x,y,t) return x+(y-x)*t end
local function light(m)
    for i=2,#keys do
        local x,y=keys[i-1],keys[i]
        if m<=y[1] then
            local t=(m-x[1])/(y[1]-x[1])
            return mix(x[2],y[2],t),mix(x[3],y[3],t),mix(x[4],y[4],t),mix(x[5],y[5],t)
        end
    end
end
-- Count days from March so January/February and leap years roll over cleanly.
local floor=math.floor
local function nightSlot(hour)
    local _,mo,d,y
    if CalendarGetDate then _,mo,d,y=CalendarGetDate() end
    if not (mo and d and y) then
        local t=date("*t",time()+((hour-tonumber(date("%H"))+12)%24-12)*3600)
        mo,d,y=t.month,t.day,t.year
    end
    if mo<3 then mo,y=mo+12,y-1 end
    local n=365*y+floor(y/4)-floor(y/100)+floor(y/400)+floor((153*(mo-3)+2)/5)+d
    if hour<12 then n=n-1 end
    -- Stable pseudo-random hour, without touching other addons' random state.
    local seed=(n*n)%2147483647
    return floor(((seed*48271)%2147483647)/2147483647*6)
end
local function blocked()
    if GetNumRaidMembers()>0 or GetNumPartyMembers()>0 then return "group" end
    local inside,kind=IsInInstance()
    if inside and (kind=="raid" or kind=="party") then return "instance" end
    if IsIndoors and IsIndoors() then return "indoors" end
end
local samples={dawn=360,dusk=1140,night=0,deep=0,day=720}
local function refresh()
    if preview and GetTime()>=expires then preview=nil end
    if db.off then aim(0,0,0,0,1) return "off" end
    local reason=blocked()
    if reason then aim(current[1],current[2],current[3],0,5) return "paused ("..reason..")" end
    local h,m=GetGameTime()
    local r,g,b,a=light(samples[preview] or h*60+m)
    local deep=preview=="deep" or (not preview and (h>=22 or h<4) and (h+2)%24==nightSlot(h))
    if deep then r,g,b,a=.08,.11,.19,.60 end
    aim(r,g,b,a,preview and 1 or 5)
    return (preview and ("preview "..preview) or "auto")..format(" | target %d%%",floor(a*100+.5))
end
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent",function()
    if type(SeelingNightDB)~="table" then SeelingNightDB={} end
    db=SeelingNightDB
    refresh()
    f:SetScript("OnUpdate",function(_,dt)
        clock=clock+dt
        if clock>=.5 then clock=0 refresh() end
        if elapsedFade>=duration then return end
        elapsedFade=math.min(duration,elapsedFade+dt)
        local t=elapsedFade/duration
        t=t*t*(3-2*t)
        for i=1,4 do current[i]=mix(start[i],goal[i],t) end
        veil:SetVertexColor(current[1],current[2],current[3])
        veil:SetAlpha(current[4])
    end)
end)
SLASH_SEELINGNIGHT1="/seeling"
SLASH_SEELINGNIGHT2="/seelingnight"
SlashCmdList.SEELINGNIGHT=function(msg)
    if not db then return end
    local cmd=msg:lower():match("^%s*(.-)%s*$")
    if samples[cmd] then
        if db.off then print("Seeling Night is off. Use /seeling on first.") return end
        preview,expires=cmd,GetTime()+30
    elseif cmd=="off" or cmd=="on" or cmd=="auto" then
        db.off=cmd=="off"
        preview=nil
    elseif cmd~="status" then
        print("/seeling day | dawn | dusk | night | deep (30s outdoor solo previews)")
        print("/seeling auto | on | off | status")
        return
    end
    print("Seeling Night - "..refresh())
end
