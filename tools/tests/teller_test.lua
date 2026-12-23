local ns = {}
assert(loadfile("TallTales/Data/Lines.lua"))("TallTales", ns)
assert(loadfile("TallTales/Modules/Teller.lua"))("TallTales", ns)

local KINDS = { "death", "escape", "foe", "boss", "treasure", "level", "title" }
local SLOTS = { "openings", "middles", "endings" }
math.randomseed(1)
local function rand(n) return math.random(n) end

-- test_bank_complete
for _, k in ipairs(KINDS) do
	for _, slot in ipairs(SLOTS) do
		for lvl = 1, 3 do
			local total, plain = 0, 0
			for _, line in ipairs(ns.Lines[k][slot]) do
				if line.lvl == lvl then
					total = total + 1
					if not line.text:find("{") then plain = plain + 1 end
				end
				for ph in line.text:gmatch("{(.-)}") do
					assert(({ zone = 1, foe = 1, item = 1, level = 1, hp = 1, title = 1 })[ph], "unknown placeholder " .. ph)
				end
			end
			assert(total >= 5 and plain >= 2, k .. " " .. slot .. " " .. lvl .. ": " .. total .. "/" .. plain)
		end
	end
end

-- test_no_blanks
for _, k in ipairs(KINDS) do
	for lvl = 1, 3 do
		local recent = {}
		for _ = 1, 200 do
			local s = ns.Tell({ kind = k, when = 0 }, lvl, recent, rand)
			assert(s ~= "" and not s:find("[{}]") and not s:find("nil") and not s:find("  "), s)
		end
	end
end

-- test_uses_facts
local named, recent = false, {}
for _ = 1, 50 do
	local s = ns.Tell({ kind = "foe", when = 0, foe = "Hogger %1", zone = "Elwynn" }, 2, recent, rand)
	assert(not s:find("[{}]"), s)
	if s:find("Hogger %1", 1, true) then named = true end
end
assert(named, "never named the foe")

-- test_avoids_recent
recent = {}
local prev
for _ = 1, 100 do
	local s = ns.Tell({ kind = "death", when = 0 }, 1, recent, function() return 1 end)
	assert(s ~= prev, "repeated: " .. s)
	prev = s
	assert(#recent <= 40)
end

-- test_for_chat
local function validUtf8End(p)
	local i = 1
	while i <= #p do
		local b = p:byte(i)
		local n = b < 128 and 1 or b >= 240 and 4 or b >= 224 and 3 or b >= 192 and 2 or 0
		if n == 0 or i + n - 1 > #p then return false end
		i = i + n
	end
	return true
end
for _, text in ipairs({ ("I swear it was huge. "):rep(34), ("x"):rep(600), ("\195\169"):rep(300), "a" .. ("\195\169"):rep(300), ("|"):rep(300) }) do
	local parts = ns.ForChat(text)
	assert(#parts > 1)
	for _, p in ipairs(parts) do
		assert(#p <= 255, #p)
		assert(validUtf8End(p), "cut character")
		assert(#p:gsub("||", "") % 1 == 0)
		assert(not p:gsub("||", ""):find("|"), "split an escaped pipe")
	end
end
assert(ns.ForChat("a|b")[1] == "a||b")
assert(ns.ForChat("a\nb")[1] == "a b")
assert(#ns.ForChat("   ") == 0)
assert(ns.ForChat("a||b")[1] == "a||b")
-- a known foe or item is always named
for _, k in ipairs({ "death", "escape", "foe", "boss", "treasure" }) do
	for lvl = 1, 3 do
		local r = {}
		for _ = 1, 50 do
			local s = ns.Tell({ kind = k, when = 0, foe = "Hogger", item = k == "treasure" and "Night Reaver" or nil }, lvl, r, rand)
			assert(s:find(k == "treasure" and "Night Reaver" or "Hogger", 1, true), k .. " " .. lvl .. ": " .. s)
		end
	end
end
-- names are used, never "it"
for _, k in ipairs({ "death", "escape", "foe", "boss", "treasure", "title" }) do
	for _, slot in ipairs(SLOTS) do
		for _, line in ipairs(ns.Lines[k][slot]) do
			local words = " " .. line.text:lower():gsub("[^%a']+", " ") .. " "
			assert(not (words:find(" it ") or words:find(" its ") or words:find(" it's ") or words:find(" the beast ")), k .. ": " .. line.text)
		end
	end
end
-- a title is always named
for lvl = 1, 3 do
	local r = {}
	for _ = 1, 30 do
		local s = ns.Tell({ kind = "title", when = 0, title = "Westfall Loremaster" }, lvl, r, rand)
		assert(s:find("Westfall Loremaster", 1, true), s)
	end
end

-- lore: foe, then item, then zone; quoted unchanged; optional
ns.Lore = { who = { hogger = { "Hogger leads the gnolls.", "Hogger" } }, item = { ["night reaver"] = { "An axe.", "Night Reaver" } }, place = { duskwood = { "A dark wood.", "Duskwood" } } }
assert(ns.LoreFor({ kind = "foe", foe = "HOGGER", zone = "Duskwood" }) == "Hogger leads the gnolls.")
assert(ns.LoreFor({ kind = "treasure", item = "Night Reaver", zone = "Duskwood" }) == "An axe.")
assert(ns.LoreFor({ kind = "death", foe = "Nobody", zone = "Duskwood" }) == "A dark wood.")
assert(ns.LoreFor({ kind = "death", zone = "Nowhere" }) == nil)
assert(ns.LoreFor({ kind = "title", title = "x", zone = "Duskwood" }) == nil)
local s = ns.Tell({ kind = "foe", when = 0, foe = "Hogger" }, 3, {}, rand, true)
assert(s:find(" They say: Hogger leads the gnolls.", 1, true), s)
assert(not ns.Tell({ kind = "foe", when = 0, foe = "Hogger" }, 3, {}, rand, false):find("They say"))
ns.Lore = nil
assert(ns.LoreFor({ kind = "foe", foe = "Hogger" }) == nil)
-- the shipped lore is whole sentences
local real = {}
assert(loadfile("TallTales/Data/Lore.lua"))("TallTales", real)
local bad = {}
for _, map in pairs(real.Lore) do
	for name, e in pairs(map) do
		local t = e[1]
		local word = t:match("([%a]+)%.[\"']?$")
		if t:find("%.%.%.$") or not t:find("[%.!%?][\"'%)]?$") or (word and (#word == 1 and word:match("%u") or ({ Mr = 1, Mrs = 1, Dr = 1, Co = 1, St = 1, Lt = 1, Sgt = 1 })[word])) then
			bad[#bad + 1] = name .. ": " .. t
		end
	end
end
assert(#bad == 0, #bad .. " cut off, e.g. " .. tostring(bad[1]))
print("OK")
