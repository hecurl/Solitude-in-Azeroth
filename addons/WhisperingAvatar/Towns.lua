local _,addon=...
-- Match actual player zone names, never the currently browsed world map.
-- Keep aliases scoped to their zone, since building names can be reused.
local function key(s)
 return ((s or ""):lower():gsub("[%s%p]",""))
end
local capitals,zones={},{}
for _,name in ipairs(addon.townData.capitals) do capitals[key(name)]=true end
capitals.stormwind=true
capitals.shattrath=true
for zone,names in pairs(addon.townData.zones) do
 local group={}
 zones[key(zone)]=group
 for _,name in ipairs(names) do group[key(name)]=true end
end
function addon.inTown()
 if IsResting and IsResting() then return true end
 local real=key(GetRealZoneText())
 if capitals[real] then return true end
 local group=zones[real]
 if not group then return false end
 if group[key(GetSubZoneText())] then return true end
 if GetMinimapZoneText and group[key(GetMinimapZoneText())] then return true end
 return false
end
