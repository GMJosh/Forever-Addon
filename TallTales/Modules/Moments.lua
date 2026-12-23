-- TallTales: notices tale-worthy moments and reports each as a fact
local addonName, ns = ...

local floor = math.floor
local GetTime = GetTime

local ESCAPE_UNDER = 15 -- percent health
local FOE_RANKS = { rare = true, rareelite = true, elite = true, worldboss = true }

local recent = {}      -- dedupe: key -> time seen
local toldFoes = {}    -- one great-foe tale per name per session
local watched = {}     -- guid -> { name, rank } for rare and elite targets
local enemy, enemyUntil -- last enemy of the current fight
local inEncounter = false
local combatEnded = -10 -- when the last fight finished

local function Recent(key, within)
	local now = GetTime()
	local last = recent[key]
	if last and now - last < within then
		return true
	end
	recent[key] = now
	return false
end

local function Zone()
	local zone = GetRealZoneText and ns.Str(GetRealZoneText())
	return zone ~= "" and zone or nil
end

local function Report(fact)
	fact.zone = Zone()
	ns.NewTale(fact)
end

local function Enemy()
	if enemy and (not enemyUntil or GetTime() < enemyUntil) then
		return enemy
	end
end

local function NoteTarget()
	if not UnitExists("target") then
		return
	end
	local canAttack = UnitCanAttack("player", "target")
	if (issecretvalue and issecretvalue(canAttack)) or not canAttack then
		return
	end
	local name, guid = ns.Str(UnitName("target")), ns.Str(UnitGUID("target"))
	if InCombatLockdown() and name then
		enemy, enemyUntil = name, nil
	end
	local rank = ns.Str(UnitClassification("target"))
	if guid and name and rank and FOE_RANKS[rank] then
		watched[guid] = { name = name, rank = rank }
	end
end

local function FoeDown(guid)
	local foe = watched[guid]
	if not foe then
		return
	end
	watched[guid] = nil
	if foe.rank == "worldboss" then
		if not Recent("boss:" .. foe.name, 15) then
			Report({ kind = "boss", foe = foe.name })
		end
	elseif not inEncounter and not toldFoes[foe.name]
		and not (recent["boss:" .. foe.name] and GetTime() - recent["boss:" .. foe.name] < 15) then
		toldFoes[foe.name] = true
		Report({ kind = "foe", foe = foe.name, rank = foe.rank })
	end
end

ns.On("PLAYER_TARGET_CHANGED", NoteTarget)

ns.On("PLAYER_REGEN_DISABLED", function()
	enemy, enemyUntil = nil, nil
	NoteTarget()
	if UnitExists("target") then
		local canAttack = UnitCanAttack("player", "target")
		if not (issecretvalue and issecretvalue(canAttack)) and canAttack then
			enemy = ns.Str(UnitName("target"))
		end
	end
end)

ns.On("PLAYER_REGEN_ENABLED", function()
	local foe = Enemy()
	combatEnded = GetTime()
	enemyUntil = GetTime() + 5 -- a death can be reported just after combat ends
	inEncounter = false
	local dead = UnitIsDeadOrGhost("player")
	if (issecretvalue and issecretvalue(dead)) or dead then
		return
	end
	local hp, max = ns.Num(UnitHealth("player")), ns.Num(UnitHealthMax("player"))
	if not (hp and max and max > 0 and hp > 0) then
		if not (hp and max) then
			ns.Debug("Health unreadable after combat: narrow escape not checked")
		end
		return
	end
	local pct = hp / max * 100
	if pct < ESCAPE_UNDER and not Recent("escape", 30) then
		Report({ kind = "escape", hp = floor(pct), foe = foe })
	end
end)

ns.On("PLAYER_DEAD", function()
	if not Recent("death", 5) then
		Report({ kind = "death", foe = Enemy() })
	end
end)

-- Great foes: the kill message, with the target dying as a backup.
ns.On("PARTY_KILL", function(_, attacker, victim)
	attacker, victim = ns.Str(attacker), ns.Str(victim)
	if not (attacker and victim) then
		return
	end
	if attacker == ns.Str(UnitGUID("player")) or attacker == ns.Str(UnitGUID("pet")) then
		FoeDown(victim)
	end
end)

local unitFrame = CreateFrame("Frame")
if not (C_EventUtils and C_EventUtils.IsEventValid and not C_EventUtils.IsEventValid("UNIT_HEALTH")) then
	unitFrame:RegisterUnitEvent("UNIT_HEALTH", "target")
end
unitFrame:SetScript("OnEvent", function()
	local dead = UnitIsDead("target")
	if (issecretvalue and issecretvalue(dead)) or not dead then
		return
	end
	-- only a fight you were in, and not one someone else claimed
	if not (InCombatLockdown() or GetTime() - combatEnded < 2) then
		return
	end
	local tapped = UnitIsTapDenied and UnitIsTapDenied("target")
	if (issecretvalue and issecretvalue(tapped)) or tapped then
		return
	end
	local guid = ns.Str(UnitGUID("target"))
	if guid then
		FoeDown(guid)
	end
end)

ns.On("ENCOUNTER_START", function()
	inEncounter = true
end)

local function BossDown(name)
	name = ns.Str(name)
	if name and not Recent("boss:" .. name, 15) then
		Report({ kind = "boss", foe = name })
	end
end

ns.On("ENCOUNTER_END", function(_, _, name, _, _, success)
	inEncounter = false
	if ns.Num(success) == 1 then
		BossDown(name)
	end
end)

ns.On("BOSS_KILL", function(_, _, name)
	BossDown(name)
end)

local function PatternFor(globalString)
	if type(globalString) ~= "string" then
		return nil
	end
	local p = globalString:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
	return "^" .. p:gsub("%%%%s", "(.+)"):gsub("%%%%d", "(%%d+)") .. "$"
end

-- The game's own "you received" messages. Crafting and roll messages do not match.
local lootPatterns = {}
for _, key in ipairs({ "LOOT_ITEM_SELF", "LOOT_ITEM_SELF_MULTIPLE", "LOOT_ITEM_PUSHED_SELF", "LOOT_ITEM_PUSHED_SELF_MULTIPLE" }) do
	lootPatterns[#lootPatterns + 1] = PatternFor(_G[key])
end

local function IsLoot(text)
	for _, pattern in ipairs(lootPatterns) do
		if text:match(pattern) then
			return true
		end
	end
	return false
end

local function CheckLoot(link, name, zone, attempt)
	local quality = C_Item and C_Item.GetItemQualityByID and ns.Num(C_Item.GetItemQualityByID(link))
	if not quality then
		if attempt < 4 then
			C_Timer.After(1, function()
				CheckLoot(link, name, zone, attempt + 1)
			end)
		end
	elseif quality >= 3 and quality <= 6 then
		ns.NewTale({ kind = "treasure", item = name, zone = zone })
	end
end

ns.On("CHAT_MSG_LOOT", function(_, text, playerName, _, _, _, _, _, _, _, _, _, guid)
	text = ns.Str(text)
	if not (text and IsLoot(text)) then
		return
	end
	local g, myGUID = ns.Str(guid), ns.Str(UnitGUID("player"))
	local who, me = ns.Str(playerName), ns.Str(UnitName("player"))
	local mine = (g and myGUID and g == myGUID) or (who and me and Ambiguate(who, "short") == me)
	if not mine then
		return
	end
	local link, name = text:match("|H(item:[^|]+)|h%[(.-)%]|h")
	if link and not Recent("loot:" .. link, 4) then
		CheckLoot(link, name, Zone(), 1)
	end
end)

ns.On("PLAYER_LEVEL_UP", function(_, level)
	level = ns.Num(level)
	if level then
		Report({ kind = "level", level = level })
	end
end)

---------------------------------------------------------------------------
-- Titles from Loremaster Forever (optional). Its saved data is only read.
---------------------------------------------------------------------------

local function CheckTitles()
	local theirs = LoremasterForeverCharDB
	-- "seeded" means that addon has finished its first count of this character
	if not (ns.db and type(theirs) == "table" and theirs.seeded and type(theirs.titles) == "table") then
		return
	end
	local first = type(ns.db.titlesSeen) ~= "table"
	local seen = first and {} or ns.db.titlesSeen
	ns.db.titlesSeen = seen
	for key, v in pairs(theirs.titles) do
		if not seen[key] and type(v) == "table" and type(v.text) == "string" then
			seen[key] = true
			if not first then
				Report({ kind = "title", title = v.text })
			end
		end
	end
end

local function CheckTitlesSoon()
	C_Timer.After(5, CheckTitles)
end

ns.On("PLAYER_ENTERING_WORLD", CheckTitlesSoon)
ns.On("QUEST_TURNED_IN", CheckTitlesSoon)
