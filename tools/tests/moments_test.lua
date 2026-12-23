local W = dofile("tools/tests/wowstub.lua")
local ns, facts, handlers

local function load()
	W.now, W.units, W.combat, W.frames, W.timers, W.zone = 100, { player = { name = "Josh", guid = "P", hp = 100, max = 100 } }, false, {}, {}, "Duskwood"
	facts, handlers = {}, {}
	ns = {}
	function ns.Str(v) if issecretvalue(v) then return nil end return type(v) == "string" and v or nil end
	function ns.Num(v) if issecretvalue(v) then return nil end return tonumber(v) end
	function ns.Debug() end
	function ns.On(e, fn) handlers[e] = handlers[e] or {} table.insert(handlers[e], fn) return true end
	function ns.NewTale(f) facts[#facts + 1] = f end
	assert(loadfile("TallTales/Modules/Moments.lua"))("TallTales", ns)
end
local function fire(e, ...)
	for _, fn in ipairs(handlers[e] or {}) do fn(e, ...) end
	W.Fire(e, ...)
end
local function target(t) W.units.target = t fire("PLAYER_TARGET_CHANGED") end

LOOT_ITEM_SELF, LOOT_ITEM_SELF_MULTIPLE = "You receive loot: %s.", "You receive loot: %sx%d."
LOOT_ITEM_PUSHED_SELF, LOOT_ITEM_PUSHED_SELF_MULTIPLE = "You receive item: %s.", "You receive item: %sx%d."

-- test_death
load()
target({ name = "Stitches", guid = "S", enemy = true })
fire("PLAYER_REGEN_DISABLED")
fire("PLAYER_DEAD")
fire("PLAYER_DEAD")
assert(#facts == 1 and facts[1].kind == "death" and facts[1].zone == "Duskwood" and facts[1].foe == "Stitches")
fire("PLAYER_REGEN_ENABLED")
W.now = 700
W.units.target = nil
fire("PLAYER_DEAD")
assert(#facts >= 2 and facts[#facts].foe == nil, "stale enemy not named")

-- test_escape
local function escape(hp, dead)
	load()
	W.units.player.hp, W.units.player.dead = hp, dead
	fire("PLAYER_REGEN_ENABLED")
	return facts[1]
end
assert(escape(14).kind == "escape" and escape(14).hp == 14)
assert(escape(14.9).hp == 14)
assert(not escape(15) and not escape(0, true))
W.secret[7] = true
assert(not escape(7))
W.secret = {}

-- test_foe
local function elite(guid, name, class) return { name = name or "Old Murk", guid = guid, class = class or "elite", enemy = true } end
load()
target(elite("E1"))
fire("PARTY_KILL", "P", "E1")
W.units.target.dead = true
fire("UNIT_HEALTH", "target")
assert(#facts == 1 and facts[1].kind == "foe" and facts[1].foe == "Old Murk" and facts[1].rank == "elite")
target(elite("E2"))
fire("PARTY_KILL", "P", "E2")
assert(#facts == 1, "one per name per session")
W.units.pet = { name = "Imp", guid = "PET" }
target(elite("R1", "Mor'Ladim", "rare"))
fire("PARTY_KILL", "PET", "R1")
assert(#facts == 2)
target(elite("R2", "Other", "rare"))
fire("PARTY_KILL", "SOMEONE", "R2")
assert(#facts == 2)
target(elite("N1", "Boar", "normal"))
fire("PARTY_KILL", "P", "N1")
W.secret["R3"] = true
target(elite("R3", "Hidden", "rare"))
fire("PARTY_KILL", "P", "R3")
assert(#facts == 2)
W.secret = {}

-- test_world_boss
load()
target(elite("W1", "Azuregos", "worldboss"))
W.units.target.dead = true
fire("UNIT_HEALTH", "target")
fire("BOSS_KILL", 1, "Azuregos")
assert(#facts == 1 and facts[1].kind == "boss" and facts[1].foe == "Azuregos")

-- test_boss
load()
fire("ENCOUNTER_START", 1, "Hogger")
target(elite("B1", "Hogger"))
fire("PARTY_KILL", "P", "B1")
assert(#facts == 0, "an encounter boss is not also a great foe")
fire("ENCOUNTER_END", 1, "Hogger", 1, 5, 1)
fire("BOSS_KILL", 1, "Hogger")
assert(#facts == 1 and facts[1].kind == "boss" and facts[1].foe == "Hogger")
load()
fire("ENCOUNTER_END", 2, "VanCleef", 1, 5, 0)
assert(#facts == 0)

-- test_treasure
local function loot(id, q, who, guid)
	W.quality[id] = q
	fire("CHAT_MSG_LOOT", "You receive loot: |cff0070dd|Hitem:" .. id .. "::|h[Night Reaver]|h|r.", who, "", "", "", "", 0, 0, "", 0, 0, guid)
end
load()
loot("1", 3, "Josh", "P")
assert(#facts == 1 and facts[1].kind == "treasure" and facts[1].item == "Night Reaver" and facts[1].zone == "Duskwood")
load()
loot("2", 2, "Josh", "P")
loot("3", 4, "Bob-Realm", "OTHER")
assert(#facts == 0)
load()
loot("4", nil, "Josh", "P")
W.quality["4"] = 3
W.timers[1]()
assert(#facts == 1, "retries until the item is known")

-- only real loot lines count
load()
local function line(text, id)
	W.quality[id] = 3
	fire("CHAT_MSG_LOOT", text:format("|cff0070dd|Hitem:" .. id .. "::|h[Night Reaver]|h|r"), "Josh", "", "", "", "", 0, 0, "", 0, 0, "P")
end
line("You create: %s.", "10")
line("You have selected Need for: %s", "11")
assert(#facts == 0, "crafting and rolls are not loot")
line("You receive item: %s.", "12")
line("You receive loot: %sx2.", "13")
assert(#facts == 2)

-- a bystander gets no tale, and a boss is told once
load()
target(elite("X1", "Mor'Ladim", "rare"))
W.units.target.dead = true
fire("UNIT_HEALTH", "target")
assert(#facts == 0, "not in the fight")
load()
W.combat = true
target(elite("X2", "Mor'Ladim", "rare"))
W.units.target.dead, W.units.target.tapped = true, true
fire("UNIT_HEALTH", "target")
assert(#facts == 0, "someone else's kill")
W.units.target.dead, W.units.target.tapped = false, false
target(elite("X3", "Mor'Ladim", "rare"))
W.units.target.dead = true
fire("UNIT_HEALTH", "target")
assert(#facts == 1)
load()
W.combat = true
fire("ENCOUNTER_START", 1, "Hogger")
target(elite("B2", "Hogger"))
fire("ENCOUNTER_END", 1, "Hogger", 1, 5, 1)
W.units.target.dead = true
fire("UNIT_HEALTH", "target")
assert(#facts == 1 and facts[1].kind == "boss", "boss told twice")

-- titles
load()
ns.db = {}
local function titles() fire("QUEST_TURNED_IN", 1) for _, f in ipairs(W.timers) do f() end W.timers = {} end
LoremasterForeverCharDB = nil
titles()
assert(#facts == 0 and ns.db.titlesSeen == nil, "no addon, nothing happens")
LoremasterForeverCharDB = { titles = {} }
titles()
assert(ns.db.titlesSeen == nil, "wait for their first scan")
LoremasterForeverCharDB = { seeded = true, titles = { ["zone:a"] = { text = "Westfall Loremaster" } } }
titles()
assert(#facts == 0 and ns.db.titlesSeen["zone:a"], "old titles recorded silently")
LoremasterForeverCharDB.titles["zone:b"] = { text = "Duskwood Loremaster" }
LoremasterForeverCharDB.titles.junk = true
titles()
titles()
assert(#facts == 1 and facts[1].kind == "title" and facts[1].title == "Duskwood Loremaster")

-- test_level
load()
fire("PLAYER_LEVEL_UP", 12)
assert(#facts == 1 and facts[1].kind == "level" and facts[1].level == 12)
print("OK")
