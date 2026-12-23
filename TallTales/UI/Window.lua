-- TallTales: the window (/tales)
local addonName, ns = ...

local format = string.format
local random = math.random
local date = date

local ROW_HEIGHT = 20
local ui
local selected      -- tale id
local drafts = {}   -- id -> text shown for that tale this session
local nextPart = 1

local SAMPLES = {
	{ kind = "death", zone = "Duskwood", foe = "Stitches" },
	{ kind = "escape", zone = "Westfall", foe = "Defias Pillager", hp = 4 },
	{ kind = "foe", zone = "Elwynn Forest", foe = "Hogger", rank = "rare" },
	{ kind = "boss", zone = "The Deadmines", foe = "Edwin VanCleef" },
	{ kind = "treasure", zone = "Stranglethorn Vale", item = "Night Reaver" },
	{ kind = "level", zone = "Redridge Mountains", level = 20 },
	{ kind = "title", zone = "Westfall", title = "Westfall Loremaster" },
}

local function Find(id)
	for _, tale in ipairs(ns.db.tales) do
		if tale.id == id then
			return tale
		end
	end
end

local function Telling(tale)
	return ns.Tell(tale.fact, ns.db.lvl, ns.db.recent, random, ns.db.lore)
end

local function UpdateTellButton()
	local parts = ns.ForChat(ui.edit:GetText())
	if nextPart > #parts then
		nextPart = 1
	end
	ui.tell:SetText(#parts > 1 and format("Tell it (%d/%d)", nextPart, #parts) or "Tell it")
end

local function ShowText(text)
	nextPart = 1
	ui.edit:SetText(text)
	UpdateTellButton()
end

local function Title(tale)
	local fact = tale.fact
	local detail = fact.foe or fact.item or fact.title or (fact.level and "level " .. fact.level) or fact.zone
	local name = ns.KIND_NAMES[fact.kind] or fact.kind
	return (tale.saved and "* " or "") .. name .. (detail and ": " .. detail or "") .. "  |cff808080" .. date("%d %b", fact.when) .. "|r"
end

-- Adds or removes only the lore sentence, leaving the rest of the text as it is.
local function WithLore(tale, text)
	local said = ns.LoreFor(tale.fact)
	if not said then
		return text
	end
	local suffix = " They say: " .. said
	if text:sub(-#suffix) == suffix then
		text = text:sub(1, -#suffix - 1)
	end
	return ns.db.lore and text .. suffix or text
end

local function Select(id)
	local tale = Find(id)
	selected = tale and tale.id or nil
	if not tale then
		ShowText("")
		return
	end
	drafts[id] = tale.saved or (drafts[id] and WithLore(tale, drafts[id])) or Telling(tale)
	ShowText(drafts[id])
end

local function Button(parent, text, width, onClick)
	local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
	b:SetSize(width, 24)
	b:SetText(text)
	b:SetScript("OnClick", onClick)
	return b
end

local function DrawList()
	local tales = ns.db.tales
	for i = 1, math.max(#tales, #ui.rows) do
		local tale = tales[#tales - i + 1] -- newest first
		local row = ui.rows[i]
		if tale then
			if not row then
				row = Button(ui.list, "", 440, function(self)
					Select(self.taleId)
					DrawList()
				end)
				row:SetHeight(ROW_HEIGHT)
				row:SetPoint("TOPLEFT", 0, -(i - 1) * ROW_HEIGHT)
				ui.rows[i] = row
			end
			row.taleId = tale.id
			row:SetText((tale.id == selected and "> " or "") .. Title(tale))
			row:Show()
		elseif row then
			row:Hide()
		end
	end
	ui.list:SetHeight(math.max(1, #tales * ROW_HEIGHT))
	ui.empty:SetText(#tales == 0 and "No tales yet. Go and do something worth telling." or "")
end

local function DrawLevels()
	for i, b in ipairs(ui.levels) do
		b:SetText(i == ns.db.lvl and "> " .. ns.LEVELS[i] .. " <" or ns.LEVELS[i])
	end
end

local function Retell()
	local tale = Find(selected)
	if tale then
		drafts[tale.id] = Telling(tale)
		ShowText(drafts[tale.id])
	end
end

local function Build()
	local f = CreateFrame("Frame", "TallTalesFrame", UIParent, "BasicFrameTemplateWithInset")
	f:SetSize(500, 470)
	f:SetPoint("CENTER")
	f:SetFrameStrata("HIGH")
	f:SetMovable(true)
	f:EnableMouse(true)
	f:RegisterForDrag("LeftButton")
	f:SetScript("OnDragStart", f.StartMoving)
	f:SetScript("OnDragStop", f.StopMovingOrSizing)
	f.TitleText:SetText("Tall Tales")
	f:Hide()
	UISpecialFrames[#UISpecialFrames + 1] = "TallTalesFrame"
	ui = { frame = f, rows = {}, levels = {} }

	local scroll = CreateFrame("ScrollFrame", "TallTalesListScroll", f, "UIPanelScrollFrameTemplate")
	scroll:SetPoint("TOPLEFT", 12, -32)
	scroll:SetSize(450, 180)
	ui.list = CreateFrame("Frame", nil, scroll)
	ui.list:SetSize(440, 1)
	scroll:SetScrollChild(ui.list)
	ui.empty = f:CreateFontString(nil, "OVERLAY", "GameFontDisable")
	ui.empty:SetPoint("TOP", 0, -100)

	for i = 1, 3 do
		local b = Button(f, ns.LEVELS[i], 130, function()
			if ns.db.lvl ~= i then
				ns.db.lvl = i
				DrawLevels()
				Retell()
			end
		end)
		b:SetPoint("TOPLEFT", 12 + (i - 1) * 134, -220)
		ui.levels[i] = b
	end

	local boxScroll = CreateFrame("ScrollFrame", "TallTalesTextScroll", f, "UIPanelScrollFrameTemplate")
	boxScroll:SetPoint("TOPLEFT", 16, -254)
	boxScroll:SetSize(444, 130)
	local edit = CreateFrame("EditBox", nil, boxScroll)
	edit:SetMultiLine(true)
	edit:SetAutoFocus(false)
	edit:SetFontObject(ChatFontNormal)
	edit:SetWidth(440)
	edit:SetHeight(130)
	edit:SetMaxLetters(1000)
	edit:SetScript("OnEscapePressed", edit.ClearFocus)
	edit:SetScript("OnTextChanged", function(self)
		if selected then
			drafts[selected] = self:GetText()
		end
		nextPart = 1
		if ui.tell then
			UpdateTellButton()
		end
	end)
	boxScroll:SetScrollChild(edit)
	ui.edit = edit

	local lore = CreateFrame("CheckButton", nil, f, "UICheckButtonTemplate")
	lore:SetSize(24, 24)
	lore:SetPoint("BOTTOMLEFT", 10, 40)
	lore:SetChecked(ns.db.lore)
	lore:SetScript("OnClick", function(self)
		ns.db.lore = self:GetChecked() and true or false
		local tale = Find(selected)
		if tale then
			drafts[tale.id] = WithLore(tale, ui.edit:GetText())
			ShowText(drafts[tale.id])
		end
	end)
	local label = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	label:SetPoint("LEFT", lore, "RIGHT", 2, 0)
	label:SetText("Add lore")
	local credit = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	credit:SetPoint("BOTTOMRIGHT", -14, 46)
	credit:SetText("Lore: Lore Forever, Warcraft Wiki, Wowpedia (CC BY-SA)")
	ui.lore = lore

	ui.again = Button(f, "Another telling", 130, Retell)
	ui.again:SetPoint("BOTTOMLEFT", 12, 12)
	ui.tell = Button(f, "Tell it", 110, function()
		local parts = ns.ForChat(ui.edit:GetText())
		local part = parts[nextPart]
		if not part then
			return
		end
		local send = C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
		send(part, "SAY")
		nextPart = nextPart + 1
		UpdateTellButton()
	end)
	ui.tell:SetPoint("LEFT", ui.again, "RIGHT", 4, 0)
	ui.save = Button(f, "Save my version", 130, function()
		local tale = Find(selected)
		local text = ui.edit:GetText()
		if tale and text:find("%S") then
			tale.saved = text
			DrawList()
		end
	end)
	ui.save:SetPoint("LEFT", ui.tell, "RIGHT", 4, 0)
	ui.delete = Button(f, "Delete", 80, function()
		if not selected then
			return
		end
		drafts[selected] = nil
		ns.DeleteTale(ns.db, selected)
		selected = nil
		ns.Refresh()
	end)
	ui.delete:SetPoint("LEFT", ui.save, "RIGHT", 4, 0)
	ns.ui = ui
end

-- Redraws the list. The text box is only touched when the selected tale is gone.
function ns.Refresh()
	if not ui then
		return
	end
	if not Find(selected) then
		local newest = ns.db.tales[#ns.db.tales]
		Select(newest and newest.id)
	end
	DrawList()
	DrawLevels()
end

function ns.ToggleWindow()
	if not ui then
		Build()
	end
	if ui.frame:IsShown() then
		ui.frame:Hide()
		return
	end
	ui.frame:Show()
	ns.Refresh()
end

function ns.AddSamples()
	for _, sample in ipairs(SAMPLES) do
		local fact = { when = time() }
		for k, v in pairs(sample) do
			fact[k] = v
		end
		ns.AddTale(ns.db, fact)
	end
	ns.Refresh()
	ns.Print("Sample tales added. Type /tales.")
end
