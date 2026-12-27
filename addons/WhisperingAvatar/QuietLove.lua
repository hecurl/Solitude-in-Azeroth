local _,A=...
-- Keep 5.1 IDs stable for existing characters.
local thoughts={
 "I hope something good happens to you today.",
 "I wonder what the sky looks like in your world.",
 "I like sharing the silence with you.",
 "You make ordinary days rather lovely.",
 "I hope you feel as comfortable with me as I do with you.",
 "I wonder if you're looking at the same stars.",
 "There are so many things about your life I'll never know.",
 "Even doing nothing becomes a little precious.",
 "I wish I could do something for you, too.",
 "You deserve a little peace, you know.",
 "I like the person I am when we're together.",
 "I think I've grown terribly fond of you.",
 "Please be as kind to yourself as you are to me.",
 "Sometimes I wish I could show you the world through my eyes.",
 "How curious that two lives so different should cross.",
 "We don't have to speak to understand each other anymore.",
 "Knowing you're here is enough.",
 "I wish I could visit your world, just once.",
 "I'm glad our lives happened to overlap.",
 "Perhaps somewhere beyond my sky, you're having a quiet evening.",
 "Nothing lasts forever. Perhaps that's why today matters.",
 "Someday, this little journey of ours will be a memory.",
 "If we should ever part, I hope you remember the happy days.",
 "Wherever life takes you, I hope you find happiness.",
 "Even a little life can hold a great deal of love.",
 "I wonder what you call the hour when the sky turns that colour.",
 "If I packed us lunch, would you mind bread and apples?",
 "I like that we can change our minds halfway down a road.",
 "You know, I was a little shy about having company.",
 "I'd like to learn the names of the birds where you live.",
 "I hope there's a good book waiting for you somewhere.",
 "It's easy to be quiet around you. I like that.",
 "I saved you the half of the apple without the bruise.",
 "If you ever need a hand with a crooked seam, I'm quite good at those.",
 "I wonder which of us would be worse at reading a map.",
 "I hope someone makes you laugh today. Even a little.",
 "Do you have a favourite tree? I think I'd like to see it.",
 "I'd gladly walk a mile out of our way to show you a rabbit.",
 "I keep thinking of little things to tell you.",
 "I've decided you're good company. Even when we're lost.",
 "I could teach you a little healing. We'd start with blisters.",
 "I think we'd both stop for a beetle trying to cross the road.",
 "I like imagining what you'd put in the margins of my books.",
 "Sometimes I save a funny thought until we're somewhere quiet.",
 "I hope you have a chair that fits you as well as these boots fit me.",
 "I think I'd recognise your way of getting lost anywhere.",
 "If I had two good blankets, I'd let you pick first.",
 "There's something kind about the pace we keep.",
 "I would be very happy to spend a rainy day mending things with you.",
 "You make it easy to admit when I'm a little frightened.",
 "I wonder what small thing made you happy this morning.",
 "I hope you get the sunny seat by the window once in a while.",
 "If we had a garden, I'd like a little crooked path through it.",
 "I can imagine us laughing at the same bit of a story.",
 "A friend who knows when to sit quietly is a rare find.",
 "When something lovely catches my eye, I want you to see it too.",
 "I've grown quite fond of our habit of taking the wrong road.",
 "I wish I could put a little of my healing into your hands for later.",
 "You're one of the few people I'd trust to cut my hair. Just the ends.",
 "I like being your friend on the dull days especially.",
 "Sometimes I think of your world as the far shore of a lake.",
 "If you lose your place in the story, I'll go back a page with you.",
 "I'd gladly sit beside you while you tried to find the words.",
 "I hope the kindness you give away finds its way back to you.",
 "You know how a well-worn sleeve fits just right? Our silences feel like that.",
 "I used to practise what I'd say to you. I hardly ever do now.",
 "I wish I could leave a warm cup on your desk.",
 "You'd be surprised how often I think, oh, you'd like this.",
 "I'd rather share a poor joke with you than keep a clever one to myself.",
 "A little of my courage comes from knowing who's walking with me.",
 "Some of my happiest memories are of places where nothing happened.",
 "I think we've worn a little path between our worlds.",
 "If I wrote our story, I'd keep all the long walks in.",
 "There are things I only remember because I once wanted to tell you.",
 "I hope you have friends who know how you take your tea.",
 "I used to wonder where we'd end up. Now I wonder what we'll notice.",
 "Perhaps you have a place you think of as ours, too.",
 "I'd know that little pause before we turn back anywhere.",
 "You let me be a very ordinary priest. I'm grateful for that.",
 "Sometimes I wish I could mend a difficult day as easily as a sleeve.",
 "I think of all the little creatures we've passed. I hope some grew old.",
 "The thought of you growing happy in your own world makes me smile.",
 "A great deal of our friendship seems to have happened between towns.",
 "You know the way I go quiet when I'm happy by now.",
 "I could spend an evening remembering all the roads we didn't take.",
 "I used to count the miles. Now I remember who was there.",
 "If I grow forgetful, I hope the funny bits stay.",
 "I think the younger me would be relieved to see us still wandering.",
 "Of all our adventures, I find myself missing the uneventful ones.",
 "I've known you through so many pairs of boots.",
 "I hope some small kindness of mine has travelled home with you.",
 "Even now, you can surprise me with a turn in the road.",
 "I wonder which little day will come back to us when we're old.",
 "What a comfort it is to have a friend who remembers the beginning.",
 "Time has softened the frightening parts. The laughter is still clear.",
 "I think I'll always leave room in my stories for your side of things.",
 "There are years of little jokes tucked inside our silences.",
 "If I could keep a sound, it might be two sets of footsteps falling into time.",
 "I like to think we'll both grow kinder as we grow older.",
 "How lucky I was to meet you while there was still so much road ahead.",
}
local confessions={
 "I think this is what it means to love someone.",
 "I've never quite found the words for what you mean to me.",
 "Of all the things I've discovered in this world, I'm most grateful for you.",
 "I have nothing to give you except these little moments.",
 "I love you. In my own small, ordinary way.",
 "I love you, my friend. It feels good to say it plainly.",
 "When I say a little prayer for the people I love, you're in it.",
 "I think I first understood friendship when we stopped to do nothing.",
 "I wish you could see how gently I think of you.",
 "Somewhere along the way, your happiness became very dear to me.",
 "If I could send one blessing across the sky, I'd send it to you.",
 "I love the little life we share, and the one you have beyond it.",
 "I've been meaning to tell you how much your friendship has meant to me.",
 "I know so little of your world, yet I care so much about how your day went.",
 "I think of you as family sometimes. The sort we get to choose.",
 "You once gave a little priest a whole afternoon. That still means something to me.",
 "Of all the words I know, I think 'friend' comes closest.",
 "I love you in the way that makes me want good things to happen to you.",
 "One day I realised I was carrying a little of your kindness into every room.",
 "I think being your friend has made me gentler with myself.",
}
local farewells={
 "I wish you a beautiful life, even on the days that don't include me.",
 "Sleep well, my friend. I hope tomorrow is kind to you.",
 "Take the good part of today with you. I'll keep a little here.",
 "I hope you find a quiet hour for that book of yours.",
 "If the sky is clear where you are, have a look for me.",
 "May the next thing you hear be a voice you're glad to hear.",
 "I'll say a small prayer for your journey home.",
 "Go enjoy your evening. I have a very good memory to fall asleep with.",
 "I hope there's something warm waiting for you on the other side.",
 "Goodnight. I'm glad we got to be ordinary together today.",
 "If tomorrow takes you somewhere lovely, I hope you have time to linger.",
 "I wish I could fold up a bit of this peace and put it in your pocket.",
 "Wherever you wake tomorrow, may the light come in gently.",
 "Thank you for the walk. My feet are tired in the nicest way.",
 "Rest those eyes, dear friend. I'll look after the view.",
 "I hope your dreams have a little room for nonsense.",
 "May your road be easy for a while. You've earned a little ease.",
 "I'll be thinking of that last little stretch of road. Goodnight.",
 "Take good care of the person who takes such good care of me.",
 "It was lovely to have your company. Now go and have a lovely day of your own.",
}
local function delay() return math.random(108000,360000) end
local function unlocked(i,level)
 if not level then return true end
 if i<=25 then return i<=5*level end
 return i<=25+15*level
end
-- Only consume the selection when the renderer confirms visibility.
local function choose(pool,seen,level)
 local all,unused={},{}
 for i=1,#pool do
  if unlocked(i,level) then
   all[#all+1]=i
   if not seen[i] then unused[#unused+1]=i end
  end
 end
 local reset=#unused==0
 local candidates=reset and all or unused
 local fresh={}
 for _,i in ipairs(candidates) do
  if i~=seen.last and pool[i]~=LittleLifeDB.recent[1] then fresh[#fresh+1]=i end
 end
 if #fresh>0 then candidates=fresh end
 local id=candidates[math.random(#candidates)]
 return pool[id],function()
  if reset then wipe(seen) end
  seen[id]=true
  seen.last=id
 end
end
function A.initLove(db)
 local s=db.affection or {}
 db.affection=s
 s.clock=s.clock or 0
 s.confideClock=s.confideClock or s.clock
 s.rareAt=s.rareAt or s.confideClock+delay()
 s.byeAt=s.byeAt or 18000
 s.turn=s.turn or math.random(1,3)
 s.seen=s.seen or {}
 s.rareSeen=s.rareSeen or {}
 s.byeSeen=s.byeSeen or {}
end
function A.loveLine(s,level)
 local line,commit=choose(thoughts,s.seen,level)
 return line,function() commit() s.turn=3 end
end
function A.confide(s)
 local line,commit=choose(confessions,s.rareSeen)
 return line,function() commit() s.rareAt=s.confideClock+delay() end
end
function A.loveFarewell(s)
 if s.clock<s.byeAt or math.random(12)~=1 then return end
 local line,commit=choose(farewells,s.byeSeen)
 return line,function() commit() s.byeAt=s.clock+72000 end
end
local previews={}
function A.previewLove(level)
 local line,commit=choose(thoughts,previews,level)
 commit()
 return line
end

A.photoFriendship=thoughts
A.photoFarewell=farewells
