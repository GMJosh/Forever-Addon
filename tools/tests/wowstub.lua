-- A minimal stand-in for the game, for the offline tests.
local W = { now = 100, units = {}, combat = false, secret = {}, timers = {}, printed = {}, sent = {}, frames = {}, quality = {} }

function GetTime() return W.now end
function time() return 1000 end
function GetRealZoneText() return W.zone end
function InCombatLockdown() return W.combat end
function issecretvalue(v) return W.secret[v] == true end
local function unit(u) return W.units[u] end
function UnitExists(u) return unit(u) ~= nil end
function UnitName(u) return unit(u) and unit(u).name end
function UnitGUID(u) return unit(u) and unit(u).guid end
function UnitClassification(u) return unit(u) and unit(u).class or "normal" end
function UnitCanAttack(_, u) return unit(u) and unit(u).enemy or false end
function UnitIsDead(u) return unit(u) and unit(u).dead or false end
function UnitIsTapDenied(u) return unit(u) and unit(u).tapped or false end
function UnitIsDeadOrGhost(u) return UnitIsDead(u) end
function UnitHealth(u) return unit(u) and unit(u).hp or 0 end
function UnitHealthMax(u) return unit(u) and unit(u).max or 0 end
function Ambiguate(n) return (n:gsub("%-.*", "")) end
C_Timer = { After = function(_, fn) W.timers[#W.timers + 1] = fn end }
C_Item = { GetItemQualityByID = function(link) return W.quality[link:match("item:(%d+)")] end }

-- Frames accept any method; scripts, text and shown state are remembered.
local function Widget()
	local w = { scripts = {}, shown = true, text = "" }
	local methods = {
		SetScript = function(self, k, fn) self.scripts[k] = fn end,
		GetScript = function(self, k) return self.scripts[k] end,
		SetText = function(self, t) self.text = t if self.scripts.OnTextChanged then self.scripts.OnTextChanged(self, false) end end,
		GetText = function(self) return self.text end,
		Show = function(self) self.shown = true end,
		Hide = function(self) self.shown = false end,
		IsShown = function(self) return self.shown end,
		RegisterEvent = function(self, e) self.events = self.events or {} self.events[e] = true end,
		RegisterUnitEvent = function(self, e) self.events = self.events or {} self.events[e] = true end,
		SetChecked = function(self, v) self.checked = v and true or false end,
		GetChecked = function(self) return self.checked end,
		CreateFontString = function() return Widget() end,
		CreateTexture = function() return Widget() end,
		Click = function(self) if self.checked ~= nil then self.checked = not self.checked end if self.scripts.OnClick then self.scripts.OnClick(self, "LeftButton") end end,
	}
	return setmetatable(w, { __index = function(self, k)
		if methods[k] then return methods[k] end
		if type(k) == "string" and k:match("^%u") then
			if k == "TitleText" then
				local t = Widget()
				rawset(self, k, t)
				return t
			end
			return function() end
		end
	end })
end
function CreateFrame(_, name)
	local f = Widget()
	W.frames[#W.frames + 1] = f
	if name then _G[name] = f end
	return f
end

function W.Fire(event, ...)
	for _, f in ipairs(W.frames) do
		if f.events and f.events[event] and f.scripts.OnEvent then
			f.scripts.OnEvent(f, event, ...)
		end
	end
end

UIParent = Widget()
UISpecialFrames = {}
SlashCmdList = {}
function wipe(t) for k in pairs(t) do t[k] = nil end end
date = os.date
return W
