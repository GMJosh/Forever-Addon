-- TallTales: turns a fact into a telling, and a telling into chat-sized parts
local addonName, ns = ...

local tinsert = table.insert
local tremove = table.remove
local tconcat = table.concat

local RECENT_MAX = 40
local CHAT_MAX = 255
local SLOTS = { "openings", "middles", "endings" }

local function Usable(text, fact)
	for name in text:gmatch("{(%a+)}") do
		if fact[name] == nil or fact[name] == "" then
			return false
		end
	end
	return true
end

-- A line not used lately, or the one used longest ago.
local function Pick(fact, slot, lvl, recent, rand)
	local used = {}
	for i = 1, #recent do
		used[recent[i]] = i
	end
	local fresh, oldest, oldestAt = {}, nil, nil
	for i, line in ipairs(ns.Lines[fact.kind][slot]) do
		if line.lvl == lvl and Usable(line.text, fact) then
			local key = fact.kind .. ":" .. slot .. ":" .. i
			local at = used[key]
			if not at then
				tinsert(fresh, { key = key, text = line.text })
			elseif not oldestAt or at < oldestAt then
				oldest, oldestAt = { key = key, text = line.text }, at
			end
		end
	end
	local choice = #fresh > 0 and fresh[rand(#fresh)] or oldest
	if not choice then
		return nil
	end
	for i = #recent, 1, -1 do
		if recent[i] == choice.key then
			tremove(recent, i)
		end
	end
	tinsert(recent, choice.key)
	while #recent > RECENT_MAX do
		tremove(recent, 1)
	end
	return choice.text
end

function ns.Tell(fact, lvl, recent, rand)
	if not (fact and ns.Lines[fact.kind]) then
		return ""
	end
	local parts = {}
	for _, slot in ipairs(SLOTS) do
		local text = Pick(fact, slot, lvl, recent, rand)
		if text then
			parts[#parts + 1] = text:gsub("{(%a+)}", function(name)
				return tostring(fact[name])
			end)
		end
	end
	return tconcat(parts, " ")
end

-- Where to cut s so the first piece fits: after a sentence, else at a space, else between characters.
local function CutAt(s)
	local head = s:sub(1, CHAT_MAX + 1)
	local cut = head:match("^.*[%.!%?]() ") or head:match("^.*() ")
	if cut and cut > 1 then
		return cut - 1
	end
	cut = CHAT_MAX
	while cut > 1 do
		local nextByte = s:byte(cut + 1)
		if not (nextByte and nextByte >= 128 and nextByte < 192) then
			break
		end
		cut = cut - 1
	end
	local pipes = s:sub(1, cut):match("|*$")
	if #pipes % 2 == 1 then
		cut = cut - 1
	end
	return cut
end

function ns.ForChat(text)
	local s = (text or ""):gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")
	s = s:gsub("||", "|"):gsub("|", "||")
	local parts = {}
	while #s > CHAT_MAX do
		local cut = CutAt(s)
		parts[#parts + 1] = s:sub(1, cut)
		s = s:sub(cut + 1):gsub("^ ", "")
	end
	if s ~= "" then
		parts[#parts + 1] = s
	end
	return parts
end
