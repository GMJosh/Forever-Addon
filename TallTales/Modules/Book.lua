-- TallTales: the saved list of tales (oldest first)
local addonName, ns = ...

local tinsert = table.insert
local tremove = table.remove

ns.TALES_MAX = 200

function ns.BookInit(db)
	db = type(db) == "table" and db or {}
	for _, key in ipairs({ "tales", "recent", "debugLog" }) do
		if type(db[key]) ~= "table" then
			db[key] = {}
		end
	end
	if db.lvl ~= 1 and db.lvl ~= 2 and db.lvl ~= 3 then
		db.lvl = 2
	end
	db.lore = db.lore ~= false
	local highest = 0
	for i = #db.tales, 1, -1 do
		local t = db.tales[i]
		if type(t) == "table" and type(t.id) == "number" and type(t.fact) == "table" and type(t.fact.kind) == "string" then
			highest = math.max(highest, t.id)
		else
			tremove(db.tales, i)
		end
	end
	db.nextId = math.max(tonumber(db.nextId) or 1, highest + 1)
	return db
end

-- Drops the oldest tale without a saved telling until the new one fits. Saved tellings are never dropped.
function ns.AddTale(db, fact)
	local i = 1
	while #db.tales >= ns.TALES_MAX and i <= #db.tales do
		if db.tales[i].saved then
			i = i + 1
		else
			tremove(db.tales, i)
		end
	end
	local tale = { id = db.nextId, fact = fact }
	db.nextId = db.nextId + 1
	tinsert(db.tales, tale)
	return tale
end

function ns.DeleteTale(db, id)
	for i = #db.tales, 1, -1 do
		if db.tales[i].id == id then
			tremove(db.tales, i)
		end
	end
end
