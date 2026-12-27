-- Instance portal outside return positions: AzerothCore WotLK areatrigger_teleport.
-- Zone projection: WoW build 12340 WorldMapArea. Approximate 2D navigation only.
local _,addon=...
local function add(map,width,points)
 local z=addon.atlas[map] or {width=width}
 addon.atlas[map]=z
 for _,p in ipairs(points) do z[#z+1]=p end
end
add("westfall",3500.0003,{
{38.4042,77.4987,1,dungeon=true,name="The Deadmines",source=119},
})
add("silverpine",4200.0000,{
{44.8029,67.8380,1,dungeon=true,name="Shadowfang Keep",source=194},
})
add("barrens",10133.3340,{
{47.7350,34.8205,1,dungeon=true,name="Wailing Caverns",source=226},
{42.3272,89.9526,1,dungeon=true,name="Razorfen Kraul",source=242},
{50.8151,92.8121,1,dungeon=true,name="Razorfen Downs",source=444},
})
add("ashenvale",5766.6670,{
{16.5454,11.0615,1,dungeon=true,name="Blackfathom Deeps",source=259},
})
add("badlands",2487.5000,{
{35.2347,10.6822,1,dungeon=true,name="Uldaman",source=288},
})
add("dunmorogh",4925.0000,{
{17.7555,39.1750,1,dungeon=true,name="Gnomeregan",source=322},
})
add("swampofsorrows",2293.7500,{
{77.2636,36.2463,1,dungeon=true,name="The Sunken Temple",source=448},
})
add("stormwind",1737.5003,{
{50.4657,66.3882,1,dungeon=true,name="The Stockade",source=503},
})
add("tirisfal",4518.7500,{
{84.8849,30.6583,1,dungeon=true,name="Scarlet Monastery - Graveyard",source=602},
{85.1365,30.9165,1,dungeon=true,name="Scarlet Monastery - Cathedral",source=604},
{85.3188,31.6365,1,dungeon=true,name="Scarlet Monastery - Armory",source=606},
{85.2779,32.0863,1,dungeon=true,name="Scarlet Monastery - Library",source=608},
})
add("tanaris",6900.0000,{
{38.7249,20.0324,1,dungeon=true,name="Zul'Farrak",source=922},
{57.3370,62.8404,1,dungeon=true,name="Caverns Of Time, Black Morass",source=4322},
{55.6025,53.4778,1,dungeon=true,name="Caverns Of Time, Old Hillsbrad Foothills",source=4324},
{61.4242,62.6435,1,dungeon=true,name="The Culling of Stratholme",source=5148},
})
add("searinggorge",2231.2503,{
{40.5823,95.7782,1,dungeon=true,name="Blackrock Spire",source=1470},
{26.9244,72.5802,1,dungeon=true,name="Blackrock Depths",source=1472},
})
add("easternplaguelands",4031.2500,{
{43.7358,17.4403,1,dungeon=true,name="Stratholme",source=2221},
})
add("ogrimmar",1402.6050,{
{52.6149,49.2174,1,dungeon=true,name="Ragefire Chasm",source=2226},
})
add("westernplaguelands",4299.9997,{
{69.0395,72.9634,1,dungeon=true,name="Scholomance",source=2568},
})
add("desolace",4495.8330,{
{30.1920,54.6734,1,dungeon=true,name="Maraudon, The Wicked Grotto [Purple Wing]",source=3126},
{35.9169,64.1497,1,dungeon=true,name="Maraudon, Foulspore Cavern [Orange Wing]",source=3131},
})
add("feralas",6950.0000,{
{60.3084,31.6214,1,dungeon=true,name="Dire Maul, West Wing [South]",source=3190},
{62.7906,24.9061,1,dungeon=true,name="Dire Maul, North Wing",source=3193},
{64.8445,29.5859,1,dungeon=true,name="Dire Maul, East Wing [West]",source=3194},
})
add("hellfire",5164.5830,{
{47.5834,52.0482,1,dungeon=true,name="The Shattered Halls",source=4145},
{45.9817,51.8259,1,dungeon=true,name="The Blood Furnace",source=4147},
{47.7809,53.4859,1,dungeon=true,name="Hellfire Ramparts",source=4297},
})
add("zangarmarsh",5027.0830,{
{50.5329,33.3771,1,dungeon=true,name="The Steamvault",source=4366},
{53.9388,34.5555,1,dungeon=true,name="The Underbog",source=4367},
{49.2465,36.2732,1,dungeon=true,name="The Slave Pens",source=4379},
})
add("terokkarforest",5400.0000,{
{39.6243,73.4739,1,dungeon=true,name="Shadow Labyrinth",source=4397},
{44.8689,65.6100,1,dungeon=true,name="Sethekk Halls",source=4399},
{39.6351,57.7725,1,dungeon=true,name="Mana Tombs",source=4401},
{34.3993,65.6172,1,dungeon=true,name="Auchenai Crypts",source=4403},
})
add("netherstorm",5574.9997,{
{74.4653,57.6904,1,dungeon=true,name="The Mechanar",source=4455},
{71.7491,54.9578,1,dungeon=true,name="The Botanica",source=4459},
{70.6232,69.7894,1,dungeon=true,name="The Arcatraz",source=4461},
})
add("sunwell",3327.0830,{
{61.1372,30.8349,1,dungeon=true,name="Magisters' Terrace",source=4885},
})
add("howlingfjord",6045.8330,{
{57.3045,46.8484,1,dungeon=true,name="Utgarde Keep",source=4741},
{57.2519,46.6224,1,dungeon=true,name="Utgarde Pinnacle",source=4743},
})
add("boreantundra",5764.5830,{
{27.5042,26.0292,1,dungeon=true,name="The Nexus",source=4981},
{27.5196,26.5823,1,dungeon=true,name="The Oculus",source=5001},
})
add("grizzlyhills",5250.0000,{
{17.4785,21.2056,1,dungeon=true,name="Drak'Tharon Keep",source=5000},
})
add("thestormpeaks",7112.5000,{
{39.5370,26.9101,1,dungeon=true,name="Ulduar, Halls of Stone",source=5012},
{45.3623,21.4062,1,dungeon=true,name="Ulduar, Halls of Lightning",source=5091},
})
add("dragonblight",5608.3330,{
{26.0449,50.7262,1,dungeon=true,name="Azjol-Nerub",source=5115},
{28.4245,51.6945,1,dungeon=true,name="Ahn'Kahet",source=5213},
})
add("dalaran",830.0150,{
{68.0936,69.7528,1,dungeon=true,name="Violet Hold",source=5211},
})
add("zuldrak",4993.7500,{
{81.3126,29.0247,1,dungeon=true,name="Gundrak (exit south)",source=5231},
{76.1370,20.9881,1,dungeon=true,name="Gundrak (exit north)",source=5277},
})
add("icecrownglacier",6270.8333,{
{74.1850,20.3213,1,dungeon=true,name="Trial of the Champion",source=5510},
{54.8023,89.9100,1,dungeon=true,name="Forge of Souls",source=5642},
{54.7093,91.6272,1,dungeon=true,name="Pit of Saron",source=5643},
{54.9560,90.7980,1,dungeon=true,name="Halls of Reflection",source=5646},
})
