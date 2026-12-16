local _, W = ...
W.version = "0.2.1"
W.dataVersion = "2026-12-16.1"
W.tiers = {"Journeyman", "Expert", "Artisan"}
-- Only published upper bounds are known. No lower bound or prior mean.
W.rewards = {
    Journeyman = {rep=175, level=10, pouch=284584, max=10000},
    Expert = {rep=225, level=20, pouch=284585, max=25000},
    Artisan = {rep=300, level=35, pouch=284586, max=60000},
}
W.factions = {
    Alliance = {id=2586, name="Azeroth Commerce Authority", special=100362, prerequisite=100360, contact="Marcy Baker", zone="Redridge Mountains", continent="Eastern Kingdoms", coords="9.7, 70.9"},
    Horde = {id=2587, name="Durotar Supply and Logistics", special=100363, prerequisite=100361, contact="Dokimi", zone="The Barrens", continent="Kalimdor", coords="50.1, 29.4"},
}
W.standings = {
    {"Hated",-42000}, {"Hostile",-6000}, {"Unfriendly",-3000}, {"Neutral",0},
    {"Friendly",3000}, {"Honored",9000}, {"Revered",21000}, {"Exalted",42000},
}
W.targets = {"Next","Friendly","Honored","Revered","Exalted","Custom"}
W.objectives = {"Upfront","Budget","Net","Profit","Travel","Balanced"}
W.modes = {"Expected","Conservative","Optimistic","Ignore"}
W.inventoryModes = {"Include","Ignore","Market"}
W.writs, W.byID, W.byQuest, W.itemNames = {}, {}, {}, {}
function W.register(id, q, tier, profession, item, qty, name, dest, proof, options)
    local t = W.rewards[tier]
    local r = {id=id, quest=q, tier=tier, profession=profession, item=item, qty=qty,
        name="Craftsman's Writ: "..name, label=name, level=t.level, base=t.rep,
        pouch=t.pouch, dest=dest, proof=proof, source="CH 2.9.0 / QDB 1.1.15"}
    for k,v in pairs(options or {}) do r[k]=v end
    W.writs[#W.writs+1]=r
    W.byID[id], W.byQuest[q]=r,r
    for _,qid in pairs(r.quests or {}) do W.byQuest[qid]=r end
    W.itemNames[id], W.itemNames[item]=r.name,name
end
