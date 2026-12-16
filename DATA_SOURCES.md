# Catalog audit · 16 December 2026

## Coverage

| Check | Result |
| --- | --- |
| Distinct writ items, quests and requested items | 150 each |
| Journeyman / Expert / Artisan | 45 / 60 / 45 |
| Objective item IDs and initiating writ IDs | 150 matched between the licensed catalog and installed QuestieDB 1.1.15 |
| Writ and item counts | 149 matched local Forever quest-cache ID and count pairs. The remaining quest, 94324, matched Wowhead. |
| Quantities | 149 require one crafted item. 94237 requires 200 Crafted Solid Shot. Each needs one writ. |
| Faction reputation | All 150 quest IDs matched both sets of QuestieDB Forever reward corrections. No separate faction writ quest IDs found. |
| Destinations | 150 assigned to 103 distinct stops in 30 zones, including three object turn-ins |
| Locations confirmed by this project's live turn-ins | 0. All are reference positions. |
| Verified tier minimums / post-patch population means | 0 / 0. All three published ceilings are available. |

These checks verify the catalog's core mappings. They do not establish current auction availability or independent field verification of each NPC. The client cache and external addon files were read locally and are not distributed. The database contains no character or account data. The last independent quantity check was [Distilled Firewater](https://www.wowhead.com/forever/quest=94324/). [Crafted Solid Shot](https://www.wowhead.com/forever/quest=94237/) also confirms the exceptional quantity and the requirement to possess the writ. Check the actual quest before assuming a missing accepted writ was consumed.

## Game rules

- [Blizzard's December 8 hotfixes](https://worldofwarcraft.blizzard.com/en-us/news/24315281/wow-forever-hotfixes-december-8-2026) and [December 15 rollup](https://us.forums.blizzard.com/en/wow/t/wow-forever-hotfixes-december-15-2026/2403040) describe one completion per quest, the tier rewards, the new Expert and Artisan levels and Special Deliveries. The later material reviewed did not supersede these values. Older database defaults and guides may reflect the previous rules.
- [Wowhead writ guide](https://www.wowhead.com/forever/guide/professions/craftsmans-writs-overview-recipes-rewards) and [Journeyman item](https://www.wowhead.com/forever/item=264037/). Gate on writ item levels 10, 20 and 35. Base reputation is 175, 225 and 300. No profession check is applied. A player can buy the requested item.
- [Journeyman](https://www.wowhead.com/forever/item=284584/), [Expert](https://www.wowhead.com/forever/item=284585/) and [Artisan](https://www.wowhead.com/forever/item=284586/) Coin Pouches. Caps in copper are 10000, 25000 and 60000. Mixed-era reports and scaled old averages do not establish a new distribution. Nearby gold events cannot uniquely identify their source.
- [Alliance](https://everlookdb.com/quest/100362/special-deliveries) and [Horde](https://everlookdb.com/quest/100363/special-deliveries) quests after [100360](https://everlookdb.com/quest/100360/youre-hired) or [100361](https://everlookdb.com/quest/100361/youre-hired). Accept Special Deliveries and let the game report retroactive progress. At three credits include its base 4,000 once. Bonus buffs are not projected on that one-time award.
- Local client Wow.exe 1.60.1.71427. Multiple installed TOCs match 16001. Questie Forever faction labels identify 2586 Alliance and 2587 Horde. Its reputation module provides a reference for Legacy tree 45 and spell 1225485, 2% per Diplomat rank. Writ Planner independently queries the active node and floors the adjusted base once.

## Data provenance and license

[Craftman's Helper](https://github.com/emsw0rth/craftmanshelper) 2.9.0, Copyright (C) 2026 Emsworth, [GPLv3](https://github.com/emsw0rth/craftmanshelper/blob/main/LICENSE.md). Adapted the factual records in Writs.lua (blob 7ea23d353579f458d8576a5d408e1782e3c897cf) and TurnIns.lua (e219b47df7ba0f8fcd3d5f42954a6978ded09b45). Its sources include Wowhead, QuestieDB and contributed sightings. Changed schema and added objective checks, map grouping, object IDs, missing links and destination data on 16 December 2026. CH in the file indicates an upstream location.

[QuestieDB](https://github.com/Questie/QuestieDB) 1.1.15, build 8495a119bb78f3eddcffe5d4557794247396566b, and [Questie](https://github.com/Questie/Questie) 12.20.0. The installed license allows GPLv3 reuse and notes historical contributor uncertainty. See the upstream LICENSE.md and this project's NOTICE.txt. No logos, libraries or application code were imported. The local objective and recipient fields were compared with the catalog, and ten missing quest-to-stop links filled. QDB labels seven additional reference positions. [Huge Thorium Battleaxe](https://www.wowhead.com/forever/quest=94331/), [Volcanic Breastplate](https://www.wowhead.com/forever/quest=94345/) and [Arcanite Skeleton Key](https://www.wowhead.com/forever/quest=94332/) provide further spot checks. Some NPCs such as Noruu can appear at several positions.

## Runtime API checks

The installed [Auctionator](https://www.curseforge.com/wow/addons/auctionator) build 359 includes 16001. Reviewed Source/API/v1, Source/Search/Advanced.lua and both RegisterForDBUpdate variants. Public calls take caller ID WritPlanner. Age is in days and can be unavailable. ConvertToSearchString accepts searchString, isExact and quantity. CreateShoppingList replaces a matching name and may search on creation. MultiSearchExact needs an open AH. Only supported v1 functions are used. The adapter never reads other addons' SavedVariables.

The client probes C_QuestLog completion, log index, readiness and objectives, C_Item counts, C_Reputation standing, C_Traits and native map APIs. Narrow legacy fallbacks are included. See the [WoW API reference](https://warcraft.wiki.gg/wiki/World_of_Warcraft_API). A slash command remains available if an optional provider is missing.

For behavior comparisons only, reviewed listings for [Craftsman Forever](https://www.curseforge.com/wow/addons/craftsmanforever), [WritHelper](https://www.curseforge.com/wow/addons/writhelper), [WritPath](https://www.curseforge.com/wow/addons/writpath), [Writ Market Helper](https://www.curseforge.com/wow/addons/writ-market-helper) and [Writ Scout](https://www.curseforge.com/wow/addons/writ-scout). No code or data from these listings was included.
## 0.2.0 additions

[Special Deliveries](https://wowfwiki.com/wiki/Special_Deliveries) and [the quest and its faction counterpart](https://zephras.com/forever/enUS/quest/100362/) identify the separate camp return to Marcy Baker or Dokimi. Approximate coordinates are for orientation.

The character's open profession book supplies learned recipes and [recipe schematics](https://wowlua.dev/api/C_TradeSkillUI/GetRecipeSchematic). Use the minimum output and only [required reagent slots](https://braden1996.github.io/wow-forever-luau-types/api/structures/CraftingReagentSlotSchematic/) with one unambiguous item. No recipe contents are shipped. The pouch observer uses local bag and money events and an optional secure post-hook. Its client behavior is still subject to live verification.
