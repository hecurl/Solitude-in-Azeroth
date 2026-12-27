local _,A=...
local LastGoodbyeDB
local function allowed()
 return (A.enabled("goodbye") or A.enabled("love")) and not A.external and not A.unsafe()
end
local lines = {
 "I wish you could stay a little longer.",
 "And so, another little part of my life ends.",
 "I wonder how much time we have left together.",
 "The world will go on without me.",
 "I was getting used to having you here.",
 "Even the longest journeys end in silence.",
 "I suppose this is where we part again.",
 "How quickly our time disappears.",
 "One day, we will part without knowing it is the last time.",
 "I wish I could remember every moment.",
 "There are so many things I never said.",
 "It's getting quiet again.",

 "I thought we'd get a little farther.",
 "Was that really the last bend in the road for us today?",
 "I can still hear our footsteps.",
 "I had my eye on that far hill.",
 "I don't remember deciding to stop here.",
 "A strange little place to say goodbye.",
 "I wonder where the road goes after we leave it.",
 "I thought we had another mile in us.",
 "So this is as far as we go.",
 "I kept walking a little slower toward the end.",
 "We passed so many places we'll never see again.",
 "I should have looked back at the last turn.",

 "I had something to tell you a moment ago.",
 "Funny how I always think of it as you're leaving.",
 "I never quite know what to do with my hands at goodbyes.",
 "I think I'll leave the rest unsaid.",
 "It sounded less sad before I said it.",
 "I almost called out to you just then.",
 "I'd forgotten how long a goodbye can feel.",
 "I wanted to say something ordinary.",
 "Some words come a few seconds too late.",
 "I can feel the silence before it comes.",
 "I don't think I'll ever get used to this part.",
 "I wish there were a smaller word for goodbye.",

 "Already? I only just stopped counting the hours.",
 "Where did the middle of the day go?",
 "All that time, and now it fits into a few seconds.",
 "I can't remember the first thing we did today.",
 "I thought I'd remember that face longer.",
 "The little things go first.",
 "Someday I'll forget the name of this place.",
 "I can remember the light, but not the hour.",
 "I wonder how much of today I've already lost.",
 "Another day I'll have to remember in pieces.",
 "It seemed such a long day when it began.",
 "I miss it a little already.",

 "I can put my staff down now.",
 "My feet only start to ache when we stop.",
 "There's still dust in the folds of my robe.",
 "I wore the hem a little thinner today.",
 "I'm tired, but I don't quite want to sleep.",
 "I suppose I can let my shoulders fall now.",
 "I hadn't noticed how tightly I was holding on.",
 "My hands are still warm.",
 "I think I'll sit here a little while.",
 "How heavy my little bag feels all of a sudden.",
 "I've mended so many things that won't last.",
 "Even a priest runs out of prayers sometimes.",

 "For a little while, I forgot I was alone.",
 "I liked the quiet better when we shared it.",
 "It's a different sort of silence now.",
 "I wonder if anyone will pass this way tonight.",
 "How big the world gets when you leave.",
 "I'll miss having someone to show things to.",
 "There was room for two in that silence.",
 "I was just beginning to feel at home.",
 "I always listen for a little while afterward.",
 "It takes a moment to remember I'm on my own.",
 "I think I'll miss the walks most.",
 "For a moment I thought we were staying.",

 "Somewhere a door is closing for the last time.",
 "How many goodbyes have I mistaken for pauses?",
 "I wonder which of our days was the longest.",
 "Nothing looks any different when a day ends.",
 "I thought an ending would be easier to see coming.",
 "Most things end so quietly.",
 "We never do get the same day twice.",
 "Another small ending nobody else will notice.",
 "I wonder who remembers the places we've left.",
 "Even the footprints will be gone soon.",
 "We were here. It feels strange to say it already.",
 "Just a little less of us in the world.",

 "I wish I'd paid more attention on the way here.",
 "I hardly noticed the last bird we heard.",
 "I wonder where the others are sleeping tonight.",
 "There was a time when this all felt so far away.",
 "I used to think I'd be less lonely by now.",
 "I can almost hear the inn from here, in my head.",
 "It was nice to have nowhere to be for a while.",
 "I keep thinking of all the roads we walked past.",
 "Some days I miss places I've only seen once.",
 "I thought there'd be time to wander a little more.",
 "I think I knew it was getting late. I just didn't look.",
 "Oh. We're at the end again.",
}

local greetings={
 {
  "Oh... you're here.",
  "I thought I heard you.",
  "There you are. Come sit with me a moment.",
  "I had another dream I can't remember.",
  "I know that footstep.",
  "Hello, you. Shall we walk a little?",
  "It's good to hear another breath beside mine.",
  "I saved you the quiet side.",
  "Oh, hello. I was miles away just then.",
  "I think I remember where we left off.",
  "The world feels a little less empty now.",
  "I missed these little journeys of ours.",
  "Shall we walk together again?",
  "There you are. I was just tying my boots.",
  "I was wondering when you'd come.",
  "It's been quiet without you.",
 },
 {
  "Back already? I'm glad.",
  "Oh! I haven't even put my things away.",
  "That was a very small goodbye.",
  "I was still looking your way.",
  "You caught me mid-yawn.",
  "I thought that sounded like you coming back.",
  "Oh, good. I can finish what I was saying.",
  "We hardly had time to miss each other.",
  "I just sat down. Sit with me?",
  "I almost said goodbye again, out of habit.",
  "Well, hello again. That felt strange to say so soon.",
  "I didn't get very far without you.",
  "My tea's still warm. There's enough for two.",
  "You came back before I lost my train of thought.",
  "Oh, it's you again. I like that.",
  "I was halfway through untying this knot.",
  "That little rest will do, I suppose.",
  "I thought I heard you turn around.",
  "There you are again. Did we forget something?",
  "I left a little space beside me, just in case.",
  "I can still feel the road in my feet.",
  "I was just thinking of something to tell you.",
  "We can go a little farther after all.",
  "I didn't even get to the end of my song.",
  "I knew I'd hear those steps again soon.",
  "Oh, stay a minute. Watch this bit of light with me.",
  "That was quick. Let me find my other glove.",
  "I was only resting my eyes. Honest.",
  "The very same page. I haven't turned it yet.",
  "I like it when goodbye is this short.",
  "I still had my hand up to wave.",
  "A little more time together, then.",
 },
 {
  "Oh, hello again. I got a little sewing done.",
  "I left my boots by the door in my dream. Odd, isn't it?",
  "I made a start on that loose sleeve.",
  "I had a little nap. You were in it, I think.",
  "There you are. How did your part of the day go?",
  "I've been humming the same four notes for hours.",
  "Come here. I want to show you how neatly I fixed this.",
  "I found a smooth stone at the bottom of my bag.",
  "I thought I'd sleep longer. I'm glad I didn't.",
  "Was it only a few hours? The light feels different.",
  "I spent a while trying to remember a song from home.",
  "I counted my coins twice. Still the same, sadly.",
  "I kept a little bread for later. Is it later yet?",
  "It's nice to have you back within earshot.",
  "I've been watching the shadows move.",
  "I had time to miss you a little.",
  "There you are. I was enjoying the quiet, mostly.",
  "I wonder if we heard the same birds earlier.",
  "I've been practicing a very small prayer.",
  "I let my hair down for a while.",
  "Hello again. I think my feet have forgiven me.",
  "A few hours to myself and somehow my bag is messier.",
  "I was trying to picture the next turn in the road.",
  "You came back just as I was getting restless.",
  "I've been thinking about that last walk of ours.",
  "I tucked a flower in my book. I'd forgotten it was there.",
  "I dozed off with my hand around my staff again.",
  "I'm glad it's you. I'm still a bit sleepy.",
  "I had a perfectly good thought and then you made me smile.",
  "It's strange how quickly I get used to the quiet.",
  "I could use a little company on the way.",
  "Let me stretch. Then I'm all yours for a walk.",
 },
 {
  "There you are. It feels like half a world ago.",
  "I slept a little. The road kept going in my dreams.",
  "I was beginning to miss the sound of us walking.",
  "Oh, hello. I hope you got some rest too.",
  "I've had a long quiet spell to think things over.",
  "My first thought when I woke was of that road.",
  "I forgot how nice it is to turn and find you there.",
  "I was dreaming about a boat with no one at the oars.",
  "I'm a little slow waking up today. Stay close.",
  "It's good to have a reason to lace these up again.",
  "I kept thinking I'd hear you a little sooner.",
  "I wonder what the sky looked like where you were.",
  "I spent some time listening to my own heartbeat.",
  "Oh, you're back. I have a head full of odd dreams.",
  "I've been awake a while. Just listening.",
  "I tried to remember every place we stopped last time.",
  "The quiet got a little thin toward the end.",
  "I think I'd like a slow walk with you today.",
  "There you are. I saved the last page to read with you.",
  "I dreamed I was following your footsteps through snow.",
  "How lovely to hear a sound I know.",
  "I lost track of the hours somewhere.",
  "I found a crease in my sleeve where I slept on it.",
  "I woke up thinking I was somewhere we used to go.",
  "I had a whole conversation with you in my head.",
  "For a while, the only voice I heard was mine.",
  "I'm glad we get a little more of this day together.",
  "I could tell it was you before I opened my eyes.",
  "I was trying to decide which way we'd go.",
  "It was a long stretch of quiet, wasn't it?",
  "I had the strangest feeling I'd see you about now.",
  "Welcome back. Let me wake up the rest of the way.",
 },
 {
  "It's been a little while, hasn't it?",
  "I thought of you yesterday, quite out of nowhere.",
  "I slept through the part of my dream where you came back.",
  "I missed hearing us set off together.",
  "Yesterday was a little too quiet for me.",
  "I almost went for a walk alone. I read instead.",
  "Oh, there you are. I kept losing my place in this book.",
  "I tried saying good morning to myself. It felt silly.",
  "I wonder if yesterday was a long day for you too.",
  "I found a little tear in my robe and remembered our last trip.",
  "I had a dream we were both very old.",
  "The last time we were here feels farther away than it is.",
  "I spent yesterday mending things that hardly needed it.",
  "I was beginning to talk to the birds.",
  "I kept a little list of things to tell you. Somewhere.",
  "There you are. I missed the way we take our time.",
  "I think the quiet sounds different on the second day.",
  "I wondered what you were doing when the light changed.",
  "I made up a story about where you'd gone.",
  "I had a long dream about a room with two chairs.",
  "Oh, it's good to have someone to whisper to.",
  "I was a little lonely yesterday, even with all those dreams.",
  "I've been looking forward to this bit.",
  "I think I missed our little stops more than the walking.",
  "Yesterday I remembered a joke too late to tell you.",
  "I've been taking the long way through my memories.",
  "I saved a small thought for you and now it's gone.",
  "It feels like I left a sentence unfinished yesterday.",
  "I'm glad we're picking up here.",
  "I wondered if you'd remember this place the way I do.",
  "I put on my good gloves today. Just a feeling.",
  "Come a little closer. I'm still half in yesterday.",
 },
 {
  "A few days apart, and I almost said hello twice.",
  "I missed you most in the little pauses.",
  "I kept finding things you'd have stopped to look at.",
  "The days got a little hard to tell apart.",
  "I learned a whole song. I've forgotten the beginning already.",
  "I had to think for a moment which way we were facing.",
  "I spent a few evenings with an old book for company.",
  "There you are. I missed wandering off the road with you.",
  "I was starting to forget what we meant to do here.",
  "I watched a little patch of light come back day after day.",
  "I made friends with a spider. A very shy one.",
  "A few days ago I dreamed you brought me flowers.",
  "I started a letter to you. I got as far as your name.",
  "I had a lot to say a few days ago. Hello will do.",
  "I kept your place beside me out of habit.",
  "I missed having someone who knows why I stop here.",
  "I found myself humming the tune we used to walk to.",
  "I was getting very good at sitting still.",
  "I wonder how many little things have changed since we parted.",
  "I thought I heard you once, a few days back.",
  "My hands have been busy. My thoughts kept wandering off to you.",
  "For a few days the world felt very wide.",
  "I got used to my own company again. Almost.",
  "I missed the way we can be quiet together.",
  "There you are. Let me look at you a moment.",
  "I dreamed of a road that curved all the way back here.",
  "The other day I caught myself saving you half an apple.",
  "I got a little tired of remembering. Shall we go?",
  "I wonder if you thought of this place once or twice.",
  "I didn't know how much I'd missed that familiar sound.",
  "I think I'd like to walk beside you for a while.",
  "All those days, and here we are in the same little spot.",
 },
 {
  "Oh... I know those footsteps.",
  "It's been long enough for the flowers in my book to dry.",
  "I wondered if I'd still know where to begin.",
  "I thought of our first walk the other day.",
  "I had time to forget the ending of my favorite story.",
  "The days folded into one another for a while.",
  "I kept remembering the most ordinary things about us.",
  "I missed the roads we never meant to take.",
  "I think I've worn a little hollow in this patch of time.",
  "I've been to so many old places in my sleep.",
  "I remember thinking, a week ago, how quiet it was.",
  "There you are. I'd forgotten how easy this feels.",
  "I was reading an old letter when I thought I heard you.",
  "It took me a moment to come back from where my mind had gone.",
  "I hope the days were kind to you.",
  "I remember the last light we walked through together.",
  "I have a little collection of dreams now.",
  "Somewhere along the way I stopped counting the evenings.",
  "I missed your company on the dull days most of all.",
  "I've had the same ribbon in my hair for ages.",
  "I tried to draw our route from memory. It came out crooked.",
  "The first few days I kept thinking of things to show you.",
  "I went a whole day without thinking about the road.",
  "I kept a pressed leaf to remind me of our last walk.",
  "It's been a while since I felt like going anywhere.",
  "I wondered what I'd say when I saw you again.",
  "I think I remember the sound of us laughing best.",
  "The world seems a little smaller with you here again.",
  "I had forgotten the comfort of a familiar silence.",
  "Hello, old friend. That feels right today.",
  "I'm a little out of practice at sharing my thoughts.",
  "Shall we start with a road we know?",
 },
 {
  "For a moment, I almost forgot what it felt like to have you here.",
  "Oh... there you are. Let me take that in.",
  "It's been so long. I still knew it was you.",
  "How much of our old road do you remember?",
  "I thought I'd dreamed a few of those places we went.",
  "I know that sound from another part of my life.",
  "It's strange to hear myself say welcome back after so long.",
  "I kept one little thing from every place I could remember.",
  "The last time we walked together feels like an old story.",
  "I think I knew you first by the way the quiet changed.",
  "I wonder if we're still the same two travelers.",
  "A month went by. Then I lost count.",
  "I found our old trail in a dream once.",
  "I forgot the name of that town, but I remember us there.",
  "Oh, I remember now. This is how our days used to begin.",
  "I have so many beginnings of letters to you.",
  "The ink has faded a little. I can still read it.",
  "There are whole days I only remember because you were there.",
  "I was younger the last time I heard that sound.",
  "I've carried the memory of one little walk for so long.",
  "I wonder which way our feet will take us now.",
  "You feel familiar in a way I'd almost forgotten.",
  "I can still tie this old knot with my eyes shut. See?",
  "I used to know exactly what I'd say if we met again.",
  "Somewhere in all that time, I forgot how to say hello.",
  "I remember your company better than I remember the journey.",
  "I've been keeping a place for you in a very old story.",
  "I wonder how many times the moon has changed since then.",
  "Even after all this time, I turn the same way to greet you.",
  "It's you. For a second I thought I was still asleep.",
  "I think I'd like to hear our footsteps together again.",
  "Hello again. Let's take the first few steps slowly.",
 },
}
-- Keep the original saved bags. Each shuffle is a path through the unused
-- lines, with a different subject and opening at each step.
local themes={
 "dream sleep slept nap doze awake woke wak yawn asleep",
 "quiet silence silent lone company lonely empty solitude",
 "footstep steps sound hear heard listen voice whisper breath",
 "road walk trail mile journey wander path route traveling travelers hill",
 "book page read ink letter draw story stories wrote",
 "glove sew mend ribbon robe hair boot knot sleeve hem bag staff",
 "song hum tune notes bird",
 "light shadow sky moon sun",
 "forget forgot remember memor old nostalgia",
 "hour minute second count time clock",
 "goodbye parting farewell end ends ending last",
 "words say said saying tell told sentence conversation whisper",
 "miss missing wish",
 "thought think thinking wonder wondering",
 "tea apple bread warm food",
 "hello welcome greet",
}
local cache={}
local function tags(line)
 if cache[line] then return cache[line] end
 local t={}
 local lower=line:lower()
 local words={}
 for word in lower:gmatch("[%a']+") do
  words[#words+1]=word
  if #word>=5 and not (" little there about where again still today would could never really thing something moment "):find(" "..word.." ",1,true) then
   t[word]=true
  end
  for i,group in ipairs(themes) do
   for stem in group:gmatch("%S+") do
    if word:sub(1,#stem)==stem and (stem~="end" or word~="endless") then t[i]=true break end
   end
  end
 end
 t["start:"..table.concat(words," ",1,math.min(2,#words))]=true
 cache[line]=t
 return t
end
local function similar(a,b)
 if not a or not b then return false end
 if a==b then return true end
 local other=tags(b)
 for key in pairs(tags(a)) do if other[key] then return true end end
 return false
end

local function pick(pool,state,previous)
 local bag=state.bag
 if type(bag)~="table" then bag=nil end
 if bag then
  local seen={}
  for _,id in ipairs(bag) do
   if not pool[id] or seen[id] then bag=nil break end
   seen[id]=true
  end
 end
 if not bag or #bag==0 or state.count and state.count~=#pool then
  bag={}
  for i=1,#pool do bag[i]=i end
  state.bag,state.ready,state.count=bag,nil,#pool
 end
 local last=pool[state.last]
 if not state.ready or similar(pool[bag[#bag]],previous) then
  -- Randomize candidates, backtrack around difficult endings. Bound the
  -- search for older saved bags that contain only similar lines.
  local budget
  local function arrange(n,prior)
   if n==0 then return true end
   if budget<=0 then return false end
   budget=budget-1
   local choices={}
   for i=1,n do
    local line=pool[bag[i]]
    if not similar(line,prior) and (n<#bag or not similar(line,previous)) then
     choices[#choices+1]=i
    end
   end
   while #choices>0 and budget>0 do
    local index=math.random(#choices)
    -- Place the most constrained lines early enough to separate them.
    if n<=12 and n>=3 then
     local high,indexBest=-1,nil
     for offset=0,#choices-1 do
      local pos=(index+offset-1)%#choices+1
      local conflicts=0
      for x=1,n do
       if similar(pool[bag[choices[pos]]],pool[bag[x]]) then conflicts=conflicts+1 end
      end
      if conflicts>high then high=conflicts indexBest=pos end
     end
     index=indexBest
    end
    local j=table.remove(choices,index)
    bag[n],bag[j]=bag[j],bag[n]
    if arrange(n-1,pool[bag[n]]) then return true end
    bag[n],bag[j]=bag[j],bag[n]
   end
   return false
  end
  for attempt=1,12 do
   budget=80+#bag
   state.ready=arrange(#bag,last)
   if state.ready or #bag<=5 then break end
  end
  if not state.ready then
   local best,score={},-1
   for i,id in ipairs(bag) do
    local v=(similar(pool[id],previous) and 0 or 2)+(similar(pool[id],last) and 0 or 1)
    if id==state.last then v=-1 end
    if v>score then best,score={},v end
    if v==score then best[#best+1]=i end
   end
   local j=best[math.random(#best)]
   bag[j],bag[#bag]=bag[#bag],bag[j]
  end
 end
 state.last=table.remove(bag)
 return pool[state.last]
end

-- Only commit a draw once its text has reached readable opacity.
local pending
local function preview(pool,state,previous)
 local copy={last=state.last,count=state.count,ready=state.ready}
 if type(state.bag)=="table" then
  copy.bag={}
  for i,id in ipairs(state.bag) do copy.bag[i]=id end
 end
 local line=pick(pool,copy,previous)
 pending=function()
  state.bag,state.count,state.ready,state.last=copy.bag,copy.count,copy.ready,copy.last
  if pool~=lines then LastGoodbyeDB.previousGreeting=line end
 end
 return line
end
local whisper
local function showText(alpha)
 whisper:SetAlpha(alpha)
 if pending and alpha>=.5 then pending() pending=nil end
end
local function greeting(db)
 local stamp=tonumber(db.away)
 local elapsed=stamp and time()-stamp
 db.away=nil
 local k=1
 if elapsed and elapsed>=0 then
  k=2
  for _,limit in ipairs({3600,21600,86400,259200,604800,2592000}) do
   if elapsed>=limit then k=k+1 end
  end
 end
 local pool=greetings[k]
 if type(db.draws)~="table" then db.draws={} end
 if type(db.previousGreeting)~="string" then db.previousGreeting=nil end
 local draw=type(db.draws[k])=="table" and db.draws[k] or {}
 db.draws[k]=draw
 return preview(pool,draw,db.previousGreeting)
end

local function choose()
 LastGoodbyeDB = LastGoodbyeDB or {}
 return preview(lines,LastGoodbyeDB)
end

local f=CreateFrame("Frame",nil,UIParent)
f:SetAllPoints(UIParent)
f:SetFrameStrata("TOOLTIP")
f:EnableMouse(false)
f:Hide()
local shade=f:CreateTexture(nil,"BACKGROUND")
shade:SetAllPoints(f)
shade:SetTexture(0,0,0,1)
local thoughtFrame=CreateFrame("Frame",nil,f)
thoughtFrame:EnableMouse(false)
whisper=thoughtFrame:CreateFontString(nil,"OVERLAY")
whisper:SetTextColor(1,.97,.89)
whisper:SetShadowColor(0,0,0,.4)
whisper:SetShadowOffset(1,-1)
whisper:SetPoint("TOP",thoughtFrame,"TOP",0,0)
whisper:SetJustifyH("CENTER")
local loveScene
local function scene(intro)
 local line,commit,isLove=A.story(intro)
 if not A.enabled("goodbye") and not isLove then return false end
 A.clearLine()
 A.cinema=true
 loveScene=isLove
 if line then
  LastGoodbyeDB.away=nil
  pending=commit
 elseif intro then line=greeting(LastGoodbyeDB)
 else line=choose() end
 local apply=pending
 pending=function()
  if apply then apply() end
  A.remember(line)
 end
 whisper:SetText(line)
 return true
end
local layout=A.thoughtLayout(thoughtFrame,whisper)

local function smooth(x)
 x=math.max(0,math.min(1,x))
 return x*x*(3-2*x)
end
local key="Sound_MasterVolume"
local popup,started,volume,zoom,travel,nextTick,back,dark,ink
local intro,entered
local expected
local function beginSound()
 volume=tonumber(GetCVar(key))
 expected=volume
end
local function fadeSound(level)
 if not expected then return end
 -- Respect a manual change or another addon's volume setting.
 if tonumber(GetCVar(key))~=expected then expected=nil return end
 local target=volume*level
 if math.abs(target-expected)>.00001 or ((level==0 or level==1) and expected~=target) then
  SetCVar(key,target)
  expected=tonumber(GetCVar(key))
 end
end
local function restore()
 if not started then return end
 A.cinema=false
 intro,started,popup,back,pending=nil,nil,nil,nil,nil
 f:Hide()
 fadeSound(1)
 if travel>0 then CameraZoomOut(travel) end
end
local function cancel()
 if started and not back then back=GetTime() end
end
local function start(p)
 if not (A.enabled("farewell") or (A.enabled("love") and A.option("farewell") and A.option("goodbye"))) or not LastGoodbyeDB or not allowed() then return end
 if p.which~="CAMP" and p.which~="QUIT" then return end
 if started then restore() end
 if UnitAffectingCombat("player") or (UIParent.IsVisible and not UIParent:IsVisible()) then return end
 layout()
 if not scene(false) then return end
 whisper:SetAlpha(0)
 shade:SetAlpha(0)
 beginSound()
 zoom=GetCameraZoom and math.min(5,math.max(0,GetCameraZoom()-3)*.4) or 0
 popup,started,travel,nextTick,dark,ink=p,GetTime(),0,0,0,0
 f:Show()
end
f:SetScript("OnHide",function() if started then restore() end end)
f:SetScript("OnUpdate",function()
 if not started then return end
 if A.unsafe() or (loveScene and (not A.enabled("love") or not A.option("farewell") or not A.option("goodbye")))
  or (not loveScene and (not A.enabled(intro and "greeting" or "farewell") or not A.enabled("goodbye"))) then restore() return end
 local now=GetTime()
 local t=now-started
 if intro then
  if t>=20 or UnitAffectingCombat("player") or (GetUnitSpeed and GetUnitSpeed("player")>0) then
   restore()
   return
  end
  local light=smooth((t-3)/12)
  shade:SetAlpha(1-light)
  showText(smooth((t-5)/2)*smooth((20-t)/5))
  if now>=nextTick then
   nextTick=now+.05
   fadeSound(light)
  end
  return
 end
 if not popup:IsShown() or (popup.which~="CAMP" and popup.which~="QUIT") then cancel() end
 if t>23 then restore() return end
 local a,b
 if back then
  local r=1-smooth((now-back)/.8)
  if r<=0 then restore() return end
  a,b=dark*r,ink*r
 else
  dark=smooth(t/20)
  ink=smooth((t-5)/2)*smooth((15-t)/2)
  a,b=dark,ink
 end
 shade:SetAlpha(a)
 showText(b)
 if now>=nextTick then
  nextTick=now+.05
  fadeSound(1-a)
  if not back then
   local delta=zoom*smooth(t/18)-travel
   if delta>.001 then CameraZoomIn(delta) travel=travel+delta end
  end
 end
end)
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("PLAYER_LOGOUT")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("PLAYER_REGEN_DISABLED")
f:RegisterEvent("PLAYER_LEAVING_WORLD")
f:SetScript("OnEvent",function(self,event)
 if event=="PLAYER_LOGIN" then
  LittleLifeDB.goodbyeState=LittleLifeDB.goodbyeState or {}
  LastGoodbyeDB=LittleLifeDB.goodbyeState
  A.external=IsAddOnLoaded("LastGoodbye")
  if A.external then print("Whispering Avatar - Disable standalone LastGoodbye for combined scenes. Built-in scenes paused.") end
 elseif event=="PLAYER_LOGOUT" then
  restore()
  if type(LastGoodbyeDB)~="table" then LastGoodbyeDB={} end
  LastGoodbyeDB.away=time()
 elseif event=="PLAYER_ENTERING_WORLD" then
  if entered then return end
  entered=true
  if type(LastGoodbyeDB)~="table" then LastGoodbyeDB={} end
  if not A.enabled("greeting") or not allowed() or (UIParent.IsVisible and not UIParent:IsVisible()) or UnitAffectingCombat("player") or UnitIsDeadOrGhost("player") or
     (GetUnitSpeed and GetUnitSpeed("player")>0) then
   LastGoodbyeDB.away=nil
   return
  end
  layout()
  scene(true)
  whisper:SetAlpha(0)
  shade:SetAlpha(1)
  beginSound()
  started,intro,nextTick,travel=GetTime(),true,0,0
  fadeSound(0)
  f:Show()
 else restore() end
end)
for i=1,STATICPOPUP_NUMDIALOGS or 4 do
 local p=_G["StaticPopup"..i]
 if p then
  p:HookScript("OnShow",start)
  p:HookScript("OnHide",function(self) if popup==self then cancel() end end)
 end
end
