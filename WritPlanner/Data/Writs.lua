-- SPDX-License-Identifier: GPL-3.0-only
-- Data adapted 2026-12-16 from Craftman's Helper, Copyright (C) 2026 Emsworth,
-- and QuestieDB contributors. Converted schema, added destinations and evidence.
-- See DATA_SOURCES.md. Pins are reference positions, not live NPC observations.
local _, W = ...
W.maps = {
    [1416] = {"Alterac Mountains", "Eastern Kingdoms"},
    [1417] = {"Arathi Highlands", "Eastern Kingdoms"},
    [1418] = {"Badlands", "Eastern Kingdoms"},
    [1419] = {"Blasted Lands", "Eastern Kingdoms"},
    [1422] = {"Western Plaguelands", "Eastern Kingdoms"},
    [1423] = {"Eastern Plaguelands", "Eastern Kingdoms"},
    [1424] = {"Hillsbrad Foothills", "Eastern Kingdoms"},
    [1425] = {"The Hinterlands", "Eastern Kingdoms"},
    [1427] = {"Searing Gorge", "Eastern Kingdoms"},
    [1428] = {"Burning Steppes", "Eastern Kingdoms"},
    [1430] = {"Deadwind Pass", "Eastern Kingdoms"},
    [1431] = {"Duskwood", "Eastern Kingdoms"},
    [1434] = {"Stranglethorn Vale", "Eastern Kingdoms"},
    [1435] = {"Swamp of Sorrows", "Eastern Kingdoms"},
    [1437] = {"Wetlands", "Eastern Kingdoms"},
    [1440] = {"Ashenvale", "Kalimdor"},
    [1441] = {"Thousand Needles", "Kalimdor"},
    [1442] = {"Stonetalon Mountains", "Kalimdor"},
    [1443] = {"Desolace", "Kalimdor"},
    [1444] = {"Feralas", "Kalimdor"},
    [1445] = {"Dustwallow Marsh", "Kalimdor"},
    [1446] = {"Tanaris", "Kalimdor"},
    [1447] = {"Azshara", "Kalimdor"},
    [1448] = {"Felwood", "Kalimdor"},
    [1449] = {"Un'Goro Crater", "Kalimdor"},
    [1450] = {"Moonglade", "Kalimdor"},
    [1451] = {"Silithus", "Kalimdor"},
    [1452] = {"Winterspring", "Kalimdor"},
    [2482] = {"Mount Hyjal", "Kalimdor"},
    [2548] = {"Riverglades", "Eastern Kingdoms"},
}
W.stops = {
    [2501] = {id=2501, name="\"Sea Wolf\" MacKinley", map=1434, x=27.8, y=77.1, kind="NPC", source="CH"},
    [2663] = {id=2663, name="Narkk", map=1434, x=28.1, y=74.4, kind="NPC", source="CH"},
    [2817] = {id=2817, name="Rigglefuzz", map=1418, x=42.4, y=52.9, kind="NPC", source="CH"},
    [2888] = {id=2888, name="Garek", map=1418, x=61.9, y=54.3, kind="NPC", source="CH"},
    [2921] = {id=2921, name="Lotwil Veriatus", map=1418, x=25.9, y=44.9, kind="NPC", source="CH"},
    [3000] = {id=3000, name="Gibbert", map=1449, x=44.1, y=7.2, kind="NPC", source="CH"},
    [3134] = {id=3134, name="Kzixx", map=1431, x=81.8, y=19.8, kind="NPC", source="CH"},
    [3536] = {id=3536, name="Kris Legace", map=1424, x=80.1, y=38.9, kind="NPC", source="CH"},
    [4201] = {id=4201, name="Ziz Fizziks", map=1442, x=59.0, y=62.6, kind="NPC", source="CH"},
    [4496] = {id=4496, name="Goblin Pit Boss", map=1441, x=79.9, y=76.7, kind="NPC", source="CH"},
    [4503] = {id=4503, name="Mudcrush Durtfeet", map=1445, x=35.2, y=38.2, kind="NPC", source="CH"},
    [4706] = {id=4706, name="Razzeric", map=1441, x=80.3, y=76.1, kind="NPC", source="CH"},
    [4720] = {id=4720, name="Rizzle Brassbolts", map=1441, x=77.2, y=77.4, kind="NPC", source="CH"},
    [5594] = {id=5594, name="Alchemist Pestlezugg", map=1446, x=50.9, y=27.0, kind="NPC", source="CH"},
    [5598] = {id=5598, name="Atal'ai Exile", map=1425, x=33.8, y=75.2, kind="NPC", source="CH"},
    [5634] = {id=5634, name="Rhapsody Shindigger", map=1425, x=26.9, y=48.5, kind="NPC", source="CH"},
    [6176] = {id=6176, name="Bath'rah the Windwatcher", map=1416, x=80.5, y=66.9, kind="NPC", source="CH"},
    [6546] = {id=6546, name="Tabetha", map=1445, x=46.0, y=57.0, kind="NPC", source="CH"},
    [6548] = {id=6548, name="Magus Tirth", map=1441, x=78.3, y=75.7, kind="NPC", source="CH"},
    [6568] = {id=6568, name="Vizzklick", map=1446, x=51.0, y=27.4, kind="NPC", source="CH"},
    [6626] = {id=6626, name="\"Plucky\" Johnson", map=1441, x=79.6, y=75.6, kind="NPC", source="CH"},
    [7363] = {id=7363, name="Kum'isha the Collector", map=1419, x=51.9, y=35.5, kind="NPC", source="CH"},
    [7408] = {id=7408, name="Spigot Operator Luglunket", map=1446, x=52.4, y=28.4, kind="NPC", source="CH"},
    [7801] = {id=7801, name="Gilveradin Sunchaser", map=1425, x=26.7, y=48.6, kind="NPC", source="CH"},
    [7853] = {id=7853, name="Scooty", map=1434, x=27.6, y=77.5, kind="NPC", source="CH"},
    [8305] = {id=8305, name="Kixxle", map=1437, x=50.2, y=37.7, kind="NPC", source="CH"},
    [8379] = {id=8379, name="Archmage Xylem", map=1447, x=29.5, y=40.5, kind="NPC", source="CH"},
    [8579] = {id=8579, name="Yeh'kinya", map=1446, x=67.0, y=22.4, kind="NPC", source="CH"},
    [9116] = {id=9116, name="Eridan Bluewind", map=1448, x=51.2, y=81.4, kind="NPC", source="CH"},
    [9272] = {id=9272, name="Spark Nilminer", map=1449, x=43.5, y=7.4, kind="NPC", source="CH"},
    [9273] = {id=9273, name="Petra Grossen", map=1449, x=43.2, y=7.3, kind="NPC", source="CH"},
    [9619] = {id=9619, name="Torwa Pathfinder", map=1449, x=71.6, y=76.0, kind="NPC", source="CH"},
    [10305] = {id=10305, name="Umi Rumplesnicker", map=1452, x=60.88, y=37.62, kind="NPC", source="QDB"},
    [10921] = {id=10921, name="Taronn Redfeather", map=1448, x=50.8, y=81.6, kind="NPC", source="CH"},
    [10922] = {id=10922, name="Greta Mosshoof", map=1448, x=51.2, y=82.1, kind="NPC", source="CH"},
    [10924] = {id=10924, name="Ivy Leafrunner", map=1448, x=50.9, y=81.7, kind="NPC", source="CH"},
    [11019] = {id=11019, name="Jessir Moonbow", map=1448, x=51.3, y=82.1, kind="NPC", source="CH"},
    [11038] = {id=11038, name="Caretaker Alen", map=1423, x=69.9, y=53.7, kind="NPC", source="CH"},
    [11140] = {id=11140, name="Egan", map=1423, x=11.4, y=26.6, kind="NPC", source="CH"},
    [11183] = {id=11183, name="Blixxrak", map=1452, x=61.7, y=37.8, kind="NPC", source="CH"},
    [11185] = {id=11185, name="Xizzer Fizzbolt", map=1452, x=60.8, y=38.6, kind="NPC", source="CH"},
    [11438] = {id=11438, name="Bibbly F'utzbuckle", map=1443, x=62.3, y=39.0, kind="NPC", source="CH"},
    [11536] = {id=11536, name="Quartermaster Miranda Breechlock", map=1423, x=71.8, y=50.3, kind="NPC", source="CH"},
    [11705] = {id=11705, name="Rayan Dawnrisen", map=1447, x=30.0, y=40.2, kind="NPC", source="CH"},
    [11706] = {id=11706, name="Adon", map=1423, x=50.9, y=11.5, kind="NPC", source="CH"},
    [11707] = {id=11707, name="Joy Ar'nareth", map=1447, x=30.0, y=40.1, kind="NPC", source="CH"},
    [11795] = {id=11795, name="Mylentha Riverbend", map=1450, x=51.8, y=32.8, kind="NPC", source="CH"},
    [11802] = {id=11802, name="Dendrite Starblaze", map=1450, x=56.2, y=30.6, kind="NPC", source="CH"},
    [11805] = {id=11805, name="Jarund Stoutstrider", map=1451, x=82.1, y=18.1, kind="NPC", source="CH"},
    [11863] = {id=11863, name="Azore Aldamort", map=1443, x=38.9, y=27.2, kind="NPC", source="CH"},
    [12024] = {id=12024, name="Meliri", map=1450, x=51.2, y=42.3, kind="NPC", source="CH"},
    [12029] = {id=12029, name="Narianna", map=1450, x=53.3, y=42.7, kind="NPC", source="CH"},
    [12956] = {id=12956, name="Zannok Hidepiercer", map=1451, x=82, y=17.74, kind="NPC", source="QDB"},
    [12959] = {id=12959, name="Nergal", map=1449, x=43.2, y=7.8, kind="NPC", source="CH"},
    [13656] = {id=13656, name="Willow", map=1443, x=62.0, y=39.4, kind="NPC", source="CH"},
    [13717] = {id=13717, name="Centaur Pariah", map=1443, x=50.4, y=86.7, kind="NPC", source="CH"},
    [14348] = {id=14348, name="Earthcaller Franzahl", map=1452, x=54.0, y=90.4, kind="NPC", source="CH"},
    [14437] = {id=14437, name="Gorzeeki Wildeyes", map=1428, x=12.6, y=31.4, kind="NPC", source="CH"},
    [14470] = {id=14470, name="Impsy", map=1448, x=41.4, y=44.8, kind="NPC", source="CH"},
    [14508] = {id=14508, name="Short John Mithril", map=1434, x=29.6, y=47.4, kind="NPC", source="CH"},
    [14624] = {id=14624, name="Master Smith Burninate", map=1427, x=38.8, y=28.5, kind="NPC", source="CH"},
    [14628] = {id=14628, name="Evonice Sootsmoker", map=1427, x=38.4, y=27.7, kind="NPC", source="CH"},
    [14634] = {id=14634, name="Lookout Captain Lolo Longstriker", map=1427, x=37.7, y=26.6, kind="NPC", source="CH"},
    [14743] = {id=14743, name="Jhordy Lapforge", map=1446, x=52.3, y=26.9, kind="NPC", source="CH"},
    [15175] = {id=15175, name="Khur Hornstriker", map=1451, x=48.7, y=37.0, kind="NPC", source="CH"},
    [15194] = {id=15194, name="Hermit Ortell", map=1451, x=67.0, y=69.6, kind="NPC", source="CH"},
    [249235] = {id=249235, name="Kaylaena Springwhisper", map=2482, x=60.1, y=61.2, kind="NPC", source="CH"},
    [257281] = {id=257281, name="Sos'mol", map=1416, x=38.4, y=61.1, kind="NPC", source="CH"},
    [257282] = {id=257282, name="Alan Sneeks", map=1416, x=30.6, y=61.0, kind="NPC", source="CH"},
    [257296] = {id=257296, name="Muggol Breezebeard", map=1417, x=48.7, y=55.8, kind="NPC", source="CH"},
    [257304] = {id=257304, name="Alyce", map=1417, x=34.0, y=23.3, kind="NPC", source="CH"},
    [257315] = {id=257315, name="Ash'alari", map=1440, x=60.2, y=72.7, kind="NPC", source="CH"},
    [257316] = {id=257316, name="Cowardly Peon", map=1440, x=78.5, y=68.9, kind="NPC", source="CH"},
    [257317] = {id=257317, name="Grembly", map=1440, x=82.1, y=51.0, kind="NPC", source="CH"},
    [257322] = {id=257322, name="Murache", map=1440, x=64.8, y=80.2, kind="NPC", source="CH"},
    [257425] = {id=257425, name="Ziv'al", map=1447, x=52.53, y=22.05, kind="NPC", source="QDB"},
    [257429] = {id=257429, name="Furious Shadowforge Digger", map=1418, x=44.4, y=11.4, kind="NPC", source="CH"},
    [257437] = {id=257437, name="Garyanne Fleezlebop", map=1418, x=67.7, y=51.7, kind="NPC", source="CH"},
    [257673] = {id=257673, name="Ugkragg", map=1428, x=38.4, y=35.4, kind="NPC", source="CH"},
    [257743] = {id=257743, name="Hastings", map=1430, x=47.0, y=75.3, kind="NPC", source="CH"},
    [257750] = {id=257750, name="Calliard", map=1430, x=48.0, y=68.2, kind="NPC", source="CH"},
    [258908] = {id=258908, name="Noruu", map=2482, x=68.73, y=48.01, kind="NPC", source="QDB"},
    [261928] = {id=261928, name="Webbed Mudsnout Gnoll", map=1424, x=62.4, y=69.2, kind="NPC", source="CH"},
    [261932] = {id=261932, name="Gorgrash", map=1424, x=80.0, y=48.5, kind="NPC", source="CH"},
    [261961] = {id=261961, name="Hekshi", map=1434, x=50.7, y=19.3, kind="NPC", source="CH"},
    [261992] = {id=261992, name="Injured Soldier", map=1423, x=63.0, y=43.3, kind="NPC", source="CH"},
    [261998] = {id=261998, name="Cenarion Hold Berserker", map=1451, x=56.45, y=36.28, kind="NPC", source="QDB"},
    [262016] = {id=262016, name="Fallen Adventurer", map=1422, x=38.2, y=72.4, kind="NPC", source="CH"},
    [262024] = {id=262024, name="Kirala Fairgrass", map=1422, x=59.6, y=53.2, kind="NPC", source="CH"},
    [262033] = {id=262033, name="Suspicious Adventurer", map=1422, x=65.74, y=76.1, kind="NPC", source="CH"},
    [262041] = {id=262041, name="Bor'dorc", map=1452, x=64.8, y=33.2, kind="NPC", source="CH"},
    [262044] = {id=262044, name="Zelizax", map=1452, x=57.6, y=88.1, kind="NPC", source="CH"},
    [262072] = {id=262072, name="The Ravenous", map=1445, x=54.0, y=56.5, kind="NPC", source="CH"},
    [262143] = {id=262143, name="Scout Raroul", map=1444, x=72.4, y=52.5, kind="NPC", source="CH"},
    [262284] = {id=262284, name="Spek", map=2548, x=76.9, y=54.1, kind="NPC", source="CH"},
    [262294] = {id=262294, name="Durganon", map=1427, x=41.0, y=58.4, kind="NPC", source="CH"},
    [262306] = {id=262306, name="Mukomonji", map=1435, x=62.4, y=52.9, kind="NPC", source="CH"},
    [262379] = {id=262379, name="Bullets Bigblast", map=1435, x=70.1, y=41.7, kind="NPC", source="CH"},
    [262388] = {id=262388, name="Juo", map=1425, x=80.1, y=55.4, kind="NPC", source="CH"},
    [270919] = {id=270919, name="Ugbert", map=1445, x=40.8, y=28.0, kind="NPC", source="CH"},
    [619030] = {id=619030, name="Scorched Dwarf", map=1428, x=84.37, y=26.83, kind="Object", source="QDB"},
    [642320] = {id=642320, name="Battered Trunk", map=1431, x=26.3, y=36.2, kind="Object", source="CH"},
    [642497] = {id=642497, name="An Old Tombstone", map=1422, x=49.9, y=77.5, kind="Object", source="CH"},
}
-- Writ item, quest, tier, profession, objective item, count, name, stop, verification.
local add = W.register
add(264011, 94004, "Journeyman", "Alchemy", 3391, 1, "Elixir of Ogre's Strength", 257281, "Client cache")
add(264012, 94212, "Journeyman", "Alchemy", 3383, 1, "Elixir of Wisdom", 257296, "Client cache")
add(264013, 94213, "Journeyman", "Alchemy", 3385, 1, "Lesser Mana Potion", 257315, "Client cache")
add(264014, 94214, "Journeyman", "Alchemy", 6048, 1, "Shadow Protection Potion", 3134, "Client cache")
add(264015, 94215, "Journeyman", "Alchemy", 5634, 1, "Free Action Potion", 261928, "Client cache")
add(264016, 94216, "Journeyman", "Alchemy", 3390, 1, "Elixir of Lesser Agility", 4201, "Client cache")
add(264017, 94217, "Journeyman", "Alchemy", 3388, 1, "Lesser Troll's Blood Elixir", 14508, "Client cache")
add(264018, 94218, "Journeyman", "Alchemy", 8951, 1, "Elixir of Defense", 4720, "Client cache")
add(264019, 94219, "Journeyman", "Alchemy", 5996, 1, "Draught of Water Breathing", 8305, "Client cache")
add(264020, 94220, "Journeyman", "Blacksmithing", 5540, 1, "Pearl-Handled Dagger", 257282, "Client cache")
add(264021, 94221, "Journeyman", "Blacksmithing", 11128, 1, "Golden Rod", 257296, "Client cache")
add(264022, 94222, "Journeyman", "Blacksmithing", 5541, 1, "Iridescent Hammer", 257316, "Client cache")
add(264023, 94223, "Journeyman", "Blacksmithing", 15869, 1, "Silver Skeleton Key", 642320, "Client cache")
add(264024, 94224, "Journeyman", "Blacksmithing", 3491, 1, "Heavy Bronze Mace", 261932, "Client cache")
add(264025, 94225, "Journeyman", "Blacksmithing", 2865, 1, "Rough Bronze Leggings", 4201, "Client cache")
add(264026, 94226, "Journeyman", "Blacksmithing", 3485, 1, "Green Iron Gauntlets", 2501, "Client cache")
add(264027, 94227, "Journeyman", "Blacksmithing", 3848, 1, "Big Bronze Knife", 6626, "Client cache")
add(264028, 94228, "Journeyman", "Blacksmithing", 3484, 1, "Green Iron Boots", 8305, "Client cache")
add(264029, 94229, "Journeyman", "Engineering", 5507, 1, "Ornate Spyglass", 257282, "Client cache")
add(264030, 94230, "Journeyman", "Engineering", 4384, 1, "Explosive Sheep", 257304, "Client cache")
add(264031, 94231, "Journeyman", "Engineering", 4383, 1, "Moonsight Rifle", 257317, "Client cache")
add(264032, 94232, "Journeyman", "Engineering", 4381, 1, "Minor Recombobulator", 3134, "Client cache")
add(264033, 94233, "Journeyman", "Engineering", 6712, 1, "Practice Lock", 261932, "Client cache")
add(264034, 94234, "Journeyman", "Engineering", 4373, 1, "Shadow Goggles", 4201, "Client cache")
add(264035, 94235, "Journeyman", "Engineering", 7506, 1, "Gnomish Universal Remote", 7853, "Client cache")
add(264036, 94236, "Journeyman", "Engineering", 4380, 1, "Big Bronze Bomb", 4706, "Client cache")
add(264037, 94237, "Journeyman", "Engineering", 8069, 200, "Crafted Solid Shot", 8305, "Client cache")
add(264038, 94238, "Journeyman", "Leatherworking", 18662, 1, "Heavy Leather Ball", 257281, "Client cache")
add(264039, 94239, "Journeyman", "Leatherworking", 5958, 1, "Fine Leather Pants", 257304, "Client cache")
add(264040, 94240, "Journeyman", "Leatherworking", 7349, 1, "Herbalist's Gloves", 257322, "Client cache")
add(264041, 94241, "Journeyman", "Leatherworking", 2317, 1, "Dark Leather Tunic", 3134, "Client cache")
add(264042, 94242, "Journeyman", "Leatherworking", 7358, 1, "Pilferer's Gloves", 3536, "Client cache")
add(264043, 94243, "Journeyman", "Leatherworking", 7371, 1, "Heavy Quiver", 4201, "Client cache")
add(264044, 94244, "Journeyman", "Leatherworking", 4252, 1, "Dark Leather Shoulders", 2663, "Client cache")
add(264045, 94245, "Journeyman", "Leatherworking", 4254, 1, "Barbaric Gloves", 4496, "Client cache")
add(264046, 94246, "Journeyman", "Leatherworking", 7284, 1, "Red Whelp Gloves", 8305, "Client cache")
add(264047, 94247, "Journeyman", "Tailoring", 5766, 1, "Lesser Wizard's Robe", 257282, "Client cache")
add(264048, 94248, "Journeyman", "Tailoring", 6263, 1, "Blue Overalls", 257304, "Client cache")
add(264049, 94249, "Journeyman", "Tailoring", 7048, 1, "Azure Silk Hood", 257316, "Client cache")
add(264050, 94250, "Journeyman", "Tailoring", 4245, 1, "Small Silk Pack", 3134, "Client cache")
add(264051, 94251, "Journeyman", "Tailoring", 4317, 1, "Phoenix Pants", 6176, "Client cache")
add(264052, 94252, "Journeyman", "Tailoring", 4313, 1, "Red Woolen Boots", 4201, "Client cache")
add(264053, 94253, "Journeyman", "Tailoring", 10048, 1, "Colorful Kilt", 261961, "Client cache")
add(264054, 94254, "Journeyman", "Tailoring", 6264, 1, "Greater Adept's Robe", 6548, "Client cache")
add(264055, 94255, "Journeyman", "Tailoring", 4321, 1, "Spider Silk Slippers", 8305, "Client cache")
add(264056, 94256, "Expert", "Alchemy", 6050, 1, "Frost Protection Potion", 2921, "Client cache")
add(264057, 94257, "Expert", "Alchemy", 3823, 1, "Lesser Invisibility Potion", 13717, "Client cache")
add(264058, 94258, "Expert", "Alchemy", 4623, 1, "Lesser Stoneshield Potion", 4503, "Client cache")
add(264059, 94259, "Expert", "Alchemy", 6052, 1, "Nature Protection Potion", 10922, "Client cache")
add(264060, 94260, "Expert", "Alchemy", 10592, 1, "Catseye Draught", 262143, "Client cache")
add(264061, 94261, "Expert", "Alchemy", 5633, 1, "Great Rage Potion", 11802, "Client cache")
add(264062, 94262, "Expert", "Alchemy", 3827, 1, "Mana Potion", 262284, "Client cache")
add(264063, 94263, "Expert", "Alchemy", 6049, 1, "Fire Protection Potion", 262294, "Client cache")
add(264064, 94264, "Expert", "Alchemy", 3824, 1, "Shadow Oil", 262306, "Client cache")
add(264065, 94265, "Expert", "Alchemy/Engineering", 9061, 1, "Goblin Rocket Fuel", 5594, "Client cache")
add(264066, 94266, "Expert", "Alchemy", 8949, 1, "Elixir of Agility", 262388, "Client cache")
add(264067, 94267, "Expert", "Alchemy", 9144, 1, "Wildvine Potion", 9272, "Client cache")
add(264068, 94268, "Expert", "Blacksmithing", 7922, 1, "Steel Plate Helm", 257429, "Client cache")
add(264069, 94269, "Expert", "Engineering", 9060, 1, "Inlaid Mithril Cylinder", 11438, "Client cache")
add(264070, 94270, "Expert", "Blacksmithing", 6041, 1, "Steel Weapon Chain", 270919, "Client cache")
add(264071, 94271, "Expert", "Blacksmithing", 7928, 1, "Ornate Mithril Shoulders", 10921, "Client cache")
add(264072, 94272, "Expert", "Blacksmithing", 7942, 1, "Blue Glittering Axe", 262143, "Client cache")
add(264073, 94273, "Expert", "Blacksmithing", 3853, 1, "Moonsteel Broadsword", 12024, "Client cache")
add(264074, 94274, "Expert", "Blacksmithing", 3837, 1, "Golden Scale Coif", 262284, "Client cache")
add(264075, 94275, "Expert", "Blacksmithing", 7964, 1, "Solid Sharpening Stone", 14624, "Client cache")
add(264076, 94276, "Expert", "Blacksmithing", 7943, 1, "Wicked Mithril Blade", 262306, "Client cache")
add(264077, 94277, "Expert", "Blacksmithing", 11144, 1, "Truesilver Rod", 7408, "Client cache")
add(264078, 94278, "Expert", "Blacksmithing", 9366, 1, "Golden Scale Gauntlets", 7801, "Client cache")
add(264079, 94279, "Expert", "Blacksmithing", 7941, 1, "Heavy Mithril Axe", 9619, "Client cache")
add(264080, 94280, "Expert", "Engineering", 4396, 1, "Mechanical Dragonling", 257437, "Client cache")
add(264081, 94281, "Expert", "Engineering", 4392, 1, "Advanced Target Dummy", 11438, "Client cache")
add(264082, 94282, "Expert", "Engineering", 4393, 1, "Craftsman's Monocle", 262072, "Client cache")
add(264083, 94283, "Expert", "Engineering", 4395, 1, "Goblin Land Mine", 11019, "Client cache")
add(264084, 94284, "Expert", "Engineering", 10501, 1, "Catseye Ultra Goggles", 262143, "Client cache")
add(264085, 94285, "Expert", "Engineering", 10560, 1, "Unstable Trigger", 12029, "Client cache")
add(264086, 94286, "Expert", "Engineering", 4852, 1, "Flash Bomb", 262284, "Client cache")
add(264087, 94287, "Expert", "Engineering", 10500, 1, "Fire Goggles", 262294, "Client cache")
add(264088, 94288, "Expert", "Engineering", 10514, 1, "Mithril Frag Bomb", 262379, "Client cache")
add(264089, 94289, "Expert", "Engineering", 10498, 1, "Gyromatic Micro-Adjuster", 14743, "Client cache")
add(264090, 94290, "Expert", "Engineering", 11590, 1, "Mechanical Repair Kit", 5634, "Client cache")
add(264091, 94291, "Expert", "Engineering", 16005, 1, "Dark Iron Bomb", 3000, "Client cache")
add(264092, 94292, "Expert", "Leatherworking", 8174, 1, "Comfortable Leather Hat", 2888, "Client cache")
add(264093, 94293, "Expert", "Leatherworking", 5965, 1, "Guardian Cloak", 11863, "Client cache")
add(264094, 94294, "Expert", "Leatherworking", 7378, 1, "Dusky Bracers", 262072, "Client cache")
add(264095, 94295, "Expert", "Leatherworking", 8214, 1, "Wild Leather Helmet", 10924, "Client cache")
add(264096, 94296, "Expert", "Leatherworking", 8210, 1, "Wild Leather Shoulders", 262143, "Client cache")
add(264097, 94297, "Expert", "Leatherworking", 8217, 1, "Quickdraw Quiver", 12029, "Client cache")
add(264098, 94298, "Expert", "Leatherworking", 7391, 1, "Swift Boots", 262284, "Client cache")
add(264099, 94299, "Expert", "Leatherworking", 8192, 1, "Nightscape Shoulders", 14628, "Client cache")
add(264100, 94300, "Expert", "Leatherworking", 8201, 1, "Big Voodoo Mask", 262306, "Client cache")
add(264101, 94301, "Expert", "Leatherworking", 8200, 1, "Big Voodoo Robe", 8579, "Client cache")
add(264102, 94302, "Expert", "Leatherworking", 8189, 1, "Turtle Scale Breastplate", 262388, "Client cache")
add(264103, 94303, "Expert", "Leatherworking", 8218, 1, "Thick Leather Ammo Pouch", 12959, "Client cache")
add(264104, 94304, "Expert", "Tailoring", 10050, 1, "Mageweave Bag", 2817, "Client cache")
add(264105, 94305, "Expert", "Tailoring", 10023, 1, "Shadoweave Gloves", 13656, "Client cache")
add(264106, 94306, "Expert", "Tailoring", 7063, 1, "Crimson Silk Robe", 6546, "Client cache")
add(264107, 94307, "Expert", "Tailoring", 10004, 1, "Shadoweave Robe", 9116, "Client cache")
add(264108, 94308, "Expert", "Tailoring", 22246, 1, "Enchanted Mageweave Pouch", 14470, "Client cache")
add(264109, 94309, "Expert", "Tailoring", 4329, 1, "Star Belt", 11795, "Client cache")
add(264110, 94310, "Expert", "Tailoring", 9998, 1, "Black Mageweave Vest", 262284, "Client cache")
add(264111, 94311, "Expert", "Tailoring", 10009, 1, "Red Mageweave Pants", 14634, "Client cache")
add(264112, 94312, "Expert", "Tailoring", 10052, 1, "Orange Martial Shirt", 262379, "Client cache")
add(264113, 94313, "Expert", "Tailoring", 10008, 1, "White Bandit Mask", 6568, "Client cache")
add(264114, 94314, "Expert", "Tailoring", 10042, 1, "Cindercloth Robe", 5598, "Client cache")
add(264115, 94315, "Expert", "Tailoring", 7061, 1, "Earthen Silk Belt", 9273, "Client cache")
add(264116, 94316, "Artisan", "Alchemy", 9224, 1, "Potion of Demonslaying", 8379, "Client cache")
add(264117, 94317, "Artisan", "Alchemy", 12190, 1, "Dreamless Sleep Potion", 7363, "Client cache")
add(264118, 94318, "Artisan", "Alchemy", 13457, 1, "Greater Fire Protection Potion", 14437, "Client cache")
add(264119, 94319, "Artisan", "Alchemy", 9233, 1, "Draught of Detect Demon", 257743, "Client cache")
add(264120, 94320, "Artisan", "Alchemy", 9088, 1, "Gift of Arthas", 11706, "Client cache")
add(264121, 94321, "Artisan", "Alchemy", 13513, 1, "Flask of Chromatic Resistance", 14348, "Client cache")
add(264122, 94322, "Artisan", "Alchemy", 3387, 1, "Limited Invulnerability Potion", 11805, "Client cache")
add(264123, 94323, "Artisan", "Alchemy", 18253, 1, "Major Rejuvenation Potion", 262024, "Client cache")
add(264124, 94324, "Artisan", "Alchemy", 246948, 1, "Distilled Firewater", 262041, "Wowhead 94324")
add(264125, 94325, "Artisan", "Blacksmithing", 12417, 1, "Radiant Circlet", 11705, "Client cache")
add(264126, 94326, "Artisan", "Blacksmithing", 12416, 1, "Radiant Belt", 7363, "Client cache")
add(264127, 94327, "Artisan", "Blacksmithing", 7929, 1, "Orcish War Leggings", 257673, "Client cache")
add(264128, 94328, "Artisan", "Blacksmithing", 7969, 1, "Mithril Spurs", 257750, "Client cache")
add(264129, 94329, "Artisan", "Blacksmithing", 12422, 1, "Imperial Plate Chest", 261992, "Client cache")
add(264130, 94330, "Artisan", "Blacksmithing", 20549, 1, "Darkrune Gauntlets", 14348, "Client cache")
add(264131, 94331, "Artisan", "Blacksmithing", 12775, 1, "Huge Thorium Battleaxe", 261998, "Client cache")
add(264132, 94332, "Artisan", "Blacksmithing", 15872, 1, "Arcanite Skeleton Key", 262033, "Client cache")
add(264133, 94333, "Artisan", "Blacksmithing", 7947, 1, "Ebon Shiv", 11185, "Client cache")
add(264134, 94334, "Artisan", "Engineering", 16023, 1, "Masterwork Target Dummy", 11705, "Client cache")
add(264135, 94335, "Artisan", "Engineering", 10504, 1, "Green Lens", 7363, "Client cache")
add(264136, 94336, "Artisan", "Engineering", 15996, 1, "Lifelike Mechanical Toad", 257673, "Client cache")
add(264137, 94337, "Artisan", "Engineering", 18645, 1, "Gnomish Alarm-O-Bot", 257743, "Client cache")
add(264138, 94338, "Artisan", "Engineering", 18587, 1, "Goblin Jumper Cables XL", 11038, "Client cache")
add(264139, 94339, "Artisan", "Engineering", 18232, 1, "Field Repair Bot 74A", 249235, "Client cache")
add(264140, 94340, "Artisan", "Engineering", 18631, 1, "Truesilver Transformer", 15175, "Client cache")
add(264141, 94341, "Artisan", "Engineering", 10548, 1, "Sniper Scope", 262033, "Client cache")
add(264142, 94342, "Artisan", "Engineering", 21277, 1, "Tranquil Mechanical Yeti", 10305, "Client cache")
add(264143, 94343, "Artisan", "Leatherworking", 15087, 1, "Wicked Leather Pants", 257425, "Client cache")
add(264144, 94344, "Artisan", "Leatherworking/Tailoring", 18258, 1, "Gordok Ogre Suit", 7363, "Client cache")
add(264145, 94345, "Artisan", "Leatherworking", 15053, 1, "Volcanic Breastplate", 619030, "Client cache")
add(264146, 94346, "Artisan", "Leatherworking", 15094, 1, "Runic Leather Headband", 257743, "Client cache")
add(264147, 94347, "Artisan", "Leatherworking", 15084, 1, "Wicked Leather Bracers", 11536, "Client cache")
add(264148, 94348, "Artisan", "Leatherworking", 15075, 1, "Chimeric Vest", 14348, "Client cache")
add(264149, 94349, "Artisan", "Leatherworking", 15080, 1, "Heavy Scorpid Helm", 12956, "Client cache")
add(264150, 94350, "Artisan", "Leatherworking", 15092, 1, "Runic Leather Bracers", 262016, "Client cache")
add(264151, 94351, "Artisan", "Leatherworking", 15071, 1, "Frostsaber Boots", 11183, "Client cache")
add(264152, 94352, "Artisan", "Tailoring", 14130, 1, "Wizardweave Turban", 11707, "Client cache")
add(264153, 94353, "Artisan", "Tailoring", 14046, 1, "Runecloth Bag", 7363, "Client cache")
add(264154, 94354, "Artisan", "Tailoring", 13864, 1, "Runecloth Boots", 14437, "Client cache")
add(264155, 94355, "Artisan", "Tailoring", 10036, 1, "Tuxedo Jacket", 257743, "Client cache")
add(264156, 94356, "Artisan", "Tailoring", 14108, 1, "Felcloth Boots", 11140, "Client cache")
add(264157, 94357, "Artisan", "Tailoring", 22251, 1, "Cenarion Herb Bag", 258908, "Client cache")
add(264158, 94358, "Artisan", "Tailoring", 10025, 1, "Shadoweave Mask", 15194, "Client cache")
add(264159, 94359, "Artisan", "Tailoring", 14141, 1, "Ghostweave Vest", 642497, "Client cache")
add(264160, 94360, "Artisan", "Tailoring", 21340, 1, "Soul Pouch", 262044, "Client cache")
