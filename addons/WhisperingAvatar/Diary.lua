local _,A=...
local driver=CreateFrame("Frame")
local J,book,page,preview,quiet,pending,beast,lastTarget
local rand=math.random
local nearDeath=false
local function on(k) return J and A.enabled(k) end
local function solo()
 return not IsInInstance() and GetNumPartyMembers()==0 and GetNumRaidMembers()==0 and not A.travel()
end
local function fresh(now)
 return {start=now,due=now+rand(6,9)*86400,active=0,places={}}
end
local function choose(key,lines)
 local i=rand(#lines)
 if i==J.last[key] then i=i%#lines+1 end
 J.last[key]=i
 return lines[i]
end
function A.note(key,value)
 if on("diary") and solo() then J.week[key]=value or true end
end
local seasons={
 {"spring","I used to wait for spring. This time I noticed I was making plans for it.",
 "I wonder which of my little habits will survive the spring.","In spring I always want to learn something with my hands."},
 {"summer","Summer again. I've decided I like the long evenings best.",
 "I used to think I liked summer because the days were long. I think I just like having time to change my mind.",
 "There are things I want to do this summer that I haven't told anyone."},
 {"autumn","Autumn makes me want to keep things. A leaf, a scrap of cloth, a date.",
 "I think autumn suits me. I used to say spring because everyone else did.",
 "I wonder what my younger self would make of me now."},
 {"winter","I have a little list of things I want to do before winter ends.",
 "I used to be afraid of growing older. This winter I'm curious.",
 "Winter suits the part of me that likes to sit and think."}
}
local function calendar()
 local d=date("*t")
 local i=math.floor((d.month%12)/3)+1
 return seasons[i],d.year*12+d.month
end
local tender={
 heal={"I wonder where the one I healed was going.","I hope the pain went away before the light did.",
 "It's a small thing to mend a wound. Being hurt can feel so very big.","I hope they have someone to look after them."},
 animal={"I wonder what the world smells like to that one.","It has a whole day of its own ahead of it.",
 "I wonder where it sleeps.","Somewhere nearby, there may be a little path only it knows."},
 hurt={"Easy, little one. I wish I could help.","I hope it can find somewhere quiet to rest.",
 "It hurts to see a creature in pain and have no way to explain."},
 loss={"I hope it was quick.","I wonder if anything will come looking for it.","I wish I knew a prayer for the small lives, too."}
}
local function feel(k)
 if not (on("compassion") or on("diary")) or not solo() then return end
 A.note(k)
 if not on("compassion") then return end
 if J.careWait<=0 and (not pending or k~="animal") then pending={key=k,untilAt=time()+300} end
end
local function animal(unit)
 if not UnitExists(unit) or UnitIsPlayer(unit) or UnitIsDeadOrGhost(unit) or UnitPlayerControlled(unit) then return end
 local t=UnitCreatureType(unit)
 if t and (t=="Beast" or t=="Critter" or t==BEAST or t==CRITTER or t=="野獣" or t=="小動物") then
  beast=UnitGUID(unit)
  if beast~=lastTarget then
   lastTarget=beast
   feel(UnitHealth(unit)<UnitHealthMax(unit) and "hurt" or "animal")
  end
 end
end
-- Wrath combat log, before the additional raid flags in later clients.
local function combat(timestamp,kind,src,srcName,srcFlags,dst,dstName,flags,spell,name,school,amount,over)
 if kind~="PARTY_KILL" and kind~="SPELL_HEAL" and kind~="SPELL_PERIODIC_HEAL" then return end
 if src~=UnitGUID("player") or not dst or dst==src then return end
 if kind=="PARTY_KILL" and dst==beast then feel("loss") beast=nil
 elseif (kind=="SPELL_HEAL" or kind=="SPELL_PERIODIC_HEAL") and flags and
  bit.band(flags,COMBATLOG_OBJECT_TYPE_PLAYER or 1024)~=0 and (amount or 0)>(over or 0) then feel("heal") end
end
local lines={
 silence={"We stopped in %s for a while. I had something to say, and then I found I was quite happy keeping it to myself.",
 "We stayed still together in %s. I think that was the part of the day I wanted to keep."},
 heal={"I healed someone. Later I found myself wondering whether they got home safely.",
 "I used a healing spell on someone else. I hope it gave them a moment to catch their breath.",
 "I can still remember the feeling in my fingers after I healed someone. I hope they felt the warmth, too."},
 animal={"I watched a creature for a moment. I wonder what it would have called this place.",
 "I saw an animal and tried to imagine the world at the height of its eyes.",
 "One of the little lives we came across has stayed with me. I wonder where it sleeps."},
 hurt={"I saw a wounded animal. Even now I want to put down this pen and go looking for it.",
 "There was a hurt creature. I keep thinking how frightening a hand must look when you don't know it means to help."},
 loss={"I took an animal's life. I want to leave a little space here for it.",
 "An animal died by my hand. I wonder what it was doing before we came along."},
 close={"I came very close to dying. Afterwards I found I was quite hungry. How ordinary, and how lovely.",
 "I nearly died. There are still so many small things I mean to do."},
 death={"I died. Coming back is familiar, but the first breath still surprises me.",
 "I died and here I am writing about it. I don't think I'll ever get used to that."},
 wish={"I got something I'd been quietly wishing for. I felt a little shy about how much it meant.",
 "One of my little wishes came true. I'm keeping it here before I forget."},
 discover={"I want to write this name down while it's still new to me. %s.",
 "We found %s. I tried saying the name to myself to see how it sounded.",
 "We discovered %s. One day it may be as familiar to me as my own hands."},
 familiar={"We went back to %s. I like having a name for it that belongs to us.",
 "I caught myself calling it %s again. I think that name will stick."},
 away={"Some days went by between our walks. I noticed how easily we fell into step again.",
 "There was a gap between our days together. I like the way we can begin again."},
 walk={"We spent time in %s. I keep coming back to it in my thoughts.",
 "Of all the places I could put at the top of this page, I'd choose %s.",
 "We lingered in %s. I think I know it a little better now."},
 endnote={"I think I'll leave the rest of this page for another day.","I'm glad I wrote that down.",
 "I wonder what I'll remember when I read this again.","I wish I could press a little of today between these pages.",
 "I nearly left that last bit out.","There. That's what I wanted to keep.","I like having somewhere to put these thoughts."}
}
local function compose(w)
 local place,long=nil,0
 for z,t in pairs(w.places) do if t>long then place,long=z,t end end
 local parts={}
 local function add(k,v)
  parts[#parts+1]=string.format(choose(k,lines[k]),v or "")
 end
 if w.discover then add("discover",w.discover)
 elseif w.familiar then add("familiar",w.familiar)
 elseif w.silence then add("silence",w.silence)
 elseif place then add("walk",place) end
 local choices={}
 for _,k in ipairs({"heal","hurt","loss","death","close","wish","away","animal"}) do
  if w[k] and (k~="animal" or not (w.loss or w.hurt))
 then
   choices[#choices+1]=k
  end
 end
 if #choices>0 then
  local k=choices[1]
  if #choices>1 and J.theme==k then k=choices[2] end
  J.theme=k
  add(k)
 end
 local s,month=calendar()
 if J.writtenMonth~=month or #choices==0 then
  parts[#parts+1]=choose(s[1],{s[2],s[3],s[4]})
  J.writtenMonth=month
 else add("endnote") end
 return table.concat(parts,"\n\n")
end
local font="Interface\\AddOns\\WhisperingAvatar\\LiberationSerif-Italic.ttf"
local function ink(t,size)
 if not t:SetFont(font,size) then t:SetFont(STANDARD_TEXT_FONT,size) end
 t:SetTextColor(.23,.115,.055)
end
local samples,sampleIndex
local function render()
 local entry=preview or J.pages[page]
 book.date:SetText(entry.date)
 book.number:SetText(preview and "Sample" or (page.." / "..#J.pages))
 if samples then
  book.number:SetText("Sample "..sampleIndex)
  if sampleIndex>1 then book.prev:Show() else book.prev:Hide() end
  if sampleIndex<#samples then book.next:Show() else book.next:Hide() end
 elseif not preview and page>1 then book.prev:Show() else book.prev:Hide() end
 if not samples then if not preview and page<#J.pages then book.next:Show() else book.next:Hide() end end
 local body=book.body
 body:SetText(entry.text)
 for size=21,13,-1 do
  ink(body,size)
  if body:GetStringHeight()<=366 then break end
 end
end
local function flip(n)
 if samples then
  sampleIndex=math.max(1,math.min(#samples,sampleIndex+n))
  preview=samples[sampleIndex]
  render()
  return
 end
 if not preview then page=math.max(1,math.min(#J.pages,page+n)) render() end
end
local function makeBook()
 book=CreateFrame("Frame","WhisperingAvatarDiary",UIParent)
 book:Hide()
 book:SetSize(430,612)
 book:SetPoint("RIGHT",UIParent,"RIGHT",-12,0)
 book:SetFrameStrata("DIALOG")
 book:EnableMouse(true)
 book:EnableMouseWheel(true)
 book:SetScript("OnMouseWheel",function(_,n) flip(n>0 and -1 or 1) end)
 book:SetScript("OnHide",function() A.reading=false quiet=0 samples=nil sampleIndex=nil end)
 table.insert(UISpecialFrames,"WhisperingAvatarDiary")
 local art=book:CreateTexture(nil,"BACKGROUND")
 art:SetAllPoints()
 art:SetTexture("Interface\\AddOns\\WhisperingAvatar\\Art\\Diary")
 local function text(x,y,width,size)
  local t=book:CreateFontString(nil,"OVERLAY")
  ink(t,size)
  t:SetPoint("TOPLEFT",x,-y)
  t:SetWidth(width)
  t:SetJustifyH("LEFT")
  t:SetJustifyV("TOP")
  return t
 end
 book.date=text(52,55,315,26)
 book.body=text(52,109,333,21)
 book.body:SetSpacing(3)
 book.number=text(166,550,98,19)
 book.number:SetJustifyH("CENTER")
 local function button(x,y,label,action)
  local b=CreateFrame("Button",nil,book)
  b:SetPoint("CENTER",book,"TOPLEFT",x,-y)
  b:SetSize(38,38)
  local t=b:CreateFontString(nil,"OVERLAY")
  ink(t,26)
  t:SetPoint("CENTER")
  t:SetText(label)
  b:SetScript("OnClick",action)
  return b
 end
 button(383,48,"x",function() book:Hide() end)
 book.prev=button(146,560,"<",function() flip(-1) end)
 book.next=button(284,560,">",function() flip(1) end)
end
local function open(sample)
 if not book then makeBook() end
 book:SetScale(math.min(1,UIParent:GetHeight()*.86/612,UIParent:GetWidth()*.48/430))
 if A.clearLine then A.clearLine() end
 A.reading=true
 preview=sample
 page=#J.pages
 render()
 book:Show()
end
SLASH_WHISPERINGAVATARDIARY1="/diary"
SlashCmdList.WHISPERINGAVATARDIARY=function(msg)
 if A.reading then book:Hide() return end
 if not on("diary") then print("Enable Diary in /whisperingavatar.") return end
 if A.unsafe() or A.cinema then print("Wait for a quiet moment alone.") return end
 if msg:lower():match("^%s*preview%s*$") then
  open({date="18 December",text="I healed someone on the road today.\n\nLater, I caught myself wondering whether they made it home.\n\nIt surprised me that I was still thinking of them."})
 elseif #J.pages==0 then print("The first page is still blank. Use /diary preview for a sample.")
 else open() end
end
local function tick(dt)
 if not J then return end
 if not on("compassion") then pending=nil end
 if not on("diary") or A.unsafe() or A.cinema then
  if A.reading then book:Hide() end
 end
 if not A.activeLife() or A.unsafe() or A.cinema or UnitIsAFK("player") or A.reading then quiet=0 return end
 local now=time()
 local z=GetRealZoneText() or ""
 if z=="" then return end
 quiet=GetUnitSpeed("player")==0 and quiet+dt or 0
 local w=J.week
 if on("diary") then
  if w.seen and now-w.seen>3*86400 then w.away=true end
  w.seen=now
  w.active=w.active+dt
  if quiet>=180 then w.silence=GetSubZoneText()~="" and GetSubZoneText() or z end
  w.places[z]=(w.places[z] or 0)+dt
  local sub=GetSubZoneText() or ""
  local p=LittleLifeDB.places[z.."|"..sub]
  if p and p.name then w.familiar=p.name end
  if now>=w.due and w.active>=1200 and quiet>=12 and A.ready(true)
    and not (WhisperingAvatarSettings and WhisperingAvatarSettings:IsShown())
    and not (GameMenuFrame and GameMenuFrame:IsShown()) and not (GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus()) then
   J.pages[#J.pages+1]={date=date("%d %B %Y",now),text=compose(w)}
   J.week=fresh(now)
   open()
   return
  end
 end
 if on("compassion") then J.careWait=math.max(0,J.careWait-dt*.5) end
 if on("seasons") then J.seasonWait=math.max(0,J.seasonWait-dt*.5) end
 if not A.ready() then return end
 if pending and now>pending.untilAt then pending=nil end
 if pending then
  A.speak(choose("care"..pending.key,tender[pending.key]))
  J.careWait=rand(1200,2400)
  pending=nil
 elseif on("seasons") and J.seasonWait<=0 then
  local s,m=calendar()
  if m~=J.month then
   local line
   if J.season and J.season~=s[1] then
    line="It's "..s[1].." now. "..choose(s[1],{s[2],s[3],s[4]})
   elseif J.month and m>J.month and m-J.month<12 then
    line=choose("change",{"A new month. I have a few ideas of my own for this one.",
     "I think I've changed a little since last month. I noticed it today.",
     "I remember wondering what I'd be like by now. Well, here I am."})
   elseif J.month and m-J.month>=12 then line="A whole year has slipped by. I still recognise myself."
   else line=choose(s[1],{s[2],s[3],s[4]}) end
   A.speak(line)
   J.month=m
   J.season=s[1]
   J.seasonWait=3600
  else J.seasonWait=120 end
 end
end
local elapsed=0
driver:SetScript("OnUpdate",function(_,dt)
 elapsed=elapsed+dt
 if elapsed>=1 then tick(math.min(elapsed,2)) elapsed=0 end
end)
for _,e in ipairs({"PLAYER_LOGIN","PLAYER_TARGET_CHANGED","UPDATE_MOUSEOVER_UNIT","COMBAT_LOG_EVENT_UNFILTERED","PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED","UNIT_HEALTH","PLAYER_DEAD"}) do driver:RegisterEvent(e) end
driver:SetScript("OnEvent",function(_,e,...)
 if e=="PLAYER_LOGIN" then
  LittleLifeDB.journal=LittleLifeDB.journal or {pages={},last={},week=fresh(time()),careWait=0,seasonWait=rand(180,600)}
  J=LittleLifeDB.journal
  quiet=0
 elseif e=="UNIT_HEALTH" then
  if on("diary") and solo() and (...)=="player" and UnitAffectingCombat("player")
   and UnitHealth("player")>0 and UnitHealth("player")<=UnitHealthMax("player")*.1 then nearDeath=true end
 elseif e=="PLAYER_REGEN_ENABLED" then
  if nearDeath and not UnitIsDeadOrGhost("player") then A.note("close",GetRealZoneText()) end
  nearDeath=false
 elseif e=="PLAYER_REGEN_DISABLED" or e=="PLAYER_DEAD" then
  nearDeath=false
  quiet=0
  if e=="PLAYER_DEAD" then A.note("death",GetRealZoneText()) end
  if A.reading then book:Hide() end
 elseif on("compassion") or on("diary") then
  if e=="PLAYER_TARGET_CHANGED" then animal("target")
  elseif e=="UPDATE_MOUSEOVER_UNIT" then animal("mouseover")
  elseif e=="COMBAT_LOG_EVENT_UNFILTERED" then combat(...) end
 end
end)

A.photoSeason=calendar
A.photoTender=tender
function A.photoBook()
 if not on("diary") then print("Enable Diary in /whisperingavatar first.") return end
 local function pick(pool) return pool[rand(#pool)] end
 local area=GetRealZoneText() or ""
 if area=="" then area="Azeroth" end
 samples={}
 for i,k in ipairs({"animal","heal","wish"}) do
  samples[i]={date=date("%d %B",time()-(3-i)*604800),
   text=string.format(pick(lines.walk),area).."\n\n"..pick(lines[k]).."\n\n"..pick(lines.endnote)}
 end
 sampleIndex=3
 open(samples[3])
end
function A.closePhotoBook() if samples then book:Hide() end end
