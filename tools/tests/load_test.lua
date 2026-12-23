local W = dofile("tools/tests/wowstub.lua")
W.units.player = { name = "Josh", guid = "P", hp = 100, max = 100 }
W.zone = "Duskwood"
print = function(...) W.printed[#W.printed + 1] = table.concat({ ... }, " ") end
C_ChatInfo = { SendChatMessage = function(msg, kind) W.sent[#W.sent + 1] = { msg, kind } end }

local ns = {}
for line in io.lines("TallTales/TallTales.toc") do
	line = line:gsub("%s+$", "")
	if line ~= "" and line:sub(1, 1) ~= "#" then
		assert(loadfile("TallTales/" .. line:gsub("\\", "/")))("TallTales", ns)
	end
end
W.Fire("ADDON_LOADED", "TallTales")
SlashCmdList.TALLTALES("test")
assert(#TallTalesDB.tales == 6, #TallTalesDB.tales)
SlashCmdList.TALLTALES("")
local ui = ns.ui
assert(ui and ui.frame:IsShown() and ui.edit:GetText() ~= "")

-- choosing a level and asking again changes the telling
ui.levels[3]:Click()
assert(TallTalesDB.lvl == 3)
local first = ui.edit:GetText()
ui.again:Click()
assert(ui.edit:GetText() ~= first)

-- test_counter_restart
local long = ("The beast was enormous. "):rep(20)
ui.rows[1]:Click()
ui.edit:SetText(long)
assert(ui.tell:GetText() == "Tell it (1/2)", ui.tell:GetText())
assert(#W.sent == 0, "nothing is said without a click")
ui.tell:Click()
assert(#W.sent == 1 and W.sent[1][2] == "SAY" and ui.tell:GetText() == "Tell it (2/2)")
ui.rows[2]:Click()
ui.edit:SetText("Second | " .. long)
ui.tell:Click()
assert(W.sent[2][1]:sub(1, 9) == "Second ||", W.sent[2][1])

-- saving keeps the edited words for that tale
ui.edit:SetText("My own words.")
ui.save:Click()
ui.rows[1]:Click()
ui.rows[2]:Click()
assert(ui.edit:GetText() == "My own words.")
ui.again:Click()
ui.rows[1]:Click()
ui.rows[2]:Click()
assert(ui.edit:GetText() == "My own words.", "saved version unreachable")
ui.edit:SetText("Half typed")
ui.levels[TallTalesDB.lvl]:Click()
assert(ui.edit:GetText() == "Half typed", "same level threw away typing")

-- delete down to empty without errors
for _ = 1, 6 do ui.delete:Click() end
assert(#TallTalesDB.tales == 0 and ui.edit:GetText() == "")
ui.tell:Click()
ui.again:Click()
ui.save:Click()
assert(#W.sent == 2)

-- announcements wait for combat to end
local n = #W.printed
W.combat = true
ns.NewTale({ kind = "death" })
assert(#W.printed == n)
W.combat = false
W.Fire("PLAYER_REGEN_ENABLED")
assert(#W.printed == n + 1)

SlashCmdList.TALLTALES("debug")
SlashCmdList.TALLTALES("help")
io.write("OK\n")
