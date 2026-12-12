-- CraftPath: minimap button (left-click window, right-click scan profession)
local addonName, ns = ...

local ICON = "Interface\\AddOns\\CraftPath\\Icon"
local DEFAULT_ANGLE = 250

local cos, sin = math.cos, math.sin
local atan2 = math.atan2 or math.atan
local deg, rad = math.deg, math.rad
local GetCursorPosition = GetCursorPosition

local button

local function Settings()
	ns.db.minimap = ns.db.minimap or {}
	return ns.db.minimap
end

local function Place()
	local angle = rad(Settings().angle or DEFAULT_ANGLE)
	local radius = (Minimap:GetWidth() / 2) + 5
	button:ClearAllPoints()
	button:SetPoint("CENTER", Minimap, "CENTER", cos(angle) * radius, sin(angle) * radius)
end

local function OnDragUpdate()
	local mx, my = Minimap:GetCenter()
	local scale = Minimap:GetEffectiveScale()
	local cx, cy = GetCursorPosition()
	Settings().angle = deg(atan2(cy / scale - my, cx / scale - mx))
	Place()
end

local function ShowTooltip(self)
	GameTooltip:SetOwner(self, "ANCHOR_LEFT")
	GameTooltip:AddLine("CraftPath")
	GameTooltip:AddLine("Left-click: open planner   Right-click: scan profession", 0.6, 0.6, 0.6)
	GameTooltip:AddLine("Drag: move button", 0.6, 0.6, 0.6)
	GameTooltip:Show()
end

local function Build()
	button = CreateFrame("Button", "CraftPathMinimapButton", Minimap)
	button:SetSize(31, 31)
	button:SetFrameStrata("MEDIUM")
	button:SetFrameLevel(8)
	button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	button:RegisterForDrag("LeftButton")
	button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

	local bg = button:CreateTexture(nil, "BACKGROUND")
	bg:SetSize(20, 20)
	bg:SetPoint("TOPLEFT", 7, -5)
	bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")

	local icon = button:CreateTexture(nil, "ARTWORK")
	icon:SetSize(18, 18)
	icon:SetPoint("TOPLEFT", 7, -6)
	icon:SetTexture(ICON)
	icon:SetTexCoord(0.06, 0.94, 0.06, 0.94)

	local border = button:CreateTexture(nil, "OVERLAY")
	border:SetSize(53, 53)
	border:SetPoint("TOPLEFT")
	border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

	button:SetScript("OnClick", function(_, mouse)
		if mouse == "RightButton" then
			ns.ScanProfession(true)
		else
			ns.ToggleWindow()
		end
	end)
	button:SetScript("OnDragStart", function(self)
		self:SetScript("OnUpdate", OnDragUpdate)
		GameTooltip:Hide()
	end)
	button:SetScript("OnDragStop", function(self)
		self:SetScript("OnUpdate", nil)
	end)
	button:SetScript("OnEnter", ShowTooltip)
	button:SetScript("OnLeave", function() GameTooltip:Hide() end)

	Place()
	button:SetShown(not Settings().hide)
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent", function(self)
	self:UnregisterEvent("PLAYER_LOGIN")
	if ns.db then
		Build()
	end
end)

SLASH_CRAFTPATHMAP1 = "/cpmap"
SlashCmdList["CRAFTPATHMAP"] = function()
	if not button then return end
	local s = Settings()
	s.hide = not s.hide
	button:SetShown(not s.hide)
	ns.Print("minimap button " .. (s.hide and "hidden" or "shown") .. ".")
end
