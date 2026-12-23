-- TallTales: namespace, events, saved data, helpers, the NewTale() entry point and slash commands
local addonName, ns = ...

local frame = CreateFrame("Frame")
local handlers = {}
local held = {} -- announcements waiting for combat to end

-- Values that may be secret come back as nil instead of erroring.
function ns.Str(v)
	if issecretvalue and issecretvalue(v) then
		return nil
	end
	return type(v) == "string" and v or nil
end

function ns.Num(v)
	if issecretvalue and issecretvalue(v) then
		return nil
	end
	return tonumber(v)
end

function ns.Print(msg)
	print("|cffd9a441Tall Tales:|r " .. msg)
end

-- Events: ns.On("EVENT", fn). Events that do not exist in this client are skipped (and noted in the debug log).
function ns.On(event, fn)
	if C_EventUtils and C_EventUtils.IsEventValid and not C_EventUtils.IsEventValid(event) then
		ns.Debug("Event not valid in this client:", event)
		return false
	end
	local list = handlers[event]
	if not list then
		list = {}
		handlers[event] = list
		frame:RegisterEvent(event)
	end
	list[#list + 1] = fn
	return true
end

frame:SetScript("OnEvent", function(_, event, ...)
	local list = handlers[event]
	if list then
		for i = 1, #list do
			list[i](event, ...)
		end
	end
end)

local function Announce(fact)
	ns.Print("a new tale to tell: " .. (ns.KIND_NAMES[fact.kind] or fact.kind) .. ". Type /tales.")
end

function ns.NewTale(fact)
	if not ns.db then
		return
	end
	fact.when = fact.when or time()
	ns.AddTale(ns.db, fact)
	ns.Debug("Tale:", fact.kind, tostring(fact.foe or fact.item or fact.zone or ""))
	if ns.Refresh then
		ns.Refresh()
	end
	if InCombatLockdown() then
		held[#held + 1] = fact
	else
		Announce(fact)
	end
end

-- Registered first, so the database exists before any other handler runs.
ns.On("ADDON_LOADED", function(_, name)
	if name ~= addonName then
		return
	end
	TallTalesDB = ns.BookInit(TallTalesDB)
	ns.db = TallTalesDB
	ns.Debug("Loaded")
end)

ns.On("PLAYER_REGEN_ENABLED", function()
	for i = 1, #held do
		Announce(held[i])
		held[i] = nil
	end
end)

SLASH_TALLTALES1 = "/tales"
SLASH_TALLTALES2 = "/talltales"
SlashCmdList.TALLTALES = function(input)
	local cmd, arg = (input or ""):lower():match("^%s*(%S*)%s*(.-)%s*$")
	if cmd == "" or cmd == "show" then
		ns.ToggleWindow()
	elseif cmd == "test" then
		ns.AddSamples()
	elseif cmd == "debug" then
		ns.ToggleDebugWindow(arg)
	else
		ns.Print("/tales - open your tales")
		ns.Print("/tales test - add a sample of each kind")
		ns.Print("/tales debug [clear] - debug window")
	end
end
