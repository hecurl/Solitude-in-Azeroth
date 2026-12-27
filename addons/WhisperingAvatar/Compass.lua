local _,addon=...
local f=CreateFrame("Frame","WhisperingAvatarBar",UIParent)
f:SetSize(260.8,64)
f:SetPoint("TOP",0,0)
f:SetFrameStrata("MEDIUM")
f:EnableMouse(false)
-- The location and navigation row share a single fade timer.
local strip=CreateFrame("Frame",nil,f)
strip:SetAllPoints(f)
strip:EnableMouse(false)
local title=f:CreateFontString(nil,"OVERLAY")
title:Hide()
title:SetPoint("TOP",f,"TOP",0,-2)
title:SetTextColor(1,1,1,1)
title:SetShadowColor(0,0,0,1)
title:SetShadowOffset(1,-1)
local displayFont="Interface\\AddOns\\WhisperingAvatar\\WayfarerDisplay.ttf"
local dirs={}
local lastName,wantedName
local progress=1
local function setName(name)
 lastName=name
 local font=name:find("[\128-\255]") and STANDARD_TEXT_FONT or displayFont
 for size=14,9,-1 do
  if not title:SetFont(font,size) then font=STANDARD_TEXT_FONT title:SetFont(font,size) end
  title:SetText(string.upper(name))
  if title:GetStringWidth()<=310 or size==9 then
   for i,t in ipairs(dirs) do
    t:SetFont(font,size)
   end
   break
  end
 end
end
local function updateName()
 local name=GetSubZoneText()
 if not name or name=="" then name=GetRealZoneText() end
 if not name or name=="" then name=GetZoneText() end
 if name and name~="" then wantedName=name end
end
-- Swap text only when invisible. A quick reversal restores the old title.
local function fadeName(dt,visible)
 if not wantedName then return end
 if not lastName or not visible then
  if wantedName~=lastName then setName(wantedName) end
  progress=1
 elseif wantedName~=lastName then
  progress=math.max(0,progress-dt/.75)
  if progress<=.00001 then
   progress=0
   setName(wantedName)
  end
 else
  progress=math.min(1,progress+dt/.75)
 end
 title:SetAlpha(progress*progress*(3-2*progress))
end
local db,zone,map,known,px,py,cx,cy
local function place(o,x,y)
 o:ClearAllPoints()
 o:SetPoint("CENTER",f,"CENTER",x,y)
end
local function icon(file,size)
 local t=strip:CreateTexture(nil,"ARTWORK")
 t:SetTexture("Interface\\AddOns\\WhisperingAvatar\\Art\\"..file)
 t:SetSize(size,size)
 return t
end
local function label(size,r,g,b)
 local t=strip:CreateFontString(nil,"OVERLAY")
 t:SetFont(STANDARD_TEXT_FONT,size,"OUTLINE")
 t:SetTextColor(r,g,b)
 t:SetShadowOffset(1,-1)
 t:SetShadowColor(0,0,0,1)
 return t
end
local dial=icon("Dial",44)
local north=icon("North",28)
north:SetDrawLayer("OVERLAY")
place(dial,0,-10)
place(north,0,-10)
dial:Hide()
north:Hide()
-- Inverse texture rotation. The gold end points to geographic north.
local function turnDial(face)
 local a,b=.35*math.cos(face),.35*math.sin(face)
 north:SetTexCoord(.5-a-b,.5+b-a, .5-a+b,.5+b+a,
                   .5+a-b,.5-b-a, .5+a+b,.5-b+a)
end
local needle=icon("Needle",10)
place(needle,0,7)
for i,name in ipairs({"N","E","S","W"}) do
 local t=strip:CreateFontString(nil,"OVERLAY")
 if not t:SetFont(displayFont,14) then t:SetFont(STANDARD_TEXT_FONT,14) end
 t:SetTextColor(1,1,1,1)
 t:SetShadowColor(0,0,0,1)
 t:SetShadowOffset(1,-1)
 t:SetText(name)
 dirs[i]=t
end
local pools={{},{},{}}
local function marker(k,i)
 local pool=pools[k]
 if pool[i] then return pool[i] end
 local m
 if k==3 then
  m=label(14,.49,.89,1)
  m:SetText("?")
 else
  m=icon(k==1 and "Arch" or "Wing",18)
 end
 pool[i]=m
 return m
end
local v=icon("Cross",20)
v:SetDrawLayer("OVERLAY")
v:Hide()
local function delta(a) return (a+180)%360-180 end
local function angle(x,y)
 local dx,dy=(x-px)*1.5,py-y
 if dx==0 and dy==0 then return 0,0 end
 return math.deg(math.atan2(dx,dy)),dx*dx+dy*dy
end
local function opened() return WorldMapFrame and WorldMapFrame:IsShown() end
-- Infer moving decks from sustained map motion beyond personal movement.
local lastX,lastY,lastMap,lastTime,lastSpeed
local drifting,deckUntil,ship=0,0,false
local function trackDeck()
 local now=GetTime()
 if not px or not zone or opened() or UnitOnTaxi("player") or UnitIsDeadOrGhost("player") then
  lastTime,drifting=nil,0
  return
 end
 local speed=GetUnitSpeed and GetUnitSpeed("player") or nil
 if lastTime and lastMap==map and now-lastTime<.55 then return end
 if lastTime and lastMap==map and now-lastTime<=1.5 then
  local _,dist=angle(lastX,lastY)
  local rate=math.sqrt(dist)*zone.width/(1.5*(now-lastTime))
  local own=speed and math.max(speed,lastSpeed or 0) or 7
  if rate>own+3 and rate<65 and not (IsFalling and IsFalling())
     and not (IsFlying and IsFlying()) and (speed or not (IsMounted and IsMounted())) then
   drifting=drifting+1
   if drifting>=2 then deckUntil=now+6 end
  else drifting=0 end
 else drifting=0 end
 lastX,lastY,lastMap,lastTime,lastSpeed=px,py,map,now,speed
end
local function travelling()
 return ship or UnitOnTaxi("player") or GetTime()<deckUntil
end
addon.travel=travelling
local function grounded()
 return not UnitIsDeadOrGhost("player") and not travelling()
  and not (IsFlying and IsFlying()) and not (IsFalling and IsFalling())
end
-- Stable per-map 7-yard cells. The diagonal stays below ten yards.
-- Pack 24 adjacent cells per numeric entry without storing repeated samples.
local function cell(x,y)
 local u=math.floor(x*zone.width/7)
 local v=math.floor(y*zone.width/10.5)
 return v*65536+math.floor(u/24),2^(u%24)
end
local function walked(p)
 local rows=db.walk7[map:lower()]
 if not rows or not zone then return false end
 local row,bit=cell(p[1]/100,p[2]/100)
 return (rows[row] or 0)%(2*bit)>=bit
end
local function remember()
 local z=map:lower()
 local rows=db.walk7[z] or {}
 db.walk7[z]=rows
 local row,bit=cell(px,py)
 local bits=rows[row] or 0
 if bits%(2*bit)<bit then rows[row]=bits+bit end
 local name=GetSubZoneText()
 if name and name~="" then
  db.names[z]=db.names[z] or {}
  db.names[z][name:lower()]=true
 end
end
local continent,readable
local function token(name)
 return (name:lower():gsub("[^a-z0-9]",""):gsub("^the",""))
end
local function scan()
 known={}
 continent=GetCurrentMapContinent and GetCurrentMapContinent() or nil
 readable=false
 if not zone then return end
 local z=map:lower()
 local saved=db.revealed[z] or {}
 local savedBefore={}
 local recording=addon.enabled("discovery")
 for id in pairs(saved) do known[id]=true savedBefore[id]=true end
 local names={}
 local prefix=(GetRealZoneText() or "").."|"
 for value in pairs(db.discoveries or {}) do
  if value:sub(1,#prefix)==prefix then names[token(value:sub(#prefix+1))]=true end
 end
 for name in pairs(db.names[z] or {}) do names[token(name)]=true end
 if recording and grounded() then
  names[token(GetSubZoneText() or "")]=true
 end
 names[""]=nil
 local aliases,actual={},{}
 for _,p in ipairs(zone) do
  if p[4] then
   local t=token(p[4])
   aliases[t]=p[4]
   if names[t] then known[p[4]]=true end
  end
 end
 for i=1,GetNumMapOverlays() do
  local path=GetMapOverlayInfo(i)
  if path then
   local id=path:lower():gsub("%.blp$",""):match("([^/\\]+)$")
   if id then
    local matched=aliases[token(id)] or aliases[token((id:gsub("%d+$","")))]
    if matched then
     actual[matched]=true
     known[matched]=true
     readable=true
    end
   end
  end
 end
 if not opened() then addon.checkDiscovery(map,actual,savedBefore) end
 -- Live map overlays still guide hints when recording is paused.
 if recording then
  db.revealed[z]=saved
  for id in pairs(known) do saved[id]=true end
 end
end
-- Keep precise arch visits separate from the more cautious thought filter.
local function visitKey(p)
 return map:lower()..":"..p[1]..":"..p[2]
end
local function memoryKey(p)
 if p[3]==3 then return "flight:"..p[6] end
 if p[4] then return "area:"..map:lower()..":"..p[4] end
 return "site:"..visitKey(p)
end
local function finished(p)
 return db.visits[visitKey(p)] or (p[4] and known[p[4]]) or db.dismissed[memoryKey(p)] or walked(p)
end
local realZone
local function sample(refresh)
 if not addon.enabled("compass") then return end
 local browsing=opened()
 local current=GetMapInfo()
 -- The map selection is shared with the world map. Never change it while open.
 if browsing and not IsInInstance() then
  if realZone~=GetRealZoneText() then px,py,cx,cy=nil,nil,nil,nil return end
  if not current or current~=map then return end
 end
 px,py,cx,cy=nil,nil,nil,nil
 if IsInInstance() then return end
 if not browsing then realZone=GetRealZoneText() end
 if refresh or current~=map then
  if not browsing and (refresh==2 or current~=map or not current) then SetMapToCurrentZone() end
  map=GetMapInfo()
  zone=map and addon.atlas[map:lower()]
  scan()
 end
 local x,y=GetPlayerMapPosition("player")
 if not x or not y or (x==0 and y==0) then return end
 px,py=x,y
 trackDeck()
 if zone and addon.enabled("discovery") and grounded() and x>=0 and x<=1 and y>=0 and y<=1 then
  remember()
  for _,p in ipairs(zone) do
   if p[3]~=3 then
    local _,dist=angle(p[1]/100,p[2]/100)
    if dist<=((10+1e-8)*1.5/zone.width)^2 then db.visits[visitKey(p)]=true end
   end
  end
 end
 if UnitIsGhost("player") then
  local a,b=GetCorpseMapPosition()
  if a and b and a>=0 and b>=0 and a<=1 and b<=1 and (a~=0 or b~=0) then cx,cy=a,b end
 end
end
local faction,deathKnight
local function eligible(p)
 return (p[5]=="B" or p[5]==faction) and (p[6]~=315 or deathKnight)
end
local function allowed(p)
 return db.flights and eligible(p)
end
local function key(name)
 return (name:lower():gsub("[%s%p]",""))
end
local nodes={}
local function indexFlights()
 wipe(nodes)
 for _,z in pairs(addon.atlas) do
  for _,p in ipairs(z) do
   if p[3]==3 and eligible(p) then nodes[key(addon.flightNames[p[6]])]=p[6] end
  end
 end
 -- Repair opposite-faction IDs saved under identical names by 3.3.
 for id,name in pairs(addon.flightNames) do
  local own=nodes[key(name)]
  if own and id~=own and db.learnedFlights[id] then
   db.learnedFlights[own]=true
   db.learnedFlights[id]=nil
  end
 end
end
local function learnNearby()
 if opened() or IsInInstance() then return end
 sample(2)
 if not px or not zone then return end
 local best,id=(60*1.5/zone.width)^2
 for _,p in ipairs(zone) do
  if p[3]==3 and eligible(p) then
   local _,d=angle(p[1]/100,p[2]/100)
   if d<best then best,id=d,p[6] end
  end
 end
 if id then db.learnedFlights[id]=true end
end
local function syncFlights()
 local current,unmatched=false,false
 for i=1,NumTaxiNodes() do
  local kind=TaxiNodeGetType(i)
  if kind=="CURRENT" or kind=="REACHABLE" or kind=="DISTANT" then
   local name=TaxiNodeName(i)
   local id=name and nodes[key(name)]
   if id then
    if kind=="DISTANT" then db.unclearFlights[id]=true
    else db.learnedFlights[id]=true end
    if kind=="CURRENT" then current=true end
   else
    unmatched=true
    if kind=="CURRENT" then learnNearby() end
   end
  end
 end
 if current and not opened() and not IsInInstance() then
  sample(2)
  if continent and continent>0 then db.synced[continent]=not unmatched end
 end
end
local function suggestFlight(p)
 return not db.dismissed[memoryKey(p)] and not db.learnedFlights[p[6]] and not db.unclearFlights[p[6]]
  and (db.uncertain or db.synced[continent])
end
local used,spots,items,cache={},{},{},{}
local function sizeAt(yards)
 return 7+27/(1+(yards/400)^2)
end
local fontSizes,archStyles={},{}
local function resize(m,k,size)
 if k==3 then
  local height=math.max(7,math.floor(size*.76+.5))
  if fontSizes[m]~=height then
   m:SetFont(STANDARD_TEXT_FONT,height,"OUTLINE")
   fontSizes[m]=height
  end
 else
  m:SetSize(size,size)
 end
end
local function free(p)
 for _,other in ipairs(spots) do
  if math.abs(other.x-p.x)<(other.size+p.size)*.5+1 then return false end
 end
 return true
end
local function nearer(a,b)
 if a.priority~=b.priority then return a.priority end
 if a.d==b.d then
  if (a.k or 3)~=(b.k or 3) then return (a.k or 3)<(b.k or 3) end
  return a.id<b.id
 end
 return a.d<b.d
end
local idle,wasOver=0,false
local function visibility(dt)
 local over=MouseIsOver(f)
 local entered=over and not wasOver
 wasOver=over
 if UnitIsGhost("player") or entered or opened() or not db.fade then idle=0 return 1 end
 idle=idle+dt
 return math.max(0,1-math.max(0,idle-10))
end
-- Thoughts stay independent of the compass size.
local thoughtFrame=CreateFrame("Frame",nil,UIParent)
thoughtFrame:SetFrameStrata("MEDIUM")
thoughtFrame:EnableMouse(false)
local whisper=thoughtFrame:CreateFontString(nil,"OVERLAY")
whisper:SetFont(STANDARD_TEXT_FONT,28)
whisper:SetTextColor(1,.97,.89)
whisper:SetShadowColor(0,0,0,.4)
whisper:SetShadowOffset(1,-1)
whisper:SetPoint("TOP",thoughtFrame,"TOP",0,0)
local personal=false
local lastPopup=-1000
whisper:SetWidth(840)
whisper:SetJustifyH("CENTER")
whisper:Hide()
local thoughtDuration=9.75
local age,lastHint=10,-1000
local nextAuto,automatic
local thoughtZone
local cycleStart=0
local directionInterval,ambientInterval=300,1200
local personalGap=180
local function schedule()
 cycleStart=GetTime()
 nextAuto=cycleStart+directionInterval
end
local target,targetMap
local thoughtPaused=false
local exploring
local function grouped()
 return (GetNumPartyMembers and GetNumPartyMembers()>0)
  or (GetNumRaidMembers and GetNumRaidMembers()>0)
end
local function atDestination()
 if IsInInstance() or UnitIsDeadOrGhost("player") or travelling() then return false end
 -- Cached positions are not proof of arrival while viewing another map.
 if not zone or not px or GetMapInfo()~=map or realZone~=GetRealZoneText() then return false end
 local sub=token(GetSubZoneText() or "")
 local mini=GetMinimapZoneText and token(GetMinimapZoneText() or "") or ""
 local function named(p)
  return p[4] and (sub==token(p[4]) or mini==token(p[4]))
 end
 local function yards(p)
  local _,d=angle(p[1]/100,p[2]/100)
  return math.sqrt(d)*zone.width/1.5
 end
 if exploring then
  local p=exploring.point
  if exploring.map==map and (named(p) or yards(p)<=100) then return true end
  exploring=nil
 end
 -- A suggested area remains quiet after its discovery has cleared the hint.
 if target and targetMap==map and target[3]~=3 and (named(target) or yards(target)<=10+1e-8) then
  exploring={map=map,point=target}
  return true
 end
 -- Already visited caves and ruins should also be quiet on later visits.
 for _,p in ipairs(zone) do
  if (p[3]==1 or p[3]==2) and (named(p) or yards(p)<=10+1e-8) then
   exploring={map=map,point=p}
   return true
  end
 end
 return false
end
local pendingLove,showingLove
local combatFade,combatAlpha
local combatFadeDuration=.8
local function hideLine()
 combatFade,combatAlpha=nil,nil
 pendingLove,showingLove=nil,false
 personal,age,automatic=false,10,false
 whisper:Hide()
end
addon.clearLine=hideLine
function addon.ready(test)
 return not combatFade and not addon.photoActive and not addon.reading and db and age>=thoughtDuration and not addon.cinema and not addon.unsafe()
  and (test or GetTime()-lastPopup>=personalGap)
end
local function display(line,life,commit)
 combatFade,combatAlpha=nil,nil
 pendingLove=commit and function() commit() addon.remember(line) end
 showingLove=commit~=nil
 age=0
 personal=life
 lastPopup=GetTime()
 whisper:SetText(line)

 whisper:SetAlpha(0)
 whisper:Show()
 if not commit then addon.remember(line) end
end
function addon.speak(line,commit)
 automatic=false
 display(line,true,commit)
end
local function quietThoughts()
 if personal then
  if addon.unsafe() or addon.cinema or not addon.activeLife() or (showingLove and not addon.enabled("love")) or UnitIsAFK("player") then hideLine() end
  return true
 end
 local quiet=not addon.enabled("hints") or not addon.enabled("compass") or addon.cinema or addon.inTown() or IsInInstance() or grouped()
  or UnitIsDeadOrGhost("player") or travelling() or atDestination()
 if quiet then
  thoughtPaused=true
  target,age,lastHint,automatic=nil,10,-1000,false
  whisper:Hide()
 elseif thoughtPaused then
  thoughtPaused=false
  schedule()
 end
 return quiet
end
local function sense(auto,manualFlight,refresh)
 if addon.photoActive then return end
 if quietThoughts() then return end
 if addon.reading or addon.unsafe() then return end
 if not refresh and age<thoughtDuration and automatic and not manualFlight then return end
 if IsInInstance() or UnitIsDeadOrGhost("player") or travelling() then return end
 if opened() then return end
 local now=GetTime()
 if not refresh and not manualFlight and now-lastHint<db.delay then return end
 sample(2)
 if quietThoughts() then return end
 target,targetMap=nil,map
 local text
 if not zone or not px then
  if auto then return end
  text="I can't quite get my bearings here."
 else
  local best,direction,charted,flight,heading,placePoint,flightPoint
  for _,p in ipairs(zone) do
   if p[3]==3 then
    local learned=db.learnedFlights[p[6]]
    if eligible(p) and ((manualFlight and learned) or (not manualFlight and db.flights and suggestFlight(p))) then
     local a,d=angle(p[1]/100,p[2]/100)
     if not flight or d<flight then flight,heading,flightPoint=d,a,p end
    end
   else
    charted=true
    local area=db.fog and p[4]
    local site=db.sites and (p[3]==1 or p[3]==2)
    if (area or site) and not finished(p) and (p.dungeon or db.uncertain or (p[4] and readable)) then
     local a,d=angle(p[1]/100,p[2]/100)
     if not best or d<best then best,direction,placePoint=d,a,p end
    end
   end
  end
  if not manualFlight then
   local useAmbient=not flight and not best
   -- Keep checking for new directions every five minutes, even while quiet.
   if auto and useAmbient then
    local due=math.max(cycleStart+ambientInterval,lastPopup+personalGap)
    if now<due then
     nextAuto=math.min(now+directionInterval,due)
     return
    end
   end
  end
  if flight then
   if not manualFlight then target=flightPoint end
   text=addon.flightThought(math.sqrt(flight)*zone.width/1.5,zone.width,heading,GetPlayerFacing(),manualFlight)
   lastHint=now
  elseif manualFlight then
   text="I can't recall a flight path in this area."
  elseif not best then
   text=addon.ambientThought()
   lastHint=now
  elseif charted then
   target=placePoint
   text=addon.thought(math.sqrt(best)*zone.width/1.5,zone.width,direction,GetPlayerFacing())
   lastHint=now
  else text="I can't quite get my bearings here." end
 end
 if not refresh then schedule() end
 automatic=auto
 display(text,false)
end
local function showThought(dt)
 if addon.photoActive then return end
 -- Finish an interrupted thought gently, even if combat ends during the fade.
 -- Capture the current opacity so an interruption during fade-in never flashes.
 if combatFade or UnitAffectingCombat("player") then
  if not combatFade and whisper:IsShown() then
   combatFade,combatAlpha=0,whisper:GetAlpha()
   pendingLove=nil
  end
  if combatFade then
   combatFade=combatFade+dt
   local progress=math.min(1,combatFade/combatFadeDuration)
   whisper:SetAlpha(combatAlpha*(1-progress*progress*(3-2*progress)))
   if progress>=1 then hideLine() end
  end
  return
 end
 local quiet=quietThoughts()
 if personal then
  age=age+dt
  if age>=thoughtDuration then hideLine() return end
  if pendingLove and age>=1.5 then
   local commit=pendingLove pendingLove=nil commit()
  end
  local a=math.min(1,age/.5,thoughtDuration-age)
  a=a*a*(3-2*a)
  whisper:SetAlpha(a)
  return
 end
 if quiet then return end
 age=age+dt
 if target and age<thoughtDuration and (map~=targetMap or
    (target[3]==3 and not suggestFlight(target)) or
    (target[3]~=3 and finished(target))) then
  age,lastHint=10,-1000
  target=nil
 end
 if UnitIsDeadOrGhost("player") or travelling() or IsInInstance() or opened() then age=10 end
 if db.intuition and db.auto and age>=thoughtDuration and GetTime()>=nextAuto then
  if GetTime()-lastPopup<90 then schedule() return end
  -- Delay a pending hint until the player can see it.
  if not opened() and not IsInInstance() and not UnitIsDeadOrGhost("player")
     and not travelling() and not UnitAffectingCombat("player")
     then
   -- Successful thoughts schedule five minutes themselves. Retry a failed
   -- lookup soon instead of losing a full interval to missing map data.
   nextAuto=GetTime()+15
   sense(true)
  else
   nextAuto=GetTime()+3
  end
 end
 if addon.unsafe() then age=10 end
 if not db.intuition or age>=thoughtDuration or opened() or UnitIsDeadOrGhost("player") then
  whisper:Hide()
  automatic=false
  return
 end
 local alpha=math.min(1,age/.5,thoughtDuration-age)
 whisper:SetAlpha(alpha*alpha*(3-2*alpha))

end
local areaUntil=0
BINDING_NAME_ALITTLELIFE_AREA="Show area and compass"
function WhisperingAvatar_Area()
 if not db or not addon.enabled("compass") or not addon.enabled("area") or opened() then return end
 updateName()
 areaUntil=GetTime()+5
end
BINDING_HEADER_ALITTLELIFE="Whispering Avatar"
BINDING_NAME_ALITTLELIFE_SHOW="Refresh exploration thought"
function WhisperingAvatar_Show()
 if not db or not addon.enabled("compass") or not addon.enabled("hints") or UnitIsDeadOrGhost("player") or opened() then return end
 if not db.intuition then idle=0 return end
 if UnitAffectingCombat("player") then return end
 sense(false,false,true)
end

-- Temporarily use R in place of Reply, leaving saved bindings intact.
local function available(action)
 return not action or action=="" or action=="REPLY" or action=="REPLY2"
end
local owner=CreateFrame("Frame")
local assigned,busy,warned=false,false,false
local areaOwner=CreateFrame("Frame")
local areaBound,areaWarned=false,false
local function bindArea(enabled)
 local key,action="ALT-R","ALITTLELIFE_AREA"
 local saved=GetBindingAction(key)
 local want=enabled and not GetBindingKey(action) and
  (available(saved) or saved=="ALITTLELIFE_SHOW")
 if areaBound and not want then
  ClearOverrideBindings(areaOwner)
  areaBound=false
 end
 if enabled and not areaBound and not GetBindingKey(action) then
  local current=GetBindingAction(key,true)
  if want and (available(current) or current=="ALITTLELIFE_SHOW") then
   SetOverrideBinding(areaOwner,false,key,action)
   areaBound=true
  elseif current~=action and not areaWarned then
   print("Whispering Avatar - Alt+R is in use. Assign Show area and compass in Key Bindings.")
   areaWarned=true
  end
 end
end
local function bindKey()
 if busy then return end
 if InCombatLockdown() then owner:RegisterEvent("PLAYER_REGEN_ENABLED") return end
 busy=true
 bindArea(addon.enabled("compass") and addon.enabled("area"))
 owner:UnregisterEvent("PLAYER_REGEN_ENABLED")
 local key,action="R","ALITTLELIFE_SHOW"
 local bound=GetBindingAction(key)
 local custom=GetBindingKey(action)
 if custom=="ALT-R" then custom=nil end
 if not addon.enabled("compass") or not addon.enabled("hints") then
  if assigned then ClearOverrideBindings(owner) assigned=false end
  busy=false return
 end
 if assigned and (custom or not available(bound)) then
  ClearOverrideBindings(owner)
  assigned=false
 end
 if not assigned and not custom then
  local current=GetBindingAction(key,true)
  if available(current) then
   SetOverrideBinding(owner,false,key,action)
   assigned=true
  elseif current~=action and not warned then
   print("Whispering Avatar - R is in use. Choose Refresh exploration thought in Key Bindings or type /whisperingavatar show.")
   warned=true
  end
 end
 busy=false
end
function addon.rebind()
 bindKey()
 if ZoneTextString then ZoneTextString:SetAlpha(addon.enabled("compass") and addon.enabled("area") and 0 or 1) end
 if SubZoneTextString then SubZoneTextString:SetAlpha(addon.enabled("compass") and addon.enabled("area") and 0 or 1) end
end
owner:SetScript("OnEvent",bindKey)
local function draw(dt)
 local face=GetPlayerFacing()
 if face then f.lastHeading=face end
 face=face or f.lastHeading or 0
 f:SetAlpha(addon.enabled("compass") and 1 or 0)
 local ghost=UnitIsGhost("player")
 local onMap=opened()
 local left=areaUntil-GetTime()
 local visible=addon.enabled("area") and (onMap or left>0)
 if visible then title:Show() else title:Hide() end
 fadeName(dt,visible)
 local manual=visible and not onMap and left>0
 local opacity=manual and 1 or 0
 if manual and left<1 then
  opacity=left*left*(3-2*left)
  title:SetAlpha(progress*progress*(3-2*progress)*opacity)
 end
 strip:SetAlpha(ghost and 1 or opacity)
 showThought(dt)
 dial:Hide()
 north:Hide()
 needle:Show()
 local bearing=-math.deg(face)
 local scale=230.4/180
 wipe(spots)
 v:Hide()
 if ghost and cx and px then
  local direction=angle(cx,cy)
  local d=delta(direction-bearing)
  place(v,math.max(-90,math.min(90,d))*scale,-14)
  v:Show()
 end
 for k=1,3 do used[k]=0 end
 wipe(items)
 if not db.intuition and not ghost and px and zone then
  for i,p in ipairs(zone) do
   local a,dist=angle(p[1]/100,p[2]/100)
   local d=delta(a-bearing)
   if math.abs(d)<=90 and dist>0 then
    local yards=math.sqrt(dist)*zone.width/1.5
    local site
    if p[3]==3 then
     if allowed(p) then site=2 end
    elseif db.sites and p[3]>0 and yards<=db.range then site=1 end
    local fog=db.fog and p[4] and not finished(p) and (readable or db.uncertain)
    if site or fog then
     local entry=cache[i] or {id=i}
     cache[i]=entry
     entry.d,entry.x,entry.k,entry.fog=yards,d*scale,site,fog
     entry.priority=site==2 and suggestFlight(p) or false
     entry.silver=site==1 and db.visits[visitKey(p)] or false
     items[#items+1]=entry
    end
   end
  end
 end
 table.sort(items,nearer)
 -- Keep true bearings. Unlearned wings get first choice, then the nearest marker.
 for _,p in ipairs(items) do
  p.size=sizeAt(p.d)
  if free(p) then
   local k=p.k or 3
   spots[#spots+1]=p
   used[k]=used[k]+1
   local m=marker(k,used[k])
   resize(m,k,p.size)
   place(m,p.x,-14)
   if k==1 and archStyles[m]~=p.silver then
    m:SetTexture("Interface\\AddOns\\WhisperingAvatar\\Art\\"..(p.silver and "Silver" or "Arch"))
    archStyles[m]=p.silver
   end
   m:SetAlpha(p.silver and .10 or (k==1 and 1 or (.78+.22/(1+p.d/900))))
   m:Show()
  end
 end
 -- Keep all bearings exact. Letters and icons can share a bearing.
 for i,t in ipairs(dirs) do
  local d=delta((i-1)*90-bearing)
  local x=d*scale
  if math.abs(d)<=90 then
   place(t,x,-14)
   t:SetAlpha(1)
   t:Show()
  else t:Hide() end
 end
 for k,pool in ipairs(pools) do
  for i=used[k]+1,#pool do pool[i]:Hide() end
 end
end
-- Keep the same fraction of the viewport as a 950-high reference window.
-- Both text frames inherit UIParent scale, independently of the compass.
function addon.thoughtLayout(frame,label)
 local function refresh()
  local h,w=UIParent:GetHeight(),UIParent:GetWidth()
  if h<=0 or w<=0 then return end
  local scale=h/950
  local width=math.min(1000,w*.85/scale)
  local size=type(TrailCompassDB)=="table" and tonumber(TrailCompassDB.textSize) or 28
  frame:SetScale(scale)
  frame:ClearAllPoints()
  frame:SetPoint("TOP",UIParent,"TOP",0,-261)
  frame:SetSize(width,120)
  label:SetWidth(width)
  label:SetFont(STANDARD_TEXT_FONT,size)
 end
 -- A window resize can finish after DISPLAY_SIZE_CHANGED.
 local watcher=CreateFrame("Frame",nil,UIParent)
 watcher:SetAllPoints(UIParent)
 watcher:SetScript("OnSizeChanged",refresh)
 return refresh
end
local layoutText=addon.thoughtLayout(thoughtFrame,whisper)
local function layout()
 layoutText()
 f:SetScale(db.size*(f.overMap and UIParent:GetEffectiveScale() or 1))
 f:ClearAllPoints()
 f:SetPoint("TOP",UIParent,"TOP",0,-db.top)
end
local elapsed,sincePos,sinceScan=0,1,10
-- Fullscreen maps can hide UIParent, so temporarily detach this click-through frame.
local function mapMode(active)
 if not db then return end
 if active then areaUntil=0 hideLine() else title:Hide() end
 f.overMap=active
 if active then
  f:SetParent(nil)
  f:SetFrameStrata("FULLSCREEN_DIALOG")
 else
  f:SetParent(UIParent)
  f:SetFrameStrata("MEDIUM")
 end
 layout()
 sinceScan,sincePos=10,1
end
f:RegisterEvent("DISPLAY_SIZE_CHANGED")
f:RegisterEvent("UI_SCALE_CHANGED")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("ZONE_CHANGED_NEW_AREA")
f:RegisterEvent("ZONE_CHANGED")
f:RegisterEvent("ZONE_CHANGED_INDOORS")
f:RegisterEvent("PLAYER_UPDATE_RESTING")
f:RegisterEvent("PARTY_MEMBERS_CHANGED")
f:RegisterEvent("RAID_ROSTER_UPDATE")
f:RegisterEvent("PLAYER_DEAD")
f:RegisterEvent("PLAYER_ALIVE")
f:RegisterEvent("PLAYER_UNGHOST")
f:RegisterEvent("TAXIMAP_OPENED")
f:RegisterEvent("CHAT_MSG_SYSTEM")
f:RegisterEvent("UI_INFO_MESSAGE")
f:SetScript("OnEvent",function(self,event,msg)
 if event=="DISPLAY_SIZE_CHANGED" or event=="UI_SCALE_CHANGED" then
  if db then layout() end
  return
 end
 -- A new zone must not inherit the completed zone's ten-minute cadence.
 if db and (event=="ZONE_CHANGED_NEW_AREA" or event=="PLAYER_ENTERING_WORLD") then
  local currentZone=GetRealZoneText()
  if currentZone and currentZone~=thoughtZone then
   thoughtZone=currentZone
   exploring=nil
   schedule()
  end
 end
 if db and (event=="PARTY_MEMBERS_CHANGED" or event=="RAID_ROSTER_UPDATE" or event=="PLAYER_DEAD" or event=="PLAYER_ALIVE" or event=="PLAYER_UNGHOST" or event=="PLAYER_UPDATE_RESTING" or event=="PLAYER_ENTERING_WORLD" or event:match("^ZONE_CHANGED")) then quietThoughts() end
 if event=="TAXIMAP_OPENED" then
  if db and addon.enabled("compass") then syncFlights() end
  return
 elseif event=="CHAT_MSG_SYSTEM" or event=="UI_INFO_MESSAGE" then
  if db and addon.enabled("compass") and msg and (msg==ERR_NEWTAXIPATH or msg==ERR_NEW_TAXI_PATH or msg=="New flight path discovered!") then learnNearby() end
  return
 end
 if event=="ZONE_CHANGED_NEW_AREA" or event=="PLAYER_ENTERING_WORLD" then hideLine() lastHint,target=-100,nil end
 if event=="PLAYER_LOGIN" then
  TrailCompassDB=TrailCompassDB or {sites=true,fog=true,range=1500,size=1,top=0}
  db=TrailCompassDB
  db.size=tonumber(db.size) or 1
  db.range=tonumber(db.range) or 1500
  db.top=tonumber(db.top) or 0
  if db.sites==nil then db.sites=true end
  if db.fog==nil then db.fog=true end
  thoughtZone=GetRealZoneText()
  -- Leave PvP notifications and the map itself alone.
  if ZoneTextString then ZoneTextString:SetAlpha(addon.enabled("compass") and addon.enabled("area") and 0 or 1) end
  if SubZoneTextString then SubZoneTextString:SetAlpha(addon.enabled("compass") and addon.enabled("area") and 0 or 1) end
  if not db.topDefaultUpdated then
   if db.top==nil or db.top==28 then db.top=0 end
   db.topDefaultUpdated=true
  end
  db.walk7=db.walk7 or {}
  db.names=db.names or {}
  db.dismissed=db.dismissed or {}
  db.visits=db.visits or {}
  db.revealed=db.revealed or {}
  db.synced=db.synced or {}
  db.unclearFlights=db.unclearFlights or {}
  db.learnedFlights=db.learnedFlights or {}
  db.intuition=true -- Also migrate characters who used the visual compass.
  db.delay=db.delay or 15
  db.textSize=db.textSize or 28
  if db.auto==nil then db.auto=true end
  schedule()
  if db.fade==nil or db.hover then db.fade=true end
  db.hover=nil
  owner:RegisterEvent("UPDATE_BINDINGS")
  bindKey()
  if db.flights==nil then db.flights=true end
  faction=UnitFactionGroup("player")=="Alliance" and "A" or "H"
  deathKnight=select(2,UnitClass("player"))=="DEATHKNIGHT"
  indexFlights()
  if WorldMapFrame then
   WorldMapFrame:HookScript("OnShow",function() mapMode(true) end)
   WorldMapFrame:HookScript("OnHide",function() mapMode(false) end)
  end
  mapMode(opened() or false)
  quietThoughts()
 end
 sinceScan,sincePos=10,1
end)
f:SetScript("OnUpdate",function(self,dt)
 if not db then return end
 elapsed,sincePos,sinceScan=elapsed+dt,sincePos+dt,sinceScan+dt
 if elapsed<.033 then return end
 local step=elapsed
 elapsed=0
 local active=opened() or false
 if active~=self.overMap then mapMode(active) end
 if sincePos>=.15 then
  updateName()
  sample(sinceScan>=10 and 2 or sinceScan>=3)
  if sinceScan>=3 then sinceScan=0 end
  sincePos=0
 end
 draw(step)
end)
local function thoughtStatus()
 local version=GetAddOnMetadata("WhisperingAvatar","Version")
 local prefix="Whispering Avatar "..(version and version.." " or "").."- "
 if not db then print(prefix.."not loaded yet.") return end
 if not opened() and not IsInInstance() then sample(2) end
 quietThoughts()
 local reason
 if not addon.enabled("exploration") then reason="Exploration off. Use /whisperingavatar exploration on."
 elseif not addon.enabled("compass") then reason="Compass off. Use /whisperingavatar compass on."
 elseif not addon.enabled("hints") then reason="Hints off. Use /whisperingavatar hints on."
 elseif not db.auto then reason="automatic thoughts OFF; use /whisperingavatar auto on."
 elseif addon.inTown() then reason="paused in a town or resting area."
 elseif IsInInstance() then reason="paused inside an instance."
 elseif grouped() then reason="paused while in a party or raid."
 elseif UnitIsDeadOrGhost("player") then reason="paused while dead or a ghost."
 elseif ship then reason="manual travel pause; use /whisperingavatar ship to clear it."
 elseif UnitOnTaxi("player") then reason="paused on a flight."
 elseif travelling() then reason="ship movement detected; waiting for travel to end."
 elseif atDestination() then reason="paused at an exploration destination."
 elseif opened() then reason="waiting for the world map to close."
 elseif UnitAffectingCombat("player") then reason="waiting for combat to end."
 elseif not zone then reason="no location data for this map."
 elseif not px then reason="the game has not supplied a map position."
 end
 if reason then print(prefix..reason) return end
 local candidates,filtered,completed=0,0,0
 for _,p in ipairs(zone) do
  if p[3]==3 then
   if db.flights and eligible(p) and suggestFlight(p) then candidates=candidates+1 end
  elseif (db.fog and p[4]) or (db.sites and (p[3]==1 or p[3]==2)) then
   if finished(p) then completed=completed+1
   elseif p.dungeon or db.uncertain or (p[4] and readable) then candidates=candidates+1
   else filtered=filtered+1 end
  end
 end
 if candidates==0 then
  print(prefix.."no eligible destination; ambient thoughts active. Next navigation check in "..math.max(0,math.ceil((nextAuto or GetTime())-GetTime())).." seconds. "..completed.." known, "..filtered.." unverified. This does not confirm full zone completion.")
 else
  print(prefix..candidates.." eligible destinations; next check in "..math.max(0,math.ceil((nextAuto or GetTime())-GetTime())).." seconds.")
 end
end
function addon.navigationHelp()
 print("/whisperingavatar - status, show, flight, visited, undo, history, ship, auto on/off")
 print("Toggles - auto, uncertain, flights, sites, fog")
 print("Settings - delay 15, textsize 28, size 1, top 0, reset")
end
function addon.navigationCommand(msg)
 local op,arg=msg:lower():match("^%s*(%a+)%s*(%S*)")
 local n=tonumber(arg)
 if personal and op~="status" and op~="show" and op~="flight" then hideLine() end
 if op=="status" then thoughtStatus() return end
 if op=="visited" then
  if not target or opened() or IsInInstance() or not db.intuition
     or map~=targetMap or GetMapInfo()~=targetMap or GetRealZoneText()~=realZone then
   print("Whispering Avatar - no recent exploration hint here.")
   return
  end
  sample(2)
  if map~=targetMap or not px or (target[3]==3 and not suggestFlight(target))
     or (target[3]~=3 and finished(target)) then
   target=nil
   print("Whispering Avatar - no unfinished hint here.")
   return
  end
  local id=memoryKey(target)
  db.dismissed[id]=true
  db.lastDismissed=id
  target,age,lastHint,automatic=nil,10,-1000,false
  whisper:Hide()
  print("Whispering Avatar - destination remembered. Use /whisperingavatar undo to restore its hints.")
  return
 end
 if op=="undo" then
  local id=db.lastDismissed
  if not id then print("Whispering Avatar - no manual correction to undo.") return end
  db.dismissed[id]=nil
  db.lastDismissed=nil
  lastHint=-1000
  print("Whispering Avatar - last manual correction removed.")
  return
 end
 if op=="history" then
  if not opened() then sample(2) end
  local count=0
  for _ in pairs(db.visits) do count=count+1 end
  local cells,names,manual=0,0,0
  for _,rows in pairs(db.walk7) do
   for _,bits in pairs(rows) do
    while bits>0 do cells=cells+bits%2 bits=math.floor(bits/2) end
   end
  end
  for _,group in pairs(db.names) do for _ in pairs(group) do names=names+1 end end
  for _ in pairs(db.dismissed) do manual=manual+1 end
  print("Whispering Avatar - "..cells.." ground cells, "..names.." named places, "..manual.." manual corrections.")
  local stops=0
  for _ in pairs(db.learnedFlights) do stops=stops+1 end
  local areas=0
  for _,saved in pairs(db.revealed) do for _ in pairs(saved) do areas=areas+1 end end
  print("Whispering Avatar - "..count.." visits, "..areas.." area records, "..stops.." known flights.")
  print(db.synced[continent] and "Flight map synced for this continent." or "Open a flight master's map here to sync routes.")
  return
 end
 if op=="uncertain" then
  db.uncertain=not db.uncertain
  age,lastHint=10,-1000
  whisper:Hide()
  print("Whispering Avatar - uncertain hints "..(db.uncertain and "on" or "off"))
  return
 end
 if op=="ship" then
  ship=not ship
  age=10
  whisper:Hide()
  if not ship then schedule() end
  print(ship and "Whispering Avatar - thoughts paused. Use /whisperingavatar ship again on arrival." or "Whispering Avatar - manual pause cleared.")
  return
 end
 if op=="flight" then
  idle=0 sense(false,true)
  return
 end
 if op=="auto" then
  if arg=="on" then db.auto=true elseif arg=="off" then db.auto=false else db.auto=not db.auto end
  if automatic then age=10 whisper:Hide() end
  schedule()
  print("Whispering Avatar - automatic thoughts "..(db.auto and "on" or "off"))
  return
 end
 idle=0
 if op=="show" then WhisperingAvatar_Show() return
 elseif op=="fade" then
  db.fade=not db.fade
 elseif op=="flights" or op=="sites" or op=="fog" then db[op]=not db[op]
 elseif op=="delay" and n then db.delay=math.max(0,math.min(120,n))
 elseif op=="range" and n then db.range=math.min(10000,math.max(100,n))
 elseif op=="textsize" and n then db.textSize=math.min(64,math.max(16,n))
 elseif op=="size" and n then db.size=math.min(1.8,math.max(.5,n))
 elseif op=="top" and n then db.top=math.min(400,math.max(0,n))
 elseif op=="reset" then
  ship=false
  db.textSize=28
  db.uncertain=false
  db.intuition,db.delay,db.auto=true,15,true
  schedule()
  db.fade=true
  db.flights=true
  db.sites,db.fog,db.size,db.range,db.top=true,true,1,1500,0
 else
  addon.navigationHelp()
  return
 end
 layout()
 print( "Whispering Avatar "..op.." "..tostring((op=="textsize" and db.textSize) or db[op] or (op=="reset" and "OK" or "off")))
end

function addon.photoText(line)
 hideLine()
 addon.photoActive=line~=nil
 if line then whisper:SetText(line) whisper:SetAlpha(1) whisper:Show() end
end
