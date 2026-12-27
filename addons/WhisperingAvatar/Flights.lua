-- TaxiNodes and WorldMapArea from build 12340. A/H/B = Alliance/Horde/both.
local _,addon=...
local atlas=addon.atlas
local function add(map,width,points)
 local z=atlas[map] or {width=width}
 atlas[map]=z
 for _,p in ipairs(points) do z[#z+1]=p end
end
add("elwynn",3471,{
{30.13,38.93,3,nil,"A",2}, -- Stormwind, Elwynn
})
add("stormwind",1738,{
{70.98,72.93,3,nil,"A",2}, -- Stormwind, Elwynn
})
add("westfall",3500,{
{56.56,52.68,3,nil,"A",4}, -- Sentinel Hill, Westfall
})
add("redridge",2171,{
{30.43,58.99,3,nil,"A",5}, -- Lakeshire, Redridge
})
add("dunmorogh",4925,{
{60.05,28.77,3,nil,"A",6}, -- Ironforge, Dun Morogh
})
add("ironforge",791,{
{55.89,47.87,3,nil,"A",6}, -- Ironforge, Dun Morogh
})
add("wetlands",4135,{
{9.52,59.66,3,nil,"A",7}, -- Menethil Harbor, Wetlands
})
add("lochmodan",2758,{
{33.94,50.79,3,nil,"A",8}, -- Thelsamar, Loch Modan
})
add("stranglethorn",6381,{
{26.82,77.00,3,nil,"H",18}, -- Booty Bay, Stranglethorn
{27.53,77.67,3,nil,"A",19}, -- Booty Bay, Stranglethorn
{32.51,29.28,3,nil,"H",20}, -- Grom'gol, Stranglethorn
{38.20,4.12,3,nil,"A",195}, -- Rebel Camp, Stranglethorn Vale
})
add("silverpine",4200,{
{45.56,42.42,3,nil,"H",10}, -- The Sepulcher, Silverpine Forest
})
add("tirisfal",4519,{
{61.20,75.32,3,nil,"H",11}, -- Undercity, Tirisfal
{83.52,70.06,3,nil,"H",384}, -- The Bulwark, Tirisfal
})
add("undercity",959,{
{63.09,48.32,3,nil,"H",11}, -- Undercity, Tirisfal
})
add("duskwood",2700,{
{77.59,44.38,3,nil,"A",12}, -- Darkshire, Duskwood
})
add("hilsbrad",3200,{
{60.21,18.75,3,nil,"H",13}, -- Tarren Mill, Hillsbrad
{49.44,52.10,3,nil,"A",14}, -- Southshore, Hillsbrad
})
add("arathi",3600,{
{45.79,46.13,3,nil,"A",16}, -- Refuge Pointe, Arathi
{73.06,32.62,3,nil,"H",17}, -- Hammerfall, Arathi
})
add("badlands",2488,{
{4.06,44.89,3,nil,"H",21}, -- Kargath, Badlands
})
add("mulgore",5138,{
{39.28,26.99,3,nil,"H",22}, -- Thunder Bluff, Mulgore
})
add("thunderbluff",1044,{
{46.65,49.90,3,nil,"H",22}, -- Thunder Bluff, Mulgore
})
add("durotar",5288,{
{44.51,3.71,3,nil,"H",23}, -- Orgrimmar, Durotar
})
add("ogrimmar",1403,{
{45.28,63.75,3,nil,"H",23}, -- Orgrimmar, Durotar
})
add("barrens",10133,{
{51.50,30.41,3,nil,"H",25}, -- Crossroads, The Barrens
{44.46,59.10,3,nil,"H",77}, -- Camp Taurajo, The Barrens
{63.12,37.11,3,nil,"B",80}, -- Ratchet, The Barrens
})
add("darkshore",6550,{
{36.40,45.62,3,nil,"A",26}, -- Auberdine, Darkshore
})
add("teldrassil",5092,{
{58.40,93.93,3,nil,"A",27}, -- Rut'theran Village, Teldrassil
})
add("ashenvale",5767,{
{34.50,48.02,3,nil,"A",28}, -- Astranaar, Ashenvale
{12.19,33.77,3,nil,"H",58}, -- Zoram'gar Outpost, Ashenvale
{73.26,61.67,3,nil,"H",61}, -- Splintertree Post, Ashenvale
{85.01,43.52,3,nil,"A",167}, -- Forest Song, Ashenvale
})
add("stonetalonmountains",4883,{
{45.16,59.89,3,nil,"H",29}, -- Sun Rock Retreat, Stonetalon Mountains
{36.54,7.23,3,nil,"A",33}, -- Stonetalon Peak, Stonetalon Mountains
})
add("thousandneedles",4400,{
{45.02,49.13,3,nil,"H",30}, -- Freewind Post, Thousand Needles
})
add("feralas",6950,{
{89.46,45.87,3,nil,"A",31}, -- Thalanaar, Feralas
{30.26,43.32,3,nil,"A",41}, -- Feathermoon, Feralas
{75.43,44.31,3,nil,"H",42}, -- Camp Mojache, Feralas
})
add("dustwallow",5250,{
{67.46,51.20,3,nil,"A",32}, -- Theramore, Dustwallow Marsh
{35.57,31.83,3,nil,"H",55}, -- Brackenwall Village, Dustwallow Marsh
{42.88,72.37,3,nil,"B",179}, -- Mudsprocket, Dustwallow Marsh
})
add("desolace",4496,{
{64.67,10.44,3,nil,"A",37}, -- Nijel's Point, Desolace
{21.56,74.04,3,nil,"H",38}, -- Shadowprey Village, Desolace
})
add("tanaris",6900,{
{50.95,29.33,3,nil,"A",39}, -- Gadgetzan, Tanaris
{51.62,25.52,3,nil,"H",40}, -- Gadgetzan, Tanaris
})
add("hinterlands",3850,{
{11.11,46.09,3,nil,"A",43}, -- Aerie Peak, The Hinterlands
{81.70,81.89,3,nil,"H",76}, -- Revantusk Village, The Hinterlands
})
add("aszhara",5071,{
{21.95,49.69,3,nil,"H",44}, -- Valormok, Azshara
{11.90,77.48,3,nil,"A",64}, -- Talrendis Point, Azshara
})
add("blastedlands",3350,{
{65.49,24.43,3,nil,"A",45}, -- Nethergarde Keep, Blasted Lands
})
add("felwood",5750,{
{34.42,53.87,3,nil,"H",48}, -- Bloodvenom Post, Felwood
{62.46,24.19,3,nil,"A",65}, -- Talonbranch Glade, Felwood
{51.44,82.29,3,nil,"B",166}, -- Emerald Sanctuary, Felwood
})
add("moonglade",2308,{
{47.91,67.11,3,nil,"A",49}, -- Moonglade
{32.15,66.33,3,nil,"H",69}, -- Moonglade
})
add("winterspring",7100,{
{62.33,36.69,3,nil,"A",52}, -- Everlook, Winterspring
{60.49,36.34,3,nil,"H",53}, -- Everlook, Winterspring
})
add("swampofsorrows",2294,{
{46.05,54.68,3,nil,"H",56}, -- Stonard, Swamp of Sorrows
})
add("westernplaguelands",4300,{
{42.95,84.95,3,nil,"A",66}, -- Chillwind Camp, Western Plaguelands
{69.21,49.68,3,nil,"B",383}, -- Thondoril River, Western Plaguelands
})
add("easternplaguelands",4031,{
{75.74,53.32,3,nil,"A",67}, -- Light's Hope Chapel, Eastern Plaguelands
{74.40,51.23,3,nil,"H",68}, -- Light's Hope Chapel, Eastern Plaguelands
{83.83,50.30,3,nil,"B",315}, -- Acherus: The Ebon Hold
})
add("burningsteppes",2929,{
{65.58,24.22,3,nil,"H",70}, -- Flame Crest, Burning Steppes
{84.38,68.30,3,nil,"A",71}, -- Morgan's Vigil, Burning Steppes
})
add("silithus",3483,{
{48.83,36.72,3,nil,"H",72}, -- Cenarion Hold, Silithus
{50.68,34.59,3,nil,"A",73}, -- Cenarion Hold, Silithus
})
add("searinggorge",2231,{
{37.89,30.43,3,nil,"A",74}, -- Thorium Point, Searing Gorge
{34.83,30.58,3,nil,"H",75}, -- Thorium Point, Searing Gorge
})
add("ungorocrater",3700,{
{45.30,5.97,3,nil,"B",79}, -- Marshal's Refuge, Un'Goro Crater
})
add("eversongwoods",4925,{
{54.38,50.75,3,nil,"H",82}, -- Silvermoon City
})
add("silvermooncity",1211,{
{63.16,96.49,3,nil,"H",82}, -- Silvermoon City
})
add("ghostlands",3300,{
{45.48,30.55,3,nil,"H",83}, -- Tranquillien, Ghostlands
{74.67,67.13,3,nil,"B",205}, -- Zul'Aman, Ghostlands
})
add("bloodmystisle",3262,{
{57.61,54.02,3,nil,"A",93}, -- Blood Watch, Bloodmyst Isle
})
add("azuremystisle",4071,{
{31.77,46.46,3,nil,"A",94}, -- The Exodar
})
add("theexodar",1057,{
{68.79,63.18,3,nil,"A",94}, -- The Exodar
})
add("hellfire",5165,{
{56.27,36.38,3,nil,"H",99}, -- Thrallmar, Hellfire Peninsula
{54.65,62.57,3,nil,"A",100}, -- Honor Hold, Hellfire Peninsula
{25.13,37.23,3,nil,"A",101}, -- Temple of Telhamat, Hellfire Peninsula
{27.85,60.07,3,nil,"H",102}, -- Falcon Watch, Hellfire Peninsula
{87.50,52.52,3,nil,"A",129}, -- Hellfire Peninsula, The Dark Portal, Alliance
{87.38,48.18,3,nil,"H",130}, -- Hellfire Peninsula, The Dark Portal, Horde
{61.59,81.25,3,nil,"H",141}, -- Spinebreaker Ridge, Hellfire Peninsula
{66.10,43.86,3,nil,"H",142}, -- Hellfire Peninsula - Reaver's Fall
{78.47,34.99,3,nil,"A",149}, -- Shatter Point, Hellfire Peninsula
})
add("zangarmarsh",5027,{
{67.86,51.36,3,nil,"A",117}, -- Telredor, Zangarmarsh
{33.00,51.19,3,nil,"H",118}, -- Zabra'jin, Zangarmarsh
{84.74,55.00,3,nil,"H",151}, -- Swamprat Post, Zangarmarsh
{41.29,28.90,3,nil,"A",164}, -- Orebor Harborage, Zangarmarsh
})
add("nagrand",5525,{
{54.13,75.22,3,nil,"A",119}, -- Telaar, Nagrand
{57.24,35.37,3,nil,"H",120}, -- Garadar, Nagrand
})
add("terokkarforest",5400,{
{59.45,55.20,3,nil,"A",121}, -- Allerian Stronghold, Terokkar Forest
{49.25,43.54,3,nil,"H",127}, -- Stonebreaker Hold, Terokkar Forest
{32.99,23.26,3,nil,"B",128}, -- Shattrath, Terokkar Forest
})
add("shattrathcity",1306,{
{63.80,41.72,3,nil,"B",128}, -- Shattrath, Terokkar Forest
})
add("netherstorm",5575,{
{33.85,63.87,3,nil,"B",122}, -- Area 52, Netherstorm
{45.27,34.94,3,nil,"B",139}, -- The Stormspire, Netherstorm
{65.20,66.76,3,nil,"B",150}, -- Cosmowrench, Netherstorm
})
add("shadowmoonvalley",5500,{
{30.33,29.20,3,nil,"H",123}, -- Shadowmoon Village, Shadowmoon Valley
{37.61,55.48,3,nil,"A",124}, -- Wildhammer Stronghold, Shadowmoon Valley
{63.19,30.48,3,nil,"B",140}, -- Altar of Sha'tar, Shadowmoon Valley
{56.39,57.96,3,nil,"B",159}, -- Sanctum of the Stars, Shadowmoon Valley
})
add("bladesedgemountains",5425,{
{37.81,61.51,3,nil,"A",125}, -- Sylvanaar, Blade's Edge Mountains
{52.07,54.25,3,nil,"H",126}, -- Thunderlord Stronghold, Blade's Edge Mountains
{61.09,70.53,3,nil,"A",156}, -- Toshley's Station, Blade's Edge Mountains
{61.65,39.60,3,nil,"B",160}, -- Evergrove, Blade's Edge Mountains
{76.32,65.79,3,nil,"H",163}, -- Mok'Nathal Village, Blade's Edge Mountains
})
add("howlingfjord",6046,{
{59.76,63.24,3,nil,"A",183}, -- Valgarde Port, Howling Fjord
{60.07,16.07,3,nil,"A",184}, -- Fort Wildervar, Howling Fjord
{31.26,44.00,3,nil,"A",185}, -- Westguard Keep, Howling Fjord
{52.04,67.36,3,nil,"H",190}, -- New Agamand, Howling Fjord
{79.03,29.72,3,nil,"H",191}, -- Vengeance Landing, Howling Fjord
{49.53,11.50,3,nil,"H",192}, -- Camp Winterhoof, Howling Fjord
{26.01,25.02,3,nil,"H",248}, -- Apothecary Camp, Howling Fjord
{24.64,57.83,3,nil,"B",295}, -- Kamagua, Howling Fjord
})
add("sunwell",3327,{
{48.28,25.06,3,nil,"B",213}, -- Shattered Sun Staging Area
})
add("boreantundra",5765,{
{33.12,34.41,3,nil,"B",226}, -- Transitus Shield, Coldarra
{58.93,68.38,3,nil,"A",245}, -- Valiance Keep, Borean Tundra
{56.51,20.05,3,nil,"A",246}, -- Fizzcrank Airstrip, Borean Tundra
{40.38,51.45,3,nil,"H",257}, -- Warsong Hold, Borean Tundra
{77.74,37.68,3,nil,"H",258}, -- Taunka'le Village, Borean Tundra
{49.59,11.01,3,nil,"H",259}, -- Bor'gorok Outpost, Borean Tundra
{45.06,34.08,3,nil,"B",289}, -- Amber Ledge, Borean Tundra
{78.49,51.48,3,nil,"B",296}, -- Unu'pe, Borean Tundra
})
add("dragonblight",5608,{
{77.06,49.81,3,nil,"A",244}, -- Wintergarde Keep, Dragonblight
{29.15,55.38,3,nil,"A",247}, -- Stars' Rest, Dragonblight
{39.59,25.75,3,nil,"A",251}, -- Fordragon Hold, Dragonblight
{60.26,51.39,3,nil,"B",252}, -- Wyrmrest Temple, Dragonblight
{76.55,62.36,3,nil,"H",254}, -- Venomspite, Dragonblight
{37.47,45.70,3,nil,"H",256}, -- Agmar's Hammer, Dragonblight
{43.88,16.80,3,nil,"H",260}, -- Kor'koron Vanguard, Dragonblight
{48.47,74.41,3,nil,"B",294}, -- Moa'ki, Dragonblight
})
add("grizzlyhills",5250,{
{64.95,46.87,3,nil,"H",249}, -- Camp Oneqwah, Grizzly Hills
{21.96,64.51,3,nil,"H",250}, -- Conquest Hold, Grizzly Hills
{31.31,59.15,3,nil,"A",253}, -- Amberpine Lodge, Grizzly Hills
{59.89,26.62,3,nil,"A",255}, -- Westfall Brigade, Grizzly Hills
})
add("lakewintergrasp",2975,{
{72.05,31.05,3,nil,"A",303}, -- Valiance Landing Camp, Wintergrasp
{21.63,34.87,3,nil,"H",332}, -- Warsong Camp, Wintergrasp
})
add("zuldrak",4994,{
{41.50,64.49,3,nil,"B",304}, -- The Argent Stand, Zul'Drak
{14.06,73.59,3,nil,"B",305}, -- Ebon Watch, Zul'Drak
{32.17,74.45,3,nil,"B",306}, -- Light's Breach, Zul'Drak
{59.97,56.81,3,nil,"B",307}, -- Zim'Torga, Zul'Drak
{70.45,23.16,3,nil,"B",331}, -- Gundrak, Zul'Drak
})
add("sholazarbasin",4356,{
{50.07,61.33,3,nil,"B",308}, -- River's Heart, Sholazar Basin
{25.36,58.24,3,nil,"B",309}, -- Nesingwary Base Camp, Sholazar Basin
})
add("dalaran",830,{
{72.70,45.68,3,nil,"B",310}, -- Dalaran
})
add("thestormpeaks",7112,{
{40.70,84.59,3,nil,"B",320}, -- K3, The Storm Peaks
{29.53,74.46,3,nil,"A",321}, -- Frosthold, The Storm Peaks
{62.56,60.95,3,nil,"B",322}, -- Dun Nifflelem, The Storm Peaks
{36.23,49.36,3,nil,"H",323}, -- Grom'arsh Crash-Site, The Storm Peaks
{65.40,50.70,3,nil,"H",324}, -- Camp Tunka'lo, The Storm Peaks
{44.51,28.12,3,nil,"B",326}, -- Ulduar, The Storm Peaks
{30.62,36.39,3,nil,"B",327}, -- Bouldercrag's Refuge, The Storm Peaks
})
add("icecrownglacier",6271,{
{19.45,47.83,3,nil,"B",325}, -- Death's Rise, Icecrown
{43.71,24.37,3,nil,"B",333}, -- The Shadow Vault, Icecrown
{87.79,78.03,3,nil,"B",334}, -- The Argent Vanguard, Icecrown
{79.35,72.35,3,nil,"B",335}, -- Crusaders' Pinnacle, Icecrown
{72.60,22.75,3,nil,"B",340}, -- Argent Tournament Grounds, Icecrown
})
add("crystalsongforest",2723,{
{72.12,80.81,3,nil,"A",336}, -- Windrunner's Overlook, Crystalsong Forest
{78.48,50.24,3,nil,"H",337}, -- Sunreaver's Command, Crystalsong Forest
})

addon.flightNames={
 [2]="Stormwind, Elwynn",
 [4]="Sentinel Hill, Westfall",
 [5]="Lakeshire, Redridge",
 [6]="Ironforge, Dun Morogh",
 [7]="Menethil Harbor, Wetlands",
 [8]="Thelsamar, Loch Modan",
 [18]="Booty Bay, Stranglethorn",
 [19]="Booty Bay, Stranglethorn",
 [20]="Grom'gol, Stranglethorn",
 [195]="Rebel Camp, Stranglethorn Vale",
 [10]="The Sepulcher, Silverpine Forest",
 [11]="Undercity, Tirisfal",
 [384]="The Bulwark, Tirisfal",
 [12]="Darkshire, Duskwood",
 [13]="Tarren Mill, Hillsbrad",
 [14]="Southshore, Hillsbrad",
 [16]="Refuge Pointe, Arathi",
 [17]="Hammerfall, Arathi",
 [21]="Kargath, Badlands",
 [22]="Thunder Bluff, Mulgore",
 [23]="Orgrimmar, Durotar",
 [25]="Crossroads, The Barrens",
 [77]="Camp Taurajo, The Barrens",
 [80]="Ratchet, The Barrens",
 [26]="Auberdine, Darkshore",
 [27]="Rut'theran Village, Teldrassil",
 [28]="Astranaar, Ashenvale",
 [58]="Zoram'gar Outpost, Ashenvale",
 [61]="Splintertree Post, Ashenvale",
 [167]="Forest Song, Ashenvale",
 [29]="Sun Rock Retreat, Stonetalon Mountains",
 [33]="Stonetalon Peak, Stonetalon Mountains",
 [30]="Freewind Post, Thousand Needles",
 [31]="Thalanaar, Feralas",
 [41]="Feathermoon, Feralas",
 [42]="Camp Mojache, Feralas",
 [32]="Theramore, Dustwallow Marsh",
 [55]="Brackenwall Village, Dustwallow Marsh",
 [179]="Mudsprocket, Dustwallow Marsh",
 [37]="Nijel's Point, Desolace",
 [38]="Shadowprey Village, Desolace",
 [39]="Gadgetzan, Tanaris",
 [40]="Gadgetzan, Tanaris",
 [43]="Aerie Peak, The Hinterlands",
 [76]="Revantusk Village, The Hinterlands",
 [44]="Valormok, Azshara",
 [64]="Talrendis Point, Azshara",
 [45]="Nethergarde Keep, Blasted Lands",
 [48]="Bloodvenom Post, Felwood",
 [65]="Talonbranch Glade, Felwood",
 [166]="Emerald Sanctuary, Felwood",
 [49]="Moonglade",
 [69]="Moonglade",
 [52]="Everlook, Winterspring",
 [53]="Everlook, Winterspring",
 [56]="Stonard, Swamp of Sorrows",
 [66]="Chillwind Camp, Western Plaguelands",
 [383]="Thondoril River, Western Plaguelands",
 [67]="Light's Hope Chapel, Eastern Plaguelands",
 [68]="Light's Hope Chapel, Eastern Plaguelands",
 [315]="Acherus: The Ebon Hold",
 [70]="Flame Crest, Burning Steppes",
 [71]="Morgan's Vigil, Burning Steppes",
 [72]="Cenarion Hold, Silithus",
 [73]="Cenarion Hold, Silithus",
 [74]="Thorium Point, Searing Gorge",
 [75]="Thorium Point, Searing Gorge",
 [79]="Marshal's Refuge, Un'Goro Crater",
 [82]="Silvermoon City",
 [83]="Tranquillien, Ghostlands",
 [205]="Zul'Aman, Ghostlands",
 [93]="Blood Watch, Bloodmyst Isle",
 [94]="The Exodar",
 [99]="Thrallmar, Hellfire Peninsula",
 [100]="Honor Hold, Hellfire Peninsula",
 [101]="Temple of Telhamat, Hellfire Peninsula",
 [102]="Falcon Watch, Hellfire Peninsula",
 [129]="Hellfire Peninsula, The Dark Portal, Alliance",
 [130]="Hellfire Peninsula, The Dark Portal, Horde",
 [141]="Spinebreaker Ridge, Hellfire Peninsula",
 [142]="Hellfire Peninsula - Reaver's Fall",
 [149]="Shatter Point, Hellfire Peninsula",
 [117]="Telredor, Zangarmarsh",
 [118]="Zabra'jin, Zangarmarsh",
 [151]="Swamprat Post, Zangarmarsh",
 [164]="Orebor Harborage, Zangarmarsh",
 [119]="Telaar, Nagrand",
 [120]="Garadar, Nagrand",
 [121]="Allerian Stronghold, Terokkar Forest",
 [127]="Stonebreaker Hold, Terokkar Forest",
 [128]="Shattrath, Terokkar Forest",
 [122]="Area 52, Netherstorm",
 [139]="The Stormspire, Netherstorm",
 [150]="Cosmowrench, Netherstorm",
 [123]="Shadowmoon Village, Shadowmoon Valley",
 [124]="Wildhammer Stronghold, Shadowmoon Valley",
 [140]="Altar of Sha'tar, Shadowmoon Valley",
 [159]="Sanctum of the Stars, Shadowmoon Valley",
 [125]="Sylvanaar, Blade's Edge Mountains",
 [126]="Thunderlord Stronghold, Blade's Edge Mountains",
 [156]="Toshley's Station, Blade's Edge Mountains",
 [160]="Evergrove, Blade's Edge Mountains",
 [163]="Mok'Nathal Village, Blade's Edge Mountains",
 [183]="Valgarde Port, Howling Fjord",
 [184]="Fort Wildervar, Howling Fjord",
 [185]="Westguard Keep, Howling Fjord",
 [190]="New Agamand, Howling Fjord",
 [191]="Vengeance Landing, Howling Fjord",
 [192]="Camp Winterhoof, Howling Fjord",
 [248]="Apothecary Camp, Howling Fjord",
 [295]="Kamagua, Howling Fjord",
 [213]="Shattered Sun Staging Area",
 [226]="Transitus Shield, Coldarra",
 [245]="Valiance Keep, Borean Tundra",
 [246]="Fizzcrank Airstrip, Borean Tundra",
 [257]="Warsong Hold, Borean Tundra",
 [258]="Taunka'le Village, Borean Tundra",
 [259]="Bor'gorok Outpost, Borean Tundra",
 [289]="Amber Ledge, Borean Tundra",
 [296]="Unu'pe, Borean Tundra",
 [244]="Wintergarde Keep, Dragonblight",
 [247]="Stars' Rest, Dragonblight",
 [251]="Fordragon Hold, Dragonblight",
 [252]="Wyrmrest Temple, Dragonblight",
 [254]="Venomspite, Dragonblight",
 [256]="Agmar's Hammer, Dragonblight",
 [260]="Kor'koron Vanguard, Dragonblight",
 [294]="Moa'ki, Dragonblight",
 [249]="Camp Oneqwah, Grizzly Hills",
 [250]="Conquest Hold, Grizzly Hills",
 [253]="Amberpine Lodge, Grizzly Hills",
 [255]="Westfall Brigade, Grizzly Hills",
 [303]="Valiance Landing Camp, Wintergrasp",
 [332]="Warsong Camp, Wintergrasp",
 [304]="The Argent Stand, Zul'Drak",
 [305]="Ebon Watch, Zul'Drak",
 [306]="Light's Breach, Zul'Drak",
 [307]="Zim'Torga, Zul'Drak",
 [331]="Gundrak, Zul'Drak",
 [308]="River's Heart, Sholazar Basin",
 [309]="Nesingwary Base Camp, Sholazar Basin",
 [310]="Dalaran",
 [320]="K3, The Storm Peaks",
 [321]="Frosthold, The Storm Peaks",
 [322]="Dun Nifflelem, The Storm Peaks",
 [323]="Grom'arsh Crash-Site, The Storm Peaks",
 [324]="Camp Tunka'lo, The Storm Peaks",
 [326]="Ulduar, The Storm Peaks",
 [327]="Bouldercrag's Refuge, The Storm Peaks",
 [325]="Death's Rise, Icecrown",
 [333]="The Shadow Vault, Icecrown",
 [334]="The Argent Vanguard, Icecrown",
 [335]="Crusaders' Pinnacle, Icecrown",
 [340]="Argent Tournament Grounds, Icecrown",
 [336]="Windrunner's Overlook, Crystalsong Forest",
 [337]="Sunreaver's Command, Crystalsong Forest",
}
