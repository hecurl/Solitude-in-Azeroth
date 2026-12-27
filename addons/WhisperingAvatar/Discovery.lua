local _,addon=...
local driver=CreateFrame("Frame")
local seen={}
local function discover(name)
 local recording=addon.enabled("compass") and addon.enabled("discovery")
 if not name or not (recording or addon.enabled("diary")) then return end
 name=name:match("^%s*(.-)%s*$")
 if name=="" then return end
 local key=(GetRealZoneText() or "").."|"..name:lower()
 if seen[key] then return end
 if recording then seen[key]=true end
 if addon.note then addon.note("discover",name) end
end

-- Translate the client's own discovery strings into literal Lua patterns.
local patterns={}
local function pattern(s)
 if not s or s=="" then return end
 s=s:gsub("%%[0-9]+%$","%%"):gsub("%%s","\1"):gsub("%%d","\2")
 s=s:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])","%%%1")
 s=s:gsub("\1","(.+)"):gsub("\2","[0-9,. ]+")
 patterns[#patterns+1]="^"..s.."$"
end
pattern(ERR_ZONE_EXPLORED_XP or "Discovered %s: %d experience gained")
pattern(ERR_ZONE_EXPLORED or "Discovered: %s")
local function message(s)
 if type(s)~="string" then return end
 s=s:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")
 for _,p in ipairs(patterns) do
  local name=s:match(p)
  if name then discover(name) return end
 end
end
-- Use the compass scan as a second signal for discoveries with no chat line.
local lastMap,previous
local function norm(s)
 return s:lower():gsub("[^a-z0-9]",""):gsub("^the","")
end
function addon.checkDiscovery(map,known,history)
 if not addon.enabled("discovery") and not addon.enabled("diary") then previous=nil return end
 if previous and lastMap==map then
  local name=GetSubZoneText() or ""
  if name=="" then name=GetZoneText() or "" end
  local token=norm(name)
  for id in pairs(known) do
   if token~="" and not previous[id] and not (history and history[id]) and norm(id)==token then
    discover(name)
    break
   end
  end
 end
 lastMap,previous=map,known
end
for _,event in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","CHAT_MSG_SYSTEM",
 "CHAT_MSG_COMBAT_XP_GAIN","UI_INFO_MESSAGE","UI_ERROR_MESSAGE"}) do
 driver:RegisterEvent(event)
end
driver:SetScript("OnEvent",function(_,event,a,b)
 if event=="PLAYER_LOGIN" then
  TrailCompassDB=TrailCompassDB or {sites=true,fog=true,range=1500,size=1,top=0}
  TrailCompassDB.discoveries=TrailCompassDB.discoveries or {}
  seen=TrailCompassDB.discoveries
 elseif event=="PLAYER_ENTERING_WORLD" then
  previous=nil
 else
  message(type(a)=="string" and a or b)
 end
end)
