local _,A=...
local D
local rand=math.random
local function place()
 local z,s=GetRealZoneText() or "",GetSubZoneText() or ""
 if z=="" then z=GetZoneText() or "" end
 if s==z then s="" end
 return z,s,z.."|"..s
end
local groups={compass="exploration",hints="exploration",area="exploration",discovery="exploration",
 life="personality",wishes="personality",heart="personality",names="personality",voice="personality",
 goodbye="personality",greeting="personality",farewell="personality",seasons="personality",compassion="personality",
 love="affection"}
function A.option(k)
 if not D then return false end
 if D.modules[k]~=nil then return D.modules[k] end
 if k=="life" or k=="compass" or k=="love" or k=="goodbye" then return D[k]~=false end
 return D.switches[k]~=false
end
function A.enabled(k)
 if not D then return false end
 local parent=groups[k]
 return (not parent or D.modules[parent]~=false) and A.option(k)
end
function A.activeLife()
 return A.enabled("personality") or A.enabled("affection") or A.enabled("diary")
end
local function excluded()
 return IsInInstance() or GetNumPartyMembers()>0 or GetNumRaidMembers()>0
  or A.travel() or (IsFlying and IsFlying())
end
function A.unsafe()
 return excluded() or UnitIsDeadOrGhost("player") or UnitAffectingCombat("player")
  or (WorldMapFrame and WorldMapFrame:IsShown()) or not UIParent:IsVisible()
end
local function terrain(z,s)
 local n=(s~="" and s or z):lower()
 if n:find("lake") or n:find("loch ") or n:find("pond") then return "lake" end
 if n:find("shore") or n:find("beach") or n:find("coast") or n:find("strand") or n:find("harbor") or n:find("bay") or n:find("port of") then return "sea" end
 if n:find("cave") or n:find("mine") or n:find("cavern") or n:find("grotto") then return "cave" end
 if n:find("hill") or n:find("peak") or n:find("ridge") or n:find("summit") then return "hill" end
 if n:find("wood") or n:find("grove") or n:find("forest") or n:find("glade") then return "woods" end
 return "road"
end
local wishes={
 snow={{"I wonder how quiet it gets in Winterspring.","I'd like to leave a trail of little footprints in the snow."},
 {"Snow at last. Look how far our footprints go.","You remembered. I want to hear it crunch under my boots."},
 "I was thinking about that walk in the snow.","Perhaps I'll dream of snow tonight."},
 sea={{"I miss the smell of salt on the wind.","I'd like to see the sea again someday."},
 {"You remembered… I wanted to see the sea.","All that water, right to the edge of the sky. Just as I'd hoped."},
 "I still fancy a walk by the sea.","I think I'll fall asleep listening to the waves."},
 home={{"I'd like to go back to Elwynn one day.","I miss the little roads through Elwynn Forest."},
 {"Elwynn. I'd forgotten how green it all was.","You remembered. I know this bit of road."},
 "I've been thinking of Elwynn again.","I think I'll dream of Elwynn tonight."},
 inn={{"I'd like to sleep somewhere with a roof for a change.","A warm bed would be lovely one of these nights."},
 {"Oh, a place to rest. Just what I wanted.","You found us a place to stay."},
 "I could still do with a little rest.","It's nice to have a place to sleep."},
 sit={{"One day I'd like us to stop for a whole minute and do absolutely nothing.","Let's find a quiet place to stand still for a minute sometime."},
 {"There. A whole minute to ourselves.","I liked that. Just standing here with you."},
 "I still fancy a little time to do nothing.","I'll remember that quiet minute."}
}
local landmarks={}
wishes.lake={{"I'd like to see a lake small enough to walk around.","I feel like looking for skipping stones by a lake."},
 {"That one there. Flat and round. Perfect.","I could spend all afternoon trying to make one skip twice."},
 "I still have a lake in mind.","I can almost hear that little plop again.","Perhaps tomorrow we'll find a lake."}
landmarks.lake={"lake","loch","pond","reservoir"}
wishes.river={{"I wonder where the nearest river goes.","I'd like to walk beside running water for a bit."},
 {"There it goes. I wonder who'll see it next.","Let's follow it with our eyes for a while."},
 "I've been thinking about running water.","That river will keep going while we sleep.","Maybe we'll hear a stream tomorrow."}
landmarks.river={"river","stream","brook","creek","rapids"}
wishes.fall={{"I want to stand by a waterfall and try to hear myself think.","I'd love to feel the spray from a waterfall."},
 {"I could say anything here and nobody would hear.","Oh, I'd forgotten how loud water can be."},
 "I still want to find those falls.","I think I'll hear water all night.","I might dream of a waterfall."}
landmarks.fall={"falls","waterfall","cascade"}
wishes.bridge={{"I'd like to stop halfway across a bridge for once.","I wonder what we usually hurry past on bridges."},
 {"So this is what we miss when we hurry.","I like being between two places."},
 "I keep thinking of a bridge.","I liked that little bit between here and there.","Maybe we'll cross a bridge tomorrow."}
landmarks.bridge={"bridge","viaduct","span"}
wishes.island={{"I'd like to spend a little time on an island.","I wonder how it feels to have water on every side."},
 {"It's like having a whole little world to ourselves.","I wonder how long it would take to walk the edge."},
 "I still fancy a visit to an island.","I'm glad we came all this way across.","I might dream of a little island."}
landmarks.island={"island","isle","atoll"}
wishes.harbour={{"Could we go down to the docks one day, just to watch?","I'd like to see a landing and imagine where everyone goes."},
 {"I wonder who's waiting for someone today.","We can stay ashore and still wonder where we'd end up."},
 "I'm still curious about the landings.","I think I'd recognise this place by the sound alone.","Perhaps we'll wander down to the docks."}
landmarks.harbour={"harbor","harbour","wharf","docks","pier","landing"}
wishes.woods={{"I feel like getting a little lost among trees.","I'd like to be somewhere the branches almost meet overhead."},
 {"I wonder how many nests we're walking under.","I like the way a wood makes a secret of the next few steps."},
 "I've been missing the trees.","I hope something small sleeps well up there.","Maybe there'll be trees in my dreams."}
landmarks.woods={"forest","wood","grove","glade","thicket","woods"}
wishes.hill={{"I'd like to climb somewhere high and look back.","I want to see how small the road looks from a hill."},
 {"Was that really so far on foot?","I wonder how far away someone could see us from here."},
 "I still feel like climbing a hill.","My legs will remember this climb tomorrow.","Maybe we'll find a ridge to climb."}
landmarks.hill={"hill","hills","peak","peaks","ridge","summit","bluff","heights"}
wishes.valley={{"I feel like finding a valley tucked away somewhere.","I'd like to see what settles in a hollow between the hills."},
 {"It feels like the land has folded around us.","I'd have missed this if I'd only looked up."},
 "I'm still thinking of a sheltered hollow.","I like the thought of sleeping low in the land.","Perhaps there's a valley ahead."}
landmarks.valley={"valley","vale","hollow","basin"}
wishes.cave={{"I'm curious about the mouth of a cave. Just the first few steps.","I'd like to hear what my footsteps sound like in a cavern."},
 {"Oh. For a moment I thought someone was following us.","That's quite far enough to satisfy my curiosity."},
 "I'm still a little curious about caves.","I'm glad we had each other in there.","Perhaps a little cave tomorrow, if we're brave."}
landmarks.cave={"cave","cavern","caverns","grotto","den","lair"}
wishes.mine={{"I'd like to see where people dig all that stone out.","I wonder what the inside of a mine looks like up close."},
 {"Somebody made the first cut here by hand.","I wonder what they carried home in their pockets."},
 "I've been curious about the old diggings.","I'll think of this place when I see a stone wall.","Maybe we'll pass a quarry."}
landmarks.mine={"mine","mines","quarry","excavation"}
wishes.farm={{"I feel like taking a little detour past a farm.","I'd like to see someplace where things are grown."},
 {"I wonder what they grow first in spring.","I'd quite like to know how to tend a place like this."},
 "I keep thinking of farm life.","I could dream a whole other life here.","Perhaps we'll pass some fields tomorrow."}
landmarks.farm={"farm","farms","farmstead","fields","pasture","ranch","orchard","vineyards"}
wishes.mill={{"I'd like to visit a mill. I used to draw them badly.","I wonder if I could sketch a mill from memory."},
 {"Oh, that's the bit I always get wrong.","I'd need a much bigger piece of paper."},
 "I still want a good look at a mill.","I'll try drawing it again in my sleep.","Perhaps tomorrow I'll find a mill to sketch."}
landmarks.mill={"mill","mills","windmill","lumbermill"}
wishes.ruins={{"I'd like to visit some ruins and guess where the kitchen was.","I wonder if we could make out a front door in some old ruins."},
 {"I think I'd have put the table over there.","Someone must have known the way around here in the dark."},
 "I've been picturing those old rooms.","I hope there were happy days here too.","Maybe we'll find an old house in pieces."}
landmarks.ruins={"ruins","ruined","remains","rubble"}
wishes.tower={{"I want to look all the way up a tower until I get dizzy.","I wonder how many stairs it takes to reach the top of a tower."},
 {"My neck hurts a little. I did ask for that.","Imagine getting halfway up and forgetting something."},
 "I've still got towers on my mind.","I'm quite glad my bed isn't all the way up there.","I might dream of very tall stairs."}
landmarks.tower={"tower","towers","watchtower","spire","lighthouse"}
wishes.gate={{"I'd like to go through a great gate very slowly.","I want to see a gate big enough for giants."},
 {"I wonder how many people have come through here for the first time.","I feel rather small. In a nice way."},
 "I'm still looking out for a great gate.","We got this far together.","Perhaps we'll pass through a gate tomorrow."}
landmarks.gate={"gate","gates","gateway","portcullis"}
wishes.chapel={{"I'd like to visit a shrine and think of someone I've forgotten.","I want to take a quiet thought to a chapel or temple."},
 {"I remembered a voice before I remembered the face.","There. I found a few words after all."},
 "I still have a thought to leave at a shrine.","I'm glad there was a place for that thought.","Maybe we'll find a little chapel tomorrow."}
landmarks.chapel={"chapel","cathedral","church","abbey","temple","shrine","sanctum"}
wishes.grave={{"I'd like to visit a resting place nobody visits much.","I feel like keeping the dead company for a little while."},
 {"We came by today. That's something.","I hope someone still remembers the funny things they did."},
 "I've been thinking about the quiet graves.","Goodnight to everyone here.","Perhaps we'll stop by an old graveyard."}
landmarks.grave={"graveyard","cemetery","tomb","tombs","crypt","burial","sepulcher"}
wishes.camp={{"I wonder where other travellers make camp.","I'd like to spend a moment at a little outpost."},
 {"I wonder who's on the last watch.","I bet everybody here has a different cure for sore feet."},
 "I'm still curious about those little camps.","I hope the watch has an uneventful night.","Maybe we'll come across a camp."}
landmarks.camp={"camp","encampment","campsite","outpost"}
wishes.road={{"I'd like to follow a path with a name of its own.","I wonder who gets to name the roads."},
 {"I think I'll remember what this stretch is called.","Someone walked here before there was a path."},
 "I'm still looking out for a named path.","I liked knowing the name of the way we took.","Maybe we'll find a road worth naming."}
landmarks.road={"road","path","trail","pass","crossroads","highway","causeway"}
wishes.garden={{"I'd like to see a garden or a little courtyard.","I feel like wandering through a park or a terrace."},
 {"I'd put a bench just there.","I think I'd come here with a book."},
 "I still fancy a little courtyard.","I found a place I'd like to read someday.","Perhaps a garden tomorrow."}
landmarks.garden={"garden","gardens","park","terrace","courtyard"}
wishes.keep={{"I wonder how it feels to live behind thick walls.","I'd like to have a look at a keep or a fortress."},
 {"I'd miss being able to see the road from my window.","I wonder if anyone ever feels quite safe here."},
 "I'm still curious about those great walls.","I prefer a little room with a window, I think.","Perhaps we'll pass a fort."}
landmarks.keep={"keep","fort","fortress","hold","stronghold","castle","citadel"}
wishes.marsh={{"I feel like listening for frogs in a marsh.","I'd like to see a wetland and try to keep my socks dry."},
 {"I should have brought another pair.","I wonder where the littlest frogs hide."},
 "I'm still thinking of the marshes.","I'll leave my boots by the door.","Perhaps I'll dream of frogs."}
landmarks.marsh={"marsh","swamp","fen","bog","mire","wetlands","marshes"}
wishes.sand={{"I want to see how many colours dry country has.","I'd like to go somewhere dusty and wide for a change."},
 {"I thought there'd be just one shade of brown.","I'll be shaking bits of this place out of my clothes for days."},
 "I'm still curious about the dry lands.","I think I've brought a little of the dust to bed.","Maybe we'll see the dry country soon."}
landmarks.sand={"tanaris","silithus","desert","dunes","sands","badlands"}
wishes.village={{"I feel like visiting a little settlement and guessing who lives where.","I'd like to see a place small enough for everyone to know each other."},
 {"I wonder how long they'd call us the newcomers.","I think I'd like to know the neighbours here."},
 "I still fancy a visit to a little village.","I can almost imagine having an address here.","Maybe we'll find a little settlement tomorrow."}
landmarks.village={"village","hamlet","town","shire","settlement"}
wishes.swim={{"I feel like going for a swim with all my clothes on.","I'd like to float for a bit and let my feet forget the ground."},
 {"Oh! That's woken me up.","For a moment my feet weighed nothing."},
 "I still fancy that swim.","I think there's water in my ear.","Perhaps tomorrow we'll get our feet wet."}
wishes.indoors={{"I'd like to duck inside somewhere and let my eyes adjust.","I feel like stepping indoors for a little while."},
 {"Oh, it feels different in here.","I'd forgotten how nice it is to be under cover."},
 "I'm still longing for a roof overhead.","I like being tucked away in here.","Perhaps we'll spend some time indoors."}
wishes.ride={{"I'd like to go for a ride, even a short one.","I feel like travelling a little way in the saddle."},
 {"I always forget how different the world looks up here.","I could get used to this rhythm."},
 "I still feel like a ride.","I think I'll feel that swaying in my sleep.","Perhaps a little ride tomorrow."}
wishes.walk={{"I feel like walking slowly for half a minute, just to see what we notice.","Could we take thirty seconds at a walk on foot sometime?"},
 {"I never realised how much I hurry.","There was time to look both ways and still keep walking."},
 "I still fancy a slow little walk.","I liked the pace we chose.","Maybe we'll take a slow walk tomorrow."}
wishes.stars={{"I'd like to stand outside for half a minute late at night.","I want thirty quiet seconds outdoors under the night sky."},
 {"I found a little pattern of my own up there.","I think the night suits us."},
 "I'm still wishing for a moment under the night sky.","I hope the sky stays like this a little longer.","Perhaps a night walk another time."}
wishes.morning={{"I'd like to be outside one morning and see the world getting started.","I wonder how the open air feels before noon."},
 {"Good morning, world. We're here too.","I like having so much day left."},
 "I'm still hoping for a morning outside.","I liked sharing the morning with you.","Perhaps we'll be up early next time."}
wishes.back={{"I'd like to go back to a spot we've already passed through.","I feel like retracing our steps to somewhere familiar."},
 {"Oh, I know this bit. It feels shorter the second time.","Funny how quickly a place becomes familiar."},
 "I'm still thinking about going back a little way.","I'm glad we saw this place twice.","Maybe we'll retrace a few steps."}
wishes.new={{"I'd like to set foot somewhere we haven't written down yet.","I feel like finding a place that's new to our little journal."},
 {"I wonder what we'll remember about our first time here.","I like the first few moments before I know my way around."},
 "I'm still curious about places we haven't recorded.","Now there's one more place we know.","Perhaps we'll add somewhere new tomorrow."}
wishes.linger={{"I'd like to spend five whole minutes in one little area.","I feel like staying somewhere for five minutes and getting to know it."},
 {"I think I could find my way around with my eyes shut now.","Five minutes went by so quietly."},
 "I still fancy lingering in one place.","I'm glad we gave this place a little time.","Perhaps we'll linger a while next time."}
wishes.animal={{"I'd like to take a good look at a living little critter.","I want to pick out one tiny creature and give it a name."},
 {"Pip. Just for today.","I wonder what you call yourself."},
 "I still have a name ready for a little creature.","Goodnight, little stranger.","Perhaps we'll meet someone very small."}
local function eligible(id)
 local english=not GetLocale or GetLocale()=="enUS" or GetLocale()=="enGB"
 if landmarks[id] or id=="snow" or id=="sea" or id=="home" or id=="animal" then
  return english and (id~="home" or UnitFactionGroup("player")=="Alliance")
 end
 if id=="ride" then return IsMounted and UnitLevel("player")>=20 end
 if id=="swim" then return IsSwimming end
 if id=="indoors" then return IsIndoors end
 if id=="stars" or id=="morning" then return IsOutdoors and GetGameTime end
 return true
end
local function named(id,z,s)
 local name=" "..(s.." "..z):lower():gsub("[^a-z]+"," ").." "
 for _,word in ipairs(landmarks[id]) do
  if name:find(" "..word.." ",1,true) or ((word=="shire" or word=="wood" or word=="bridge" or word=="ridge" or word=="hold" or word=="farm" or word=="hill") and name:find("%a"..word.." ")) then return true end
 end
 return false
end
local function offer()
 local options={}
 for id in pairs(wishes) do
  if eligible(id) and id~=D.lastOffered and id~=D.lastWish and not D.drawn[id] then
   options[#options+1]=id
  end
 end
 return options
end
local names={
 lake={"Our little lake","The looking glass"},sea={"Our far shore","The edge of everything"},
 hill={"Our little hill","The windy step"},woods={"Our green room","The quiet trees"},
 cave={"The hollow","The long dark"},road={"Our little corner","The long way home"},
 town={"Our resting place","A second home"},fear={"That dreadful place","The place I held my breath"}
}
local voices={
 {"I hope you don't mind if I walk a little slowly.","I wonder what you see when you look at me.","I'm still learning which way you like to go.","I think I like travelling with you."},
 {"I knew we'd get sidetracked. I rather hoped we would.","I don't mind getting lost with you.","We've found some lovely places by accident.","I'm getting used to the sound of our steps."},
 {"I can tell when you're in no hurry. Those are my favourite days.","I'm glad you let me be a little afraid sometimes.","I used to think we had to get somewhere.","You know, I quite like our life."},
 {"We've always taken our time, haven't we?","I wish I could keep a little of today for later.","There are roads I know by the way you turn.","I don't need to know where we're going anymore."},
 {"I remember so little of the first day. I wish I'd paid attention.","How many evenings have we spent like this?","After all these years, I still like setting out with you.","If I could keep one thing, it would be an ordinary day like this."}
}
local will={"I think I'll choose the long way today.","I know we're meant to be going somewhere. I'd quite like to wander.","I don't feel particularly brave today. I'm coming anyway.","I think we've earned a slow walk.","I'd rather see what's around the next bend first.","Actually… I quite like getting lost."}
local rare={"I wonder how many more sunsets we'll see together.","If I forget the roads someday, I hope I remember the walks.","Of all the lives I might have had, I'm glad I got this little one.","The world is so old. And here we are, sharing a tiny bit of it."}
local heart={
 close={"My hands are still shaking.","I had to remind myself to breathe.","That was close. Let me stand here a moment.","I wasn't ready to leave this world.","For a moment I couldn't hear anything but my heart."},
 dead={"I can feel the ground under my feet again.","Oh… I can breathe.","I'd forgotten how warm it feels to be alive.","I'm here. Give me a moment."},
 returnTo={"This is where I died. I remember now.","I know this place. I didn't make it home that time.","My feet remember where I fell."}
}
local function pick(pool)
 for pass=1,2 do
  local start=rand(#pool)
  for j=0,#pool-1 do
   local line=pool[1+(start+j-1)%#pool]
   local ok=true
   for i=1,pass==1 and #D.recent or 1 do if D.recent[i]==line then ok=false break end end
   if ok then return line end
  end
 end
 return pool[1]
end
function A.remember(line)
 table.insert(D.recent,1,line)
 if #D.recent>30 then table.remove(D.recent) end
end
local function stage()
 local h=D.played/3600
 return h>=500 and 5 or h>=300 and 4 or h>=100 and 3 or h>=30 and 2 or 1
end
local function here()
 local z,s,k=place()
 local kind=terrain(z,s)
 local town=A.inTown()
 return z,s,k,kind,town
end
local still,stay,prev,calm,elapsed=0,0,nil,0,0
local company={
 "I like it when we do nothing.","It's peaceful here.","Sometimes I forget how big this world is.",
 "Just the two of us again.","I like knowing you're here without having to say anything.",
 "I think this is my favourite part of the walk.","We could stay like this a little longer.",
 "I'm glad you stopped here.","I was quite happy just then.","I wonder what you're thinking about.",
 "You don't have to entertain me, you know.","It's a comfortable sort of quiet, isn't it?"
}
local companyAt,companyDone
local walking,night,arrived,linger=0,0,nil,0
local function matches(id,z,s,kind)
 if landmarks[id] then return named(id,z,s) end
 if id=="swim" then return IsSwimming and IsSwimming() end
 if id=="indoors" then return IsIndoors and IsIndoors() end
 if id=="ride" then return IsMounted and IsMounted() and GetUnitSpeed("player")>0 end
 if id=="walk" then return walking>=30 end
 if id=="stars" then return night>=30 end
 if id=="morning" then
  local h=GetGameTime()
  return h>=6 and h<12 and IsOutdoors and IsOutdoors()
 end
 if id=="new" or id=="back" then return arrived==id end
 if id=="linger" then return linger>=300 end
 if id=="animal" then return UnitExists("target") and not UnitIsDeadOrGhost("target") and UnitCreatureType("target")=="Critter" end
 if id=="snow" then return z=="Winterspring" or z=="Dun Morogh" or z=="The Storm Peaks" end
 if id=="home" then return z=="Elwynn Forest" end
 if id=="inn" then return IsResting() end
 if id=="sit" then return still>=60 end
 return id=="sea" and kind=="sea" and s~="Lakeshire" and z~="Loch Modan" and z~="Redridge Mountains"
end
local function reset()
 walking,night,arrived,linger=0,0,nil,0
 still,stay,prev,calm=0,0,nil,0
end
local function tick(dt)
 if not D then return end
 D.played=D.played+dt
 elapsed=elapsed+dt
 if elapsed<.5 then return end
 dt=math.min(elapsed,2) elapsed=0
 if not A.activeLife() or excluded() then reset() D.heart=nil return end
 if A.reading or A.unsafe() or A.cinema or UnitIsAFK("player") then
  calm,still,walking,night,linger=0,0,0,0,0
  return
 end
 local z,s,k,kind,town=here()
 if z=="" then return end
 if k~=prev then
  walking,night,linger=0,0,0
  arrived=nil
  if D.wish=="new" or D.wish=="back" then
   if D.wishPlace~=k then
    arrived=D.places[k] and "back" or "new"
    D.wishPlace=k
    D.wishArrival=arrived
   else arrived=D.wishArrival end
  end
  stay,still,prev=0,0,k
  if D.last~=k or not D.places[k] then
   D.last=k
   local p=D.places[k] or {}
   D.places[k]=p
   if not p.visit or time()-p.visit>=600 then
    p.visits=(p.visits or 0)+1
    p.visit=time()
    p.returned=p.death and time()-p.death>600 or nil
    p.say=p.name and true or nil
   end
  end
 end
 local p=D.places[k]
 if D.ending and D.ending.key~=k then D.ending=nil end
 stay,calm=stay+dt,calm+dt
 still=GetUnitSpeed("player")==0 and still+dt or 0
 if still==0 then companyAt,companyDone=nil,nil
 elseif not companyAt then companyAt=rand(360,540) end
 if A.enabled("wishes") then
  if D.wish=="linger" then linger=linger+dt
  elseif D.wish=="walk" then
   local v=GetUnitSpeed("player")
   walking=v>0 and v<=3.5 and not IsMounted() and not IsSwimming() and walking+dt or 0
  elseif D.wish=="stars" then
   local h=GetGameTime()
   night=(h>=20 or h<5) and still>0 and IsOutdoors() and night+dt or 0
  end
 end
 -- Run personal cooldowns at half speed, including pending saved waits.
 -- Movement, wish objectives, visits and total playtime use real seconds.
 local thoughtStep=dt*.5
 D.clock=D.clock+thoughtStep
 local t=D.clock
 local love=A.enabled("love") and D.affection
 if love then
  love.clock=love.clock+dt -- farewell timing
  love.confideClock=love.confideClock+thoughtStep
 end
 if D.heart and time()-D.heart.when>900 then D.heart=nil end
 if calm<5 or not A.ready() then return end
 local function say(line)
  A.speak(line)
 end
 if A.enabled("heart") and D.heart then
  say(pick(heart[D.heart.kind]))
  D.heart=nil
  return
 end
 local id=A.enabled("wishes") and D.wish
 if id and stay>=6 and matches(id,z,s,kind) then
  say(pick(wishes[id][2]))
  A.note("wish",id)
  D.done[id]=(D.done[id] or 0)+1
  D.lastWish=id
  D.ending={id=id,key=k}
  D.wish=nil
  walking,night,arrived,linger=0,0,nil,0
  D.want=t+rand(3600,10800)
 elseif A.enabled("heart") and p.returned and stay>8 then
  say(pick(heart.returnTo)) p.returned=nil
 elseif love and love.confideClock>=love.rareAt then
  local line,commit=A.confide(love)
  A.speak(line,function()
   commit()
   D.voice=D.clock+rand(1800,3600)
   D.rare=math.max(D.rare,D.clock+1800)
  end)
 elseif A.enabled("voice") and companyAt and still>=companyAt and not companyDone then
  companyDone=true
  A.note("silence",s~="" and s or z)
  if t>=(D.companyNext or 0) and rand(100)<=45 then
   say(pick(company))
   D.companyNext=t+1800
  end
 elseif A.enabled("voice") and t>=D.rare then
  say(pick(rare)) D.rare=t+rand(72000,180000)
 elseif A.enabled("wishes") and not id and t>=D.want then
  local options=offer()
  local pool={}
  for pass=1,2 do
   for _,w in ipairs(options) do
    if not matches(w,z,s,kind) then pool[#pool+1]=w end
   end
   if #pool>0 then break end
   D.drawn={} options=offer()
  end
  if #pool>0 then
   id=pool[rand(#pool)]
   D.wish=id D.recalled=nil D.hinted=nil
   D.drawn[id]=true D.lastOffered=id
   D.wishPlace=k D.wishArrival=nil D.ending=nil
   walking,night,arrived,linger=0,0,nil,0
   say(pick(wishes[id][1]))
   if id=="sit" then still=0 end
  else D.want=t+30 end
 elseif A.enabled("names") and stay>=25 and s~="" and not p.name and (p.visits or 0)>=3 and t>=D.nameAt then
  local pool=names[p.death and "fear" or town and "town" or kind]
  local taken={}
  for _,other in pairs(D.places) do if other.name then taken[other.name]=true end end
  local free={}
  for _,n in ipairs(pool) do if not taken[n] then free[#free+1]=n end end
  p.name=#free>0 and pick(free) or "Our "..s
  say("I think I'll call this place ‘"..p.name.."’. Just between us.")
  D.nameAt=t+3600
 elseif A.enabled("names") and p.say and stay>=8 and t>=D.nameAt then
  say(p.name.."… "..pick({"Here we are again.","I'd know it anywhere.","It still suits the place."}))
  p.say=nil D.nameAt=t+1800
 elseif (love or A.enabled("voice")) and t>=D.voice then
  local level=stage()
  local line
  if love and (not A.enabled("voice") or love.turn<=1) then
   local text,commit=A.loveLine(love,level)
   A.speak(text,function()
    commit()
    D.voice=D.clock+rand(1800,3600)
   end)
   return
  end
  if love then love.turn=love.turn-1 end
  if rand(10)<=level+1 then
   if still>15 then line=pick({"I'd rather stay a little longer.","I was just getting comfortable.","Let's be lazy a little longer."})
   elseif kind=="cave" then line=pick({"I have my doubts about this place.","I'd quite like to see the sky again."})
   else line=pick(will) end
  else line=pick(voices[level]) end
  say(line) D.voice=t+rand(1800,3600)
 end
end
-- Commit a greeting or farewell only after it has become readable.
function A.story(intro)
 if not A.activeLife() then return end
 local z,s,k,kind,town=here()
 local p=D.places[k]
 local ending=A.enabled("wishes") and D.ending
 if not intro and ending and ending.key==k and (wishes[ending.id][5] or matches(ending.id,z,s,kind)) then
  return wishes[ending.id][4],function() D.ending=nil end
 end
 if A.enabled("wishes") and D.wish and intro and not D.recalled then
  return wishes[D.wish][3],function() D.recalled=true end
 end
 if A.enabled("wishes") and D.wish and not intro and not D.hinted and rand(2)==1 then
  local tomorrow={sea="Perhaps we'll see the sea tomorrow.",snow="I wonder if there's snow where we're going.",home="I think I'll dream of Elwynn tonight.",inn="I hope we find a warm bed next time.",sit="Perhaps tomorrow we'll have time to sit a while."}
  return wishes[D.wish][5] or tomorrow[D.wish],function() D.hinted=true end
 end
 if not intro and A.enabled("love") then
  local line,commit=A.loveFarewell(D.affection)
  if line then return line,commit,true end
 end
 if A.enabled("names") and p and p.name and rand(2)==1 then
  return p.name..(intro and "… I was hoping we'd wake up here." or "… Let's sleep here tonight.")
 end
 if not A.enabled("voice") or intro or rand(4)==1 then return end
 if IsResting() then return pick({"A roof, a little warmth… I'll sleep well here.","I think I'll leave my boots by the door.","It's lovely to have somewhere to put my head.","I might sleep late tomorrow."}) end
 if kind=="lake" or kind=="sea" then return pick({"I like the sound of water at night.","I'll listen to the water until I fall asleep.","This is a lovely place to spend the night."}) end
 if kind=="woods" then return pick({"I'll find a place beneath the branches.","I wonder which bird will wake me first.","I like the way the trees close around us here."}) end
 if kind=="cave" then return pick({"I think I'll sleep with one eye open.","I'll stay close to the entrance tonight."}) end
 if town then return pick({"It's nice to hear other footsteps before sleep.","I think I'll be quite comfortable here."}) end
end
local driver=CreateFrame("Frame")
local low=false
for _,event in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","TIME_PLAYED_MSG","UNIT_HEALTH","PLAYER_DEAD","PLAYER_REGEN_ENABLED","PLAYER_REGEN_DISABLED","PLAYER_LOGOUT","PARTY_MEMBERS_CHANGED","RAID_ROSTER_UPDATE"}) do driver:RegisterEvent(event) end
driver:SetScript("OnEvent",function(_,event,arg)
 if event=="PLAYER_LOGIN" then
  local defaults={drawn={},clock=0,played=0,places={},done={},recent={},want=rand(3600,10800),voice=rand(1800,3600),rare=rand(72000,180000),nameAt=0}
  if type(LittleLifeDB)~="table" then LittleLifeDB={} end
  D=LittleLifeDB
  for key,value in pairs(defaults) do
   if type(D[key])~=type(value) then D[key]=value end
  end
  if type(D.switches)~="table" then D.switches={} end
  if type(D.modules)~="table" then
   D.modules={exploration=true,personality=D.life~=false,
    affection=D.life~=false and D.love~=false,diary=D.life~=false and D.switches.diary~=false}
  end
  if D.wish and not wishes[D.wish] then D.wish=nil end
  if D.wish then D.drawn[D.wish]=true end
  if D.ending and not wishes[D.ending.id] then D.ending=nil end
  A.initLove(D)
  if not D.synced and RequestTimePlayed then RequestTimePlayed() end
  return
 end
 if not D then return end
 if event=="TIME_PLAYED_MSG" then
  if tonumber(arg) then D.played=math.max(D.played,tonumber(arg)) D.synced=true end
  return
 end
 if event=="PLAYER_LOGOUT" then D.heart=nil D.ending=nil return end
 if event=="UNIT_HEALTH" and arg~="player" then return end
 if event=="PLAYER_ENTERING_WORLD" then reset() low=false end
 if not A.enabled("heart") or not A.enabled("life") or excluded() then low=false D.heart=nil return end
 if event=="PLAYER_REGEN_DISABLED" then calm=0 low=false
 elseif event=="UNIT_HEALTH" and UnitAffectingCombat("player") then
  local hp=UnitHealth("player")
  if hp>0 and hp<=UnitHealthMax("player")*.1 then low=true end
 elseif event=="PLAYER_DEAD" then
  low=false
  D.heart={kind="dead",when=time()}
  A.note("death",GetRealZoneText())
  D.deaths=(D.deaths or 0)+1
  local z,s,k=place()
  if z~="" then
   local p=D.places[k] or {}
   D.places[k]=p p.death=time() p.returned=nil
  end
 elseif event=="PLAYER_REGEN_ENABLED" then
  calm=0
  if low and not UnitIsDeadOrGhost("player") then
   A.note("close",GetRealZoneText())
   D.close=(D.close or 0)+1
   if D.clock>=(D.closeAt or 0) and not D.heart then
    D.heart={kind="close",when=time()} D.closeAt=D.clock+1200
   end
  end
  low=false
 end
end)
driver:SetScript("OnUpdate",function(_,dt) tick(dt) end)
local main={
 {"exploration","Exploration","Directional thoughts, discoveries and ghost compass"},
 {"personality","Personality","Wishes, memories, compassion and greetings"},
 {"affection","Affection","Platonic affection and special farewells"},
 {"diary","Diary","Weekly pages and saved memories"}
}
local switches={
 {"compass","Navigation","Thought guidance and compass"},{"hints","Hints","Map in words (default R)"},
 {"area","Area names","Alt+R with compass, map name"},{"discovery","Discovery","Remember discoveries"},
 {"wishes","Little Wishes","Wishes and reminders"},{"heart","Mortal Heart","Close calls and death sites"},
 {"names","Private Names","Nicknames for familiar places"},{"voice","Reflections","Includes Quiet Company"},
 {"seasons","Passing Seasons","Calendar reflections"},{"compassion","Compassion","Tender thoughts"},
 {"goodbye","Scenes","Greeting and farewell effects"},{"greeting","Greeting","Login scene"},
 {"farewell","Farewell","Logout scene"}
}
local valid,boxes={},{}
for _,rows in ipairs({main,switches}) do for _,row in ipairs(rows) do valid[row[1]]=true end end
valid.life=true valid.love=true
local panel,details
local function sync()
 for k,box in pairs(boxes) do box:SetChecked(A.option(k)) end
end
local function set(k,on)
 if k=="life" then k="personality" elseif k=="love" then k="affection" end
 if D.modules[k]~=nil then
  D.modules[k]=on
  if k=="personality" and on then D.life=true end
  if k=="affection" and on then D.love=true end
  if k=="diary" then D.switches.diary=on end
 elseif k=="compass" or k=="goodbye" then D[k]=on else D.switches[k]=on end
 if k=="exploration" or k=="compass" or k=="area" or k=="hints" then A.rebind() end
 if k=="personality" or k=="heart" then D.heart=nil low=false end
 if not on and A.clearLine then A.clearLine() end
 sync()
end
local function menu()
 if panel then
  if panel:IsShown() then panel:Hide() else sync() panel:Show() end
  return
 end
 panel=CreateFrame("Frame","WhisperingAvatarSettings",UIParent)
 panel:SetFrameStrata("DIALOG")
 panel:SetSize(490,290)
 panel:SetPoint("CENTER")
 panel:EnableMouse(true)
 panel:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=14})
 panel:SetBackdropColor(.045,.06,.08,.98)
 table.insert(UISpecialFrames,"WhisperingAvatarSettings")
 local close=CreateFrame("Button",nil,panel,"UIPanelCloseButton")
 close:SetPoint("TOPRIGHT",-3,-3)
 local function label(parent,text,x,y,font)
  local t=parent:CreateFontString(nil,"OVERLAY",font)
  t:SetPoint("TOPLEFT",x,y) t:SetText(text)
 end
 label(panel,"Whispering Avatar",21,-19,"GameFontNormalLarge")
 label(panel,"Four independent modules for this character",21,-45,"GameFontHighlightSmall")
 local function check(parent,row,x,y)
  local k=row[1]
  local b=CreateFrame("CheckButton","WhisperingAvatarOption_"..k,parent,"UICheckButtonTemplate")
  boxes[k]=b
  b:SetPoint("TOPLEFT",x,y)
  _G[b:GetName().."Text"]:SetText(row[2])
  b.tooltipText=row[3]
  b:SetScript("OnClick",function(self) set(k,self:GetChecked() and true or false) end)
 end
 for i,row in ipairs(main) do check(panel,row,20,-65-(i-1)*36) end
 details=CreateFrame("Frame",nil,panel)
 details:SetPoint("TOPLEFT",0,-270)
 details:SetSize(490,300)
 details:Hide()
 label(details,"Feature choices pause with their main module.",21,-5,"GameFontHighlightSmall")
 for i,row in ipairs(switches) do
  check(details,row,20+math.floor((i-1)/7)*235,-30-((i-1)%7)*32)
 end
 local expand=CreateFrame("Button",nil,panel,"UIPanelButtonTemplate")
 expand:SetSize(170,24) expand:SetPoint("TOPLEFT",22,-224)
 expand:SetText("Advanced Settings")
 expand:SetScript("OnClick",function()
  if details:IsShown() then details:Hide() panel:SetHeight(290)
  else details:Show() panel:SetHeight(570) end
 end)
 label(panel,"Memories are kept when a module is off.",21,-256,"GameFontHighlightSmall")
 sync()
end
SLASH_WHISPERINGAVATAR1="/whisperingavatar"
SlashCmdList.WHISPERINGAVATAR=function(msg)
 local key,value=msg:lower():match("^%s*(%a+)%s*(%a*)")
 if key=="wish" and D then
  if value=="pass" and D.wish then
   D.wish=nil D.want=D.clock+rand(3600,10800)
   walking,night,arrived,linger=0,0,nil,0
   print("Wish set aside.") return
  end
  print(D.wish and wishes[D.wish][3] or "No little wish just now.") return
 end
 if key=="photo" then return A.photo(value) end
 if not key or key=="menu" then menu() return end
 if key=="help" then
  print("Whispering Avatar - /whisperingavatar opens settings. Add a module name and on or off.")
  print("/whisperingavatar wish recalls a wish. Add pass to set it aside.")
  print("Modules - exploration, personality, affection, diary")
  print("/diary opens the journal. Use /diary preview for a sample.")
  print("Previews - /whisperingavatar test or /whisperingavatar love test")
  print("/whisperingavatar photo lists screenshot commands.")
  A.navigationHelp()
  return
 end
 if not valid[key] and key~="test" then return A.navigationCommand(msg) end
 if valid[key] and (value=="on" or value=="off") then
  set(key,value=="on")
  print("Whispering Avatar - "..key.." "..value) return
 elseif (key=="love" or key=="affection") and value=="test" then
  if A.enabled("love") and A.ready(true) and not UnitIsAFK("player") then
   A.speak(A.previewLove(stage()))
  else print("A Quiet Love is quiet right now.") end
  return
 elseif key=="test" then
  if A.ready(true) and A.enabled("life") then A.speak("Just the two of us again.") else print("Whispering Avatar is quiet right now.") end
  return
 end
 print("Use /whisperingavatar "..key.." on or /whisperingavatar "..key.." off")
end

A.photoLife={wishes=wishes,names=names,here=here,voices=voices,company=company,will=will,rare=rare}
