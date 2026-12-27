local _,addon=...
local compass={"north","northeast","east","southeast","south","southwest","west","northwest"}
-- Relative directions run clockwise from straight ahead.
local near={
 {"Just ahead... I should look around.","A little farther along, I think.","What's that up ahead?","I'm close. A few more steps forward.","I should keep my eyes on what's just ahead."},
 {"Just ahead, a little to my right...","A little to the right as I go on, I think.","What's over there, just ahead on my right?","I should look ahead and a touch to the right.","If I bear right a little, I might find it."},
 {"Something close by, on my right...","What's just off to my right?","I should take a closer look to my right.","Just to my right. How did I miss it?","A few steps to my right, perhaps."},
 {"Just behind me, on my right...","Did I pass something on my right?","A little way back, to my right, I think.","Perhaps I should look over my right shoulder.","I should turn back and have a look to my right."},
 {"Just behind me, I think.","Did I walk right past it?","I should go back a few steps.","Something's close behind me...","Perhaps I should turn around and look again."},
 {"Just behind me, on my left...","Did I pass something on my left?","A little way back, to my left, I think.","Perhaps I should look over my left shoulder.","I should turn back and have a look to my left."},
 {"Something close by, on my left...","What's just off to my left?","I should take a closer look to my left.","Just to my left. How did I miss it?","A few steps to my left, perhaps."},
 {"Just ahead, a little to my left...","A little to the left as I go on, I think.","What's over there, just ahead on my left?","I should look ahead and a touch to the left.","If I bear left a little, I might find it."}
}
local onward={
 {"I wonder what awaits me up ahead.","I'll keep going straight for a while.","Something draws me onward.","What might I find if I keep going this way?","I have a good feeling about the way ahead."},
 {"I wonder what lies ahead on my right.","Perhaps I'll bear right for a while.","A little to the right of where I'm headed...","I'll keep going, but veer a little to the right.","Ahead and to my right. Something about that way appeals to me."},
 {"I wonder what lies off to my right.","What if I turned right here?","I feel like wandering to my right.","I'll turn right and see where that takes me.","Perhaps there's more to see out to my right."},
 {"What was back there on my right?","I could double back and head to my right.","I wonder what lies behind me and to my right.","Something draws me back toward my right.","Back and to the right... why do I keep thinking of it?"},
 {"Perhaps I should turn back for a while.","I keep glancing over my shoulder...","I wonder what I've left behind me.","There's still a reason to turn back, I think.","What if I went the other way for a while?"},
 {"What was back there on my left?","I could double back and head to my left.","I wonder what lies behind me and to my left.","Something draws me back toward my left.","Back and to the left... why do I keep thinking of it?"},
 {"I wonder what lies off to my left.","What if I turned left here?","I feel like wandering to my left.","I'll turn left and see where that takes me.","Perhaps there's more to see out to my left."},
 {"I wonder what lies ahead on my left.","Perhaps I'll bear left for a while.","A little to the left of where I'm headed...","I'll keep going, but veer a little to the left.","Ahead and to my left. I feel drawn that way."}
}
local far={
 "Perhaps I should venture farther %s.",
 "I've been meaning to wander %s for a while.",
 "I wonder what I might find to the %s.",
 "There's still something to see off to the %s.",
 "What if I turned %s and kept walking?",
 "I could spend a quiet hour wandering %s.",
 "The %s is calling to me today.",
 "I think I'll try my luck to the %s.",
 "Something draws my thoughts to the %s.",
 "I wonder how far I'd get if I set off %s now."
}
local distant={
 "I wonder what awaits me far to the %s.",
 "It's a long way %s. I have time.",
 "Perhaps it's time for a long walk to the %s.",
 "What lies out there, far off to the %s?",
 "I could follow the horizon %s for a good long while.",
 "I'd like to see the land far to the %s someday.",
 "That faraway stretch to the %s is still a mystery to me.",
 "I wonder how the light falls on the land far to the %s.",
 "My thoughts keep wandering far to the %s.",
 "A long journey %s... that might be just what I need."
}
local close={
 "It must be somewhere around here.",
 "I should slow down and look around.",
 "There's something here I haven't noticed yet.",
 "Perhaps I need only look a little closer.",
 "I feel I'm almost there.",
 "I wonder what I'm missing here.",
 "A moment here, then. There's no hurry.",
 "I should take a good look around before I leave."
}
local quiet={
 "These lands feel familiar now.",
 "I think I've seen all I came to see here.",
 "Nothing else comes to mind. I could wander awhile.",
 "For once, I have nowhere in particular to go.",
 "I know this place well. It's good to be here.",
 "Perhaps it's time to see what lies beyond these lands."
}

-- Expanded language pools; 1,000 main patterns, 112 without a bearing.
local bearingWords={"ahead","ahead to my right","to my right","behind me to my right",
 "behind me","behind me to my left","to my left","ahead to my left"}
local extraNear={
 "Something nearby, %s. I'll take a look.",
 "There may be something worth noticing %s.",
 "Only a few steps %s, perhaps.",
 "I should look a little more closely %s.",
 "What's tucked away %s?",
 "I'm near it now. Just %s.",
 "Something %s has caught my attention.",
 "Not far. A little %s.",
 "I wonder what I've overlooked %s.",
 "Perhaps I'll find it %s.",
 "I ought to slow down and glance %s.",
 "There's more to notice %s, I think.",
 "Close enough to look. Just %s.",
 "A short way %s. No hurry.",
 "My curiosity is pulling me %s.",
 "Something almost beside me, %s.",
 "I could spare a moment to look %s.",
 "I think it's just %s.",
 "Perhaps a small detour %s.",
 "I'd like a better look %s.",
 "A little more attention %s might help.",
 "Nearby, %s. I shouldn't rush past.",
 "What's waiting just %s?",
 "I have a feeling it's close, %s.",
 "I might find something a little %s.",
 "A few quiet steps %s should do.",
 "I needn't go far. Just %s.",
 "Something %s deserves a second look.",
 "I wonder if I can spot it %s.",
 "I'll keep an eye %s for a moment.",
 "It feels close now, %s.",
 "Perhaps I'm almost there. A little %s.",
 "I'd rather not overlook what's %s.",
 "Something small to investigate %s.",
 "Just %s. I can take my time.",
}
local extraOnward={
 "Perhaps I'll wander %s for a while.",
 "Something %s seems worth a detour.",
 "I wonder what I might find %s.",
 "My next few steps could take me %s.",
 "There's still a reason to look %s.",
 "I feel like exploring %s today.",
 "Perhaps there's more to see %s.",
 "I'll give the way %s a little thought.",
 "A little curiosity points me %s.",
 "I could follow that feeling %s.",
 "What's waiting farther %s, I wonder?",
 "I haven't quite finished looking %s.",
 "Maybe I'll find a quiet place %s.",
 "The way %s is tempting.",
 "I'd like to see a little more %s.",
 "I can afford a detour %s.",
 "There's no hurry. Perhaps %s next.",
 "I wonder where a walk %s would take me.",
 "Something %s keeps coming to mind.",
 "I'll let my curiosity lead me %s.",
 "Perhaps a few more steps %s.",
 "I might try exploring %s a little.",
 "A small adventure %s would do.",
 "I don't need a grand plan. Just a look %s.",
 "I could spend a while wandering %s.",
 "There may be something I've missed %s.",
 "I'd like to know what lies %s.",
 "Perhaps I'll turn my attention %s.",
 "A little farther %s, then.",
 "I think I'll see what turns up %s.",
 "I'm curious about the way %s.",
 "Something draws my attention %s again.",
 "I can take the long way %s.",
 "Maybe %s is worth another look.",
 "I wonder how much more there is %s.",
}
for direction=1,8 do
 for _,pattern in ipairs(extraNear) do near[direction][#near[direction]+1]=string.format(pattern,bearingWords[direction]) end
 for _,pattern in ipairs(extraOnward) do onward[direction][#onward[direction]+1]=string.format(pattern,bearingWords[direction]) end
end
local function append(list,extra)for _,line in ipairs(extra)do list[#list+1]=line end end
append(close,{
 "It's close. I should give myself a moment.",
 "Somewhere nearby, I think.",
 "I might be standing almost beside it.",
 "A careful look should help now.",
 "I needn't wander far from here.",
 "Perhaps I've been looking too quickly.",
 "I'm near enough to slow down.",
 "Something here is worth noticing.",
 "I should take in my surroundings.",
 "Maybe a few small steps will help.",
 "I think this is the right vicinity.",
 "There's more here than I've noticed.",
 "I ought to pause and have a look.",
 "Perhaps it's easier to miss up close.",
 "This feels like a place to linger.",
 "I don't think I have far to go.",
 "A moment to look properly, perhaps.",
 "Somewhere here. I can be patient.",
 "I might need a closer look now.",
 "It's nearly within reach, I think.",
 "I should stop rushing my eyes.",
 "Perhaps I'm closer than I realize.",
 "A little attention to what's around me.",
 "I can search this small corner slowly.",
 "There may be something almost beside me.",
 "This is worth a quiet look around.",
 "I think I've come close enough to explore.",
 "Maybe I've overlooked a small detail.",
 "I should let my eyes settle for a moment.",
 "Nothing calls for a long walk just now.",
 "It's around here somewhere, I think.",
 "Perhaps a pause will help me notice it.",
 "I can take a little care with this place.",
 "A few steps, and another look.",
 "There should be something nearby to find.",
 "I might have been closer a moment ago.",
 "This seems like the right place to look.",
 "I wonder what I've walked past here.",
 "No need to hurry through this bit.",
 "Something nearby still has my curiosity.",
 "I should look before moving on.",
 "Maybe the answer is closer than I think.",
 "A small search around here, then.",
 "I feel as though I'm almost on top of it.",
 "I could stay a moment and look carefully.",
 "There's a reason to keep my eyes open here.",
 "I ought to notice what's close at hand.",
 "This little stretch deserves my attention.",
 "Perhaps I only need to look again.",
 "I think a little patience will do here.",
 "I'm close enough to stop guessing from afar.",
 "A quiet moment to see what's here.",
 "I should explore this spot before leaving.",
 "Something is nearby. I'll take my time.",
 "I wonder what a slower look would reveal.",
 "Not much farther, if any farther at all.",
})
append(quiet,{
 "I know this stretch a little better now.",
 "Nothing new is calling to me here.",
 "I can wander without looking for anything.",
 "Perhaps I'll simply enjoy being here.",
 "There's no particular place I need to find.",
 "These surroundings are becoming familiar.",
 "I have no new destination in mind.",
 "I could stop searching for a while.",
 "A familiar place can still be pleasant.",
 "I think I'll let my curiosity rest.",
 "Nothing else comes to mind just now.",
 "I can take my time with what I already know.",
 "Perhaps this is enough exploring for now.",
 "I don't have to find something every time.",
 "There's no unfinished little journey on my mind.",
 "I could linger without a reason.",
 "I've come to know this place, I think.",
 "No new corner is tugging at me just now.",
 "I can enjoy a familiar view, too.",
 "Perhaps I'll simply walk awhile.",
 "I have nowhere particular in mind.",
 "There's something restful about familiar ground.",
 "I think I've satisfied my curiosity here.",
 "I could take a moment for myself.",
 "Nothing new to seek out at the moment.",
 "I know my way around a little more now.",
 "I can stop wondering where to go next.",
 "Perhaps a quiet rest would suit me.",
 "No particular destination. That's all right.",
 "I don't need another discovery just yet.",
 "This place feels less strange than it once did.",
 "I can let this be an ordinary walk.",
 "I think I've seen what I came looking for.",
 "No new place comes to mind here.",
 "A little time without a destination, perhaps.",
 "I can be content with familiar surroundings.",
 "Nothing is asking for my attention just now.",
 "Perhaps I'll let the next journey wait.",
 "I have time to enjoy what I've already found.",
 "There's no need to make another plan yet.",
 "I could simply stay awhile.",
 "For now, I know enough of this place.",
})
local families={}
local function expand(list,tails)
 local count=#list
 local family={}
 families[list]=family
 for i=1,count do family[i]=i end
 for i=1,count do
  for _,tail in ipairs(tails)do list[#list+1]=list[i].." "..tail family[#list]=i end
 end
end
expand(far,{
 "I can take my time.", "A little curiosity will do.", "The rest can wait.",
 "No need to hurry.", "Perhaps I'll enjoy the walk.", "I wonder where I'll stop.", "One step at a time."
})
expand(distant,{
 "It needn't be today.", "I can pause along the way.", "That's a journey of its own.",
 "I don't have to rush it.", "Perhaps I'll take the long way.", "There will be time to look around.", "I can turn back whenever I like."
})

-- Shuffle each set without repeating a line until the set runs out.
local bags={}
local sharedPool={}
for i=1,8 do sharedPool[near[i]]=near[1] sharedPool[onward[i]]=onward[1] end
local function pick(list)
 local pool=sharedPool[list] or list
 local bag=bags[pool]
 if not bag then bag={} bags[pool]=bag end
 if #bag==0 then
  for i=1,#list do bag[i]=i end
  for i=#bag,2,-1 do
   local j=math.random(i)
   bag[i],bag[j]=bag[j],bag[i]
  end
  if bag[#bag]==bag.last then bag[1],bag[#bag]=bag[#bag],bag[1] end
 end
 local family=families[list]
 if family and #bag>1 and family[bag[#bag]]==bag.lastFamily then
  for i=1,#bag-1 do
   if family[bag[i]]~=bag.lastFamily then bag[i],bag[#bag]=bag[#bag],bag[i] break end
  end
 end
 bag.last=table.remove(bag)
 if family then bag.lastFamily=family[bag.last] end
 return list[bag.last]
end
local function sector(degrees)
 return 1+math.floor(((degrees+22.5)%360)/45)
end
local relative={"straight ahead","ahead to my right","to my right","back to my right",
 "behind me","back to my left","to my left","ahead to my left"}
function addon.thought(yards,width,bearing,facing)
 if not yards then return pick(quiet) end
 if yards<50 then return pick(close) end
 if yards>=width*.25 then
  local text=string.format(pick(yards>=width*.5 and distant or far),compass[sector(bearing)])
  if facing then
   local direction=relative[sector(bearing+math.deg(facing))]
   text=text.." That's "..direction.." from here."
  end
  return text
 end
 if not facing then return "I need a moment to get my bearings." end
 return pick((yards<300 and near or onward)[sector(bearing+math.deg(facing))])
end


local flights={
 "I wonder if I could catch a flight %s.",
 "Perhaps there's a flight master %s.",
 "I should look for a new flight path %s.",
 "A flight master %s would make the journey home easier.",
 "I might find a place to take flight %s.",
 "Maybe I can open up a new route %s.",
 "It might be worth looking for a flight master %s.",
 "I wonder if anyone offers flights %s."
}
local familiar={"I remember a flight master %s.","I could catch a flight %s.","There's a flight path I know %s."}
expand(flights,{
 "It might be useful later.", "Another way home would be nice.", "I could make a small detour.",
 "There is no rush.", "It would be good to remember the way.", "Perhaps I'll have a look.", "A new route might come in handy."
})
expand(familiar,{
 "I could use it when I'm ready.", "A way home, if I need one.", "It's good to have that choice.",
 "There is no need to leave just yet.", "I can keep it in mind.", "Perhaps after a little more wandering.", "I know where to look when the time comes."
})
function addon.flightThought(yards,width,bearing,facing,learned)
 local where
 if yards<50 then where="close by"
 elseif yards>=width*.25 then
  where=(yards>=width*.5 and "far to the " or "to the ")..compass[sector(bearing)]
  if facing then where=where..", "..relative[sector(bearing+math.deg(facing))].." from here" end
 elseif facing then where=relative[sector(bearing+math.deg(facing))]
 else where="to the "..compass[sector(bearing)] end
 return string.format(pick(learned and familiar or flights),where)
end


-- Ambient reflections when there is no eligible exploration destination.
local ambient={
 "I hope whatever lives here has somewhere warm to sleep.",
 "I wonder where the small creatures go when it rains.",
 "Quiet steps. I don't want to frighten anything.",
 "Perhaps I'm passing someone's home without knowing it.",
 "I hope the birds find enough to eat today.",
 "A little shelter can mean everything to a small life.",
 "I wonder how many nests I've walked beneath without noticing.",
 "If something is hiding nearby, it needn't come out for me.",
 "I hope there's clean water for the animals around here.",
 "Somewhere, a small creature may be settling down to rest.",
 "I wonder what this place feels like to a rabbit.",
 "I'd rather leave a frightened creature room to escape.",
 "I hope the old animals have somewhere safe to lie down.",
 "There must be whole little lives I never notice.",
 "I wonder what paths the animals use when no one is watching.",
 "A nest doesn't have to look like much to be someone's whole world.",
 "I hope any young ones nearby are well hidden.",
 "Perhaps a little patience would let something feel safe around me.",
 "I don't need to get closer to enjoy seeing an animal.",
 "I wonder who finds shelter beneath fallen branches.",
 "Even a tiny patch of cover might matter to someone.",
 "I hope I haven't disturbed anyone's meal.",
 "If I meet a small creature, I'll let it choose the distance.",
 "I wonder what a bird remembers of the places it passes.",
 "I hope whatever is resting nearby can keep resting.",
 "A quiet visitor is the sort I'd like to be.",
 "I wonder how many little feet have crossed this ground.",
 "An animal doesn't have to be useful to deserve a peaceful day.",
 "I hope there are places here where nothing needs to be afraid.",
 "Perhaps the best thing I can offer is a little space.",
 "I wonder where tired wings find somewhere to fold.",
 "I hope the creatures here have familiar places to return to.",
 "A little life has its own errands, I suppose.",
 "I could watch from a distance and leave it at that.",
 "I hope I remember to look for small lives before sitting down.",
 "I wonder what smells tell an animal that it's home.",
 "I'd like to pass through without making anyone hide.",
 "I hope there is enough shade for anyone who needs it.",
 "Somewhere beyond my notice, another day is being lived.",
 "I don't have to see a creature to care how it's doing.",
 "I wonder how this place smells after rain.",
 "I could spend a moment noticing the ground beneath my feet.",
 "I wonder what grew here before anyone made a path.",
 "Perhaps there is more to this place than I know how to notice.",
 "I like the thought of roots finding their own slow way.",
 "I wonder what changes here while I'm away.",
 "A little patch of green can be worth stopping for.",
 "If I find a flower, I can leave it where it belongs.",
 "I wonder which parts of this land hold water longest.",
 "There's no need to carry something away to remember it.",
 "I could let the weather be part of the day.",
 "I wonder what this ground will look like in another season.",
 "Perhaps I should listen before I decide it's quiet.",
 "I wonder how much life a fallen leaf can shelter.",
 "I like places that don't seem to be waiting for people.",
 "A stone can stay where it is. I've no need to turn it over.",
 "I wonder how long the oldest roots here have been growing.",
 "I could take a slower look at the little textures around me.",
 "A familiar place still changes a little every day.",
 "I wonder what seeds might be resting in the soil.",
 "I hope any water nearby stays clear and clean.",
 "I don't need to give every part of this place a name.",
 "Perhaps the smallest details are enough for today.",
 "I wonder how the wind finds its way through this country.",
 "I could leave a pretty thing untouched.",
 "Even ground I've crossed before deserves a little care.",
 "I wonder what grows in places my eyes never reach.",
 "I like the idea of things growing without anyone keeping count.",
 "Perhaps I'll notice something different if I stand still.",
 "I wonder how rain changes the sounds of this place.",
 "I hope I leave nothing behind that doesn't belong here.",
 "There is plenty to look at without picking anything up.",
 "I wonder where the first new growth will appear.",
 "I could let this place keep its little mysteries.",
 "The land doesn't need to entertain me.",
 "I wonder what a patient observer would notice here.",
 "I don't have to understand a place to treat it gently.",
 "Perhaps I'll remember a small detail more than a grand view.",
 "I wonder how many seasons have passed over this ground.",
 "It's enough to be allowed a little time here.",
 "I wonder who passed through here before me.",
 "I could sit for a while, if I find a good spot.",
 "There's nothing I need to finish this very moment.",
 "I wonder which parts of today I'll remember.",
 "A little rest doesn't need to be earned.",
 "I can enjoy a place without making it mine.",
 "Perhaps I'll simply be here for a while.",
 "I wonder whether someone once felt at home here.",
 "I have time to notice something ordinary.",
 "I could let my thoughts wander without following them.",
 "Not every quiet moment needs filling.",
 "I wonder what someone else would notice first.",
 "There's no need to make a story out of every day.",
 "I could enjoy a little time without a plan.",
 "Perhaps I'll remember how it felt, more than how it looked.",
 "I don't have to hurry past a place just because I know it.",
 "I wonder what this corner was like long ago.",
 "An ordinary day can be worth keeping.",
 "I could give myself a moment to breathe.",
 "There's comfort in having nowhere urgent to be.",
 "I wonder whether I'll recognize this place next time.",
 "I can leave some questions unanswered.",
 "Perhaps a warm drink when I next stop somewhere suitable.",
 "I could check my sleeves when I have a moment.",
 "There's no audience I need to impress out here.",
 "I wonder what makes a place feel welcoming.",
 "I can be small in a world this large.",
 "Perhaps I'll stay until I feel ready to move.",
 "I don't need a discovery to make this time worthwhile.",
 "A familiar view can still be good company.",
 "I wonder whether I've been paying more attention today.",
 "I could carry the memory and leave everything else.",
 "I have my own company. That can be enough.",
 "Perhaps I've been too quick to call this place ordinary.",
 "I can take care of myself without rushing the day.",
 "I wonder how it would feel to return here after a long absence.",
 "I could make a little room for being curious again.",
 "There is no reward I need from this moment.",
 "Perhaps I can let today be a gentle one.",
 "Here I am. For now, that will do.",
}
-- Solitude, life and death, and powerlessness: 40 reflections each.
-- Four restored lines are from earlier conversation work; see README.
local reflections={
 "I can enjoy the quiet without making anything of it.",
 "Being alone doesn't mean the world is empty.",
 "I like having a little time that belongs to no one else.",
 "There is company in knowing other lives are nearby.",
 "I don't need a conversation to feel part of this place.",
 "Sometimes I miss company. Sometimes I need this space.",
 "I can want a friend and still enjoy this moment alone.",
 "The quiet gives my thoughts room to finish.",
 "I like being somewhere I don't have to explain myself.",
 "My own company feels different on different days.",
 "No one needs a report of how I spent this hour.",
 "I can share a world without sharing every moment.",
 "I don't have to turn solitude into an achievement.",
 "There is no right way to spend a quiet afternoon.",
 "I wonder what I'd notice if I stopped rehearsing conversations.",
 "Some thoughts only finish when no one is waiting for an answer.",
 "I can be quiet without having nothing to say.",
 "I don't need to be seen to have been here.",
 "This little moment can belong just to me.",
 "I can miss someone without needing to leave this place.",
 "Perhaps companionship can be as simple as walking beside someone.",
 "I like the thought of company without demands.",
 "There are days when silence is easier to share than words.",
 "I can let myself enjoy being here.",
 "No one is asking me to become someone else just now.",
 "A quiet life needn't be an empty one.",
 "I wonder how much of myself I hear when I stop hurrying.",
 "I can keep a few thoughts without explaining them.",
 "Some memories need no witness but me.",
 "I like having room to change my mind in private.",
 "I can be alone for a while without deciding anything about forever.",
 "The wish for company can come and go like any other feeling.",
 "I don't have to choose between loving people and needing quiet.",
 "I can let a lonely moment be a moment.",
 "Sometimes I would like someone to notice the same little thing.",
 "Perhaps I'll tell someone about this place one day.",
 "I can leave room for company without waiting for it all day.",
 "There is something comforting about an unclaimed hour.",
 "I don't need to make the quiet look beautiful to anyone.",
 "For a little while, I can simply keep myself company.",
 "Must a life have one purpose to be worth living?",
 "I wonder how many ordinary days make a life feel full.",
 "A life can matter without leaving a monument.",
 "I wish small lives were remembered as carefully as great battles.",
 "I wonder what remains of someone in the people who knew them.",
 "Some names disappear long before the things they built.",
 "I can remember someone without knowing what to say about them.",
 "The living still need ordinary things, even when they are grieving.",
 "I wonder how many stories end without anyone writing them down.",
 "A brief life is still a whole life to the one who lives it.",
 "I hope the dying are met with gentleness.",
 "There are losses that don't become easier to explain.",
 "I can miss someone in the middle of an ordinary day.",
 "I wonder which small kindnesses outlast the people who gave them.",
 "Death doesn't tell me how much a life was worth.",
 "I wish there were time to say every necessary goodbye.",
 "Some goodbyes happen before we know they are goodbyes.",
 "I can be grateful for a life and still grieve its ending.",
 "A memory can be warm and painful at once.",
 "I wonder how many little habits began with someone now gone.",
 "I don't need to turn every loss into a lesson.",
 "Some things are sad without having a reason that helps.",
 "A life needn't be long to deserve care.",
 "I hope someone remembers the creatures whose names no one knew.",
 "I wonder what people remember when they remember me.",
 "The ordinary parts of living are not merely the spaces between events.",
 "There may be no perfect words for an absence.",
 "I can keep a memory without keeping it unchanged.",
 "I wish every frightened life could meet a gentle hand.",
 "No one can tell the length of a life by looking at a day.",
 "I wonder how many meals and mornings are hidden behind an old name.",
 "Someone once had plans they never got to finish.",
 "I can mourn what ended without pretending it was perfect.",
 "Some memories grow quieter without becoming less important.",
 "There is more to a life than its final moment.",
 "I hope I remember to be gentle while there is still time.",
 "A small creature's fear matters, even if no one else sees it.",
 "I don't know what becomes of every story. I can care about this one.",
 "I wonder which ordinary moment I would wish to visit again.",
 "For now, there are living things that still need care.",
 "I can feel small without feeling worthless.",
 "The truth need not take my side.",
 "I can be helpful without fighting for the highest place.",
 "Wanting to help doesn't always tell me how.",
 "Some days, my hands feel too small for what I wish to hold.",
 "I wish caring were enough to change things.",
 "I don't always know what can be done.",
 "There are things I cannot mend by thinking harder.",
 "I can admit that something hurts without knowing how to fix it.",
 "Being unable to help is not the same as not caring.",
 "I don't have an answer for every suffering thing I notice.",
 "Sometimes I can only stay for a moment and bear witness.",
 "I wish I could promise more than I can give.",
 "My limits are real, even when I resent them.",
 "I can do a small thing without pretending it solves the rest.",
 "Some efforts leave no sign I can see.",
 "I don't have to call an unfair thing fair to live beside it.",
 "I can be tired of trying and still care.",
 "There are questions I keep returning to without an answer.",
 "I wish the world were easier on the defenseless.",
 "I can't make every frightened creature feel safe.",
 "I can refuse to add to a hurt I cannot remove.",
 "Sometimes there is no useful thing to say.",
 "I can leave a problem unfinished when I have nothing left to give today.",
 "I don't need to pretend I am stronger than I feel.",
 "It is hard to know that good intentions can fail.",
 "I can acknowledge a failure without making it my whole name.",
 "The size of a task doesn't measure the worth of my attempt.",
 "I wish gentleness had more power here.",
 "I can offer what I have without claiming it is enough.",
 "Some burdens remain even after I understand them.",
 "I don't know whether today's effort will change anything.",
 "I can still choose how I treat the life in front of me.",
 "I wish there were less that needed saving.",
 "Not knowing what to do can be a very quiet kind of pain.",
 "I can be angry at my limits without blaming the ones who need help.",
 "There is no spell I know for making every loss unhappen.",
 "Sometimes I need rest before I can look at the world again.",
 "I cannot carry everything I care about.",
 "A little care is what I have to offer today.",
}
for _,line in ipairs(reflections) do ambient[#ambient+1]=line end
function addon.ambientThought() return pick(ambient) end

addon.photoHints=near
