local frame=CreateFrame("Frame")
local db,scene,layer,preview,expires
local due,accent,tail,tick=0,0,0,0
local rand=math.random
local lengths={
 barn={4.41,5.83,5.75},
 birds={8.0,8.0,8.0,8.0,8.0,8.0},
 blackbird={4.47,7.19,4.34},
 cave={8.0,8.0,8.0,8.0},
 cicada={4.47,7.17,4.36},
 city={8.0,8.0,8.0,8.0,8.0,8.0},
 crow={4.61,7.05,4.34},
 cuckoo={4.77,6.87,4.36},
 depth={8.7,7.3},
 dove={6.23,3.62,6.15},
 eagle={5.27,5.19,5.54},
 frog={4.33,7.33,4.34},
 gull={5.89,4.06,6.05},
 hoot={4.65,5.09,6.25},
 inn={8.0,8.0,8.0,8.0,8.0},
 jungle={6.33,5.05,4.62},
 lark={4.33,5.61,6.05},
 mine={8.8,7.2},
 night={8.0,8.0,8.0,8.0},
 pecker={5.89,5.77},
 raven={5.07,4.91,6.01},
 song={5.23,5.63,5.14},
 sparrow={5.71,5.49,4.8},
 wind={8.24,7.76},
}
local bags,last={},{}
local function set(s)
 local t={}
 for v in s:gmatch("[^|]+") do t[v]=true end
 return t
end
local cities=set("Stormwind City|Stormwind|Ironforge|Darnassus|The Exodar|Orgrimmar|Thunder Bluff|Undercity|Silvermoon City|Shattrath City|Dalaran")
local towns=set("Goldshire|Kharanos|Dolanaar|Brill|Razor Hill|Bloodhoof Village|The Crossroads|Ratchet|Booty Bay|Gadgetzan|Everlook|Darkshire|Lakeshire|Southshore|Tarren Mill|Auberdine|Astranaar|Menethil Harbor|Thelsamar|Stonard|Theramore Isle|Feathermoon Stronghold|Cenarion Hold|Honor Hold|Thrallmar|Valgarde|Warsong Hold|Valiance Keep|Vengeance Landing|Wintergarde Keep|Moa'ki Harbor|Area 52|Telaar|Garadar|Freewind Post|Sentinel Hill|Chillwind Camp|Camp Taurajo|Hammerfall|Refuge Pointe|Light's Hope Chapel")
local groups={
 forest="wild",field="wild",marsh="wild",jungle="wild",coast="wild",snow="wild",desert="wild",haunted="wild",
 mine="cave",crypt="cave",ruins="cave",fel="cave"
}
local habitats={}
local function region(k,s)
 for z in pairs(set(s)) do habitats[z]=k end
end
region("field","Westfall|Mulgore|Arathi Highlands|Hillsbrad Foothills|Nagrand|The Barrens|Redridge Mountains")
region("marsh","Wetlands|Dustwallow Marsh|Swamp of Sorrows|Zangarmarsh")
region("jungle","Stranglethorn Vale|Un'Goro Crater|Sholazar Basin|Feralas")
region("haunted","Duskwood|Deadwind Pass|Ghostlands|Eastern Plaguelands|Western Plaguelands|Tirisfal Glades|Silverpine Forest|Felwood")
region("snow","Icecrown|The Storm Peaks|Dun Morogh|Winterspring|Dragonblight|Zul'Drak|Alterac Mountains|Borean Tundra")
region("desert","Tanaris|Silithus|Badlands|Searing Gorge|Burning Steppes|Blasted Lands|Hellfire Peninsula|Netherstorm|Desolace|Thousand Needles")
region("fel","Shadowmoon Valley")
local function has(s,words)
 for w in words:gmatch("[^|]+") do if s:find(w,1,true) then return true end end
end
local function location()
 local z=GetRealZoneText() or ""
 local s=GetSubZoneText() or ""
 local l=s:lower()
 local city=cities[z] or cities[GetZoneText() or ""]
 if l:match("%f[%a]inn%f[%A]") or has(l,"tavern|alehouse|the gilded rose|the pig and whistle|the blue recluse|a hero's welcome|the filthy animal|the ledgermain lounge|the broken tusk") then return "inn" end
 if has(l,"catacomb|crypt|tomb|graveyard|cemetery|mausoleum|burial|sepulcher of|raven hill cemetery|necropolis") then return "crypt" end
 if l:match("%f[%a]mines?%f[%A]") or has(l,"quarry|excavation|digsite") then return "mine" end
 if has(l,"cavern|cave|grotto|barrow den|sewers|the underbelly|hollow den|lair|burrow|tunnel|hive'") then return "cave" end
 if has(l,"legion hold|forge camp|demon fall|fel fire|fel pit|demon's|throne of kil'jaeden") then return "fel" end
 if has(l,"ruins|abandoned|haunted|ghost town|deadwind ravine|raven hill|darkshire graveyard") then return "ruins" end
 if IsIndoors() then
  if city and has(l,"bank|auction house|forge|bazaar|market|trade district|commons|valley of strength") then return "town" end
  if not city and IsResting() then return "inn" end
  return "quiet"
 end
 if city then return "city" end
 if towns[s] or towns[z] or has(l," village| bazaar| market| trading post") then return "town" end
 if z=="" or z=="The Frozen Sea" then return "quiet" end
 if has(l,"shore|beach|coast|harbor|strand|ocean|landing dock") then return "coast" end
 if has(l,"marsh|swamp|fen |pond|bog ") then return "marsh" end
 if has(l,"glacier|iceberg|snowfield") then return "snow" end
 return habitats[z] or "forest"
end
local function pick(k,n)
 local b=bags[k]
 if not b or #b==0 then
  b={}
  for i=1,n do b[i]=i end
  for i=n,2,-1 do local j=rand(i) b[i],b[j]=b[j],b[i] end
  if b[n]==last[k] then b[1],b[n]=b[n],b[1] end
  bags[k]=b
 end
 last[k]=table.remove(b)
 return last[k]
end
local function native(path)
 PlaySoundFile("Sound\\"..path..".wav")
end
local function detail(k,now,night)
 if k=="inn" then
  native("doodad\\be_campfire0"..rand(2))
 elseif not night and rand(4)==1 then
  local z=GetRealZoneText()
  local bell=(z=="Darnassus" and "nightelf") or (z=="Thunder Bluff" and "tribal") or (UnitFactionGroup("player")=="Horde" and "horde" or "alliance")
  native("doodad\\belltoll"..bell)
 end
end
-- Day / night / twilight. Empty periods use only the background.
local pools={
 forest={"sparrow lark pecker cuckoo blackbird","hoot barn song","blackbird lark song hoot"},
 field={"sparrow crow lark blackbird","barn hoot","crow blackbird barn"},
 marsh={"frog lark sparrow cicada","frog hoot barn","frog blackbird song"},
 jungle={"jungle cicada pecker","frog hoot cicada","jungle frog cicada"},
 coast={"gull wind","wind","gull wind"},
 snow={"eagle wind raven","wind hoot","raven wind"},
 desert={"wind eagle cicada","wind","wind crow"},
 haunted={"crow raven pecker wind","raven hoot barn","crow hoot raven"},
 city={"sparrow dove","","dove sparrow"},
 town={"sparrow","barn","sparrow"},
 inn={"room"},
 cave={"depth"},
 mine={"mine depth"},
 ruins={"raven","hoot"},
 crypt={"raven",""},
 fel={"wind"}
}
local beds={city="city",town="city",inn="inn",cave="cave",mine="cave",crypt="depth",fel="depth",ruins="wind"}
local function choose(key,list)
 local a={}
 for s in list:gmatch("%S+") do a[#a+1]=s end
 return a[pick(key,#a)]
end
local function play(k,soft,now)
 local j=pick(k,#lengths[k])
 PlaySoundFile("Interface\\AddOns\\TheSoundOfThousands\\Audio\\"..k..j..(soft and "s" or "")..".wav")
 tail=math.max(tail,now+lengths[k][j])
end
local function clear()
 scene,layer=nil,nil
end
local callAt,phase,focus,blocked=0,nil,nil,0
local function update(now)
 if preview and now>=expires then preview,focus=nil,nil clear() end
 if not db.enabled or UnitAffectingCombat("player") or UnitIsDeadOrGhost("player") or UnitOnTaxi("player") or IsInInstance() or (IsSubmerged and IsSubmerged()) then
  if scene then clear() end
  return
 end
 local h=GetGameTime()
 local night=h>=21 or h<5
 local period=night and 2 or ((h<8 or h>=18) and 3 or 1)
 local k=preview or location()
 local group=groups[k] or k
 local mode=not focus and db[group]
 local soft=mode=="soft"
 local street=k=="city" or k=="town"
 local sound=beds[k]
 if group=="wild" and k~="snow" and k~="desert" and k~="coast" then
  if night then sound="night" elseif k~="haunted" and k~="jungle" then sound="birds" end
 end
 if k~=scene or period~=phase then
  clear()
  scene,layer,phase=k,sound,period
  due=math.max(now+.25,tail-.9)
  accent=due+rand(5,9)
  callAt=due+(preview and 2 or rand(19,36))
  blocked=due
 end
 if mode=="off" or not pools[k] then return end
 if focus then
  if now>=due then play(focus,soft,now) due=tail+1 end
  return
 end
 if now>=due and sound and (not groups[k] or now>=blocked) then
  play(sound,soft or (street and night) or (k=="town" and mode~="lively") or (k=="inn" and h<5),now)
  local delay
  if k=="city" then delay=night and rand(12,20) or rand(68,72)/10
  elseif k=="town" then delay=night and rand(25,42) or rand(13,21)
  elseif k=="inn" then delay=h<5 and rand(20,32) or rand(12,22)
  elseif group=="wild" then delay=rand(36,68)
  else delay=rand(32,62) end
  due=now+delay*(soft and 1.5 or 1)
 end
 if blocked>now then return end
 if now>=callAt then
  local pool=pools[k][period] or pools[k][1]
  if pool~="" then
   local v=choose(k..period,pool)
   if v=="room" then
    if db.details and not soft then detail(k,now,night) end
   else play(v,soft,now) end
  end
  local pause=street and rand(60,120) or group=="cave" and rand(48,98) or rand(43,87)
  callAt=now+(preview and 11 or pause*(soft and 1.55 or 1))
  blocked=now+11
 elseif street and now>=accent and db.details and not soft then
  detail(k,now,night)
  accent=now+(k=="city" and rand(42,80) or rand(55,100))*(night and 2 or 1)
  blocked=now+4
 end
end
local aliases={owl="hoot",robin="lark",nightingale="song",woodpecker="pecker",crickets="night",pigeon="dove",seagull="gull"}
local valid=set("city|town|inn|wild|cave")
local function say(s) DEFAULT_CHAT_FRAME:AddMessage("|cffdfbc83The Sound of Thousands|r  "..s) end
SLASH_THESOUNDOFTHOUSANDS1="/tsot"
SlashCmdList.THESOUNDOFTHOUSANDS=function(msg)
 if not db then return end
 local a,b=msg:lower():match("^%s*(%w*)%s*(%w*)")
 if a=="test" or a=="hear" then
  b=aliases[b] or b
  if b=="wild" then b="forest" end
  local sample=lengths[b] and (a=="hear" or not pools[b])
  if not sample and not pools[b] then say("Try /tsot test city or /tsot hear owl") return end
  local target=sample and "forest" or b
  if not db.enabled or (not sample and db[groups[target] or target]=="off") then say("Enable the addon and scene first.") return end
  preview=target
  focus=sample and b or nil
  expires=math.max(GetTime(),tail)+(sample and 18 or 32)
  clear()
  say("Previewing "..b.."  |  /tsot auto to end")
  return
 elseif a=="auto" then
 elseif a=="off" or a=="on" then db.enabled=a=="on"
 elseif valid[a] and (b=="soft" or b=="off" or b=="lively") then db[a]=b
 elseif a=="details" and (b=="on" or b=="off") then db[a]=b=="on"
 else
  say((db.enabled and (focus or scene or "paused") or "off").."  |  details "..(db.details and "on" or "off"))
  say("/tsot on, off, auto, test city, hear owl, details on/off")
  for _,k in ipairs({"city","town","inn","wild","cave"}) do say("/tsot "..k.." lively/soft/off  ("..(db[k] or "default")..")") end
  return
 end
 preview,focus=nil,nil
 clear()
 say(a.." "..b)
end
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("PLAYER_LEAVING_WORLD")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:SetScript("OnEvent",function(self,event)
 if event=="PLAYER_LOGIN" then
  TheSoundOfThousandsDB=TheSoundOfThousandsDB or {}
  db=TheSoundOfThousandsDB
  if db.enabled==nil then db.enabled=true end
  if not db.quietMix then db.details=false db.quietMix=true end
 elseif event=="PLAYER_LEAVING_WORLD" then
  self:SetScript("OnUpdate",nil) preview,focus=nil,nil clear()
 else
  self:SetScript("OnUpdate",function(_,elapsed)
   tick=tick+elapsed
   if db and tick>=.5 then tick=0 update(GetTime()) end
  end)
 end
end)
