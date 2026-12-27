-- Temporary previews. No calls to memory, discovery or affection commit functions.
local _, A = ...
local life = A.photoLife
local pools = {friendship=A.photoFriendship, farewell=A.photoFarewell,
 seasons={}, wishes={}, reflections={}, compassion={}, hints={}}
local function append(pool, lines)
 for _,v in ipairs(lines) do pool[#pool+1]=v end
end
for _,group in ipairs(A.photoHints) do append(pools.hints,group) end
for key,w in pairs(life.wishes) do
 if key~="home" or UnitFactionGroup("player")=="Alliance" then append(pools.wishes,w[1]) end
end
for _,v in ipairs(life.voices) do append(pools.reflections,v) end
for _,v in ipairs({life.company,life.will,life.rare}) do append(pools.reflections,v) end
for _,v in pairs(A.photoTender) do append(pools.compassion,v) end
local previous={}
local timer=CreateFrame("Frame")
timer:Hide()
local left=0
local function stop()
 timer:Hide()
 if A.photoActive then A.photoText(nil) end
 A.closePhotoBook()
end
timer:SetScript("OnUpdate",function(_,dt)
 left=left-dt
 if left<=0 or A.unsafe() or A.reading or A.cinema then stop() end
end)
function A.photo(key)
 if key=="off" then stop() return end
 if key=="names" then
  local z,s,k,kind,town=life.here()
  pools.names={}
  for i,name in ipairs(life.names[town and "town" or kind]) do
   pools.names[i]="I think I'll call this place ‘"..name.."’. Just between us."
  end
 elseif key=="seasons" then
  local season=A.photoSeason()
  pools.seasons={season[2],season[3],season[4]}
 end
 local pool=pools[key]
 if not pool and key~="diary" and key~="area" then
  print("/whisperingavatar photo hints, area, wishes, names, reflections, seasons, compassion, friendship, farewell, diary, off")
  return
 end
 stop()
 if A.unsafe() or A.cinema or A.reading then
  print("Wait for the greeting, close the map or diary and stand alone somewhere safe.") return
 end
 if key=="diary" then A.photoBook() return end
 if key=="area" then
  if not A.enabled("compass") or not A.enabled("area") then print("Enable Navigation and Area names first.") return end
  WhisperingAvatar_Area() return
 end
 local i=math.random(#pool)
 if pool[i]==previous[key] then i=i%#pool+1 end
 previous[key]=pool[i]
 A.photoText(pool[i])
 left=20
 timer:Show()
end
