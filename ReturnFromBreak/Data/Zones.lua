-- ReturnFromBreak: New Zones data (YOU fill this in)
--
-- Each entry describes one zone and how to unlock / reach it. The "New Zones"
-- section lists every entry whose unlock quest is NOT yet completed on this
-- character, with a "Waypoint" button that drops a map pin on the quest giver.
--
-- SCHEMA (one table per zone)
-- ---------------------------------------------------------------------------
--   name          string   REQUIRED  Display name of the zone, e.g. "Some Zone".
--   uiMapID       number   optional  The zone's own uiMapID. Used to show the real
--                                    map name in the tooltip. Find it in-game with
--                                    /dump C_Map.GetBestMapForUnit("player") while
--                                    standing in the zone.
--   unlockQuestID number   optional  The breadcrumb / unlock quest. When
--                                    C_QuestLog.IsQuestFlaggedCompleted(id) is true
--                                    the entry is hidden. Without it, the entry is
--                                    always shown.
--   questGiver    string   optional  NPC name that offers the unlock quest.
--   startMapID    number   optional  uiMapID of the map the quest giver stands on
--                                    (often a city map, not the continent).
--   x, y          number   optional  Quest giver coordinates on startMapID, using the
--                                    0-100 scale shown by coordinate addons / TomTom
--                                    (e.g. x = 45.2, y = 61.8). The Waypoint button
--                                    needs startMapID, x and y.
--   note          string   optional  Short hint, e.g. "Requires level 83" or
--                                    "Talk to the flight master first".
--   faction       string   optional  "Alliance" or "Horde". The entry only shows
--                                    for that faction. Leave it out for both.
--   example       boolean  optional  true = placeholder, never shown. Delete this
--                                    field (or set it to false) on real entries.
-- ---------------------------------------------------------------------------
--
-- Tips:
--   * Get coordinates: stand on the NPC and run
--       /dump C_Map.GetBestMapForUnit("player"), C_Map.GetPlayerMapPosition(C_Map.GetBestMapForUnit("player"), "player"):GetXY()
--     The x/y it prints are 0-1. Multiply by 100 for this file.
--   * Get a quest ID: Wowhead URL (wowhead.com/quest=XXXXX) or
--       /dump C_SuperTrack.GetSuperTrackedQuestID()  while the quest is focused.
--   * Edit this file, then /reload in game.
--
-- The schema works for any zone. Add your own Classic zones below.
--
-- Where the real entries came from (checked Dec 12, 2026):
--   * Quest IDs, quest givers and coordinates: ForeverDB.net data already in
--     LevelPace\Data\Quests.lua, unless a line says otherwise.
--   * Zone map IDs (2548 Riverglades, 2652 Shen'dralas): the zone table in
--     LevelPace\Data\Quests.lua (ForeverDB).
--   * Which quest leads where: games.gg Riverglades guide (Dec 1), the
--     foreverwiki.net and questnavigator.io pages for The Riverglades Report,
--     metaforge.app's Valley of Bones page, and the games.gg, wowhandbook.com
--     and forevercampfire.com Mount Hyjal pages.

local addonName, ns = ...

ns.Zones = {
	-- EXAMPLE ENTRY. It is ignored because example = true. Copy it, fill in real
	-- values, and remove the example line.
	{
		example = true,
		name = "EXAMPLE - Zone Name",
		uiMapID = 0,
		unlockQuestID = 0,
		questGiver = "EXAMPLE - Quest Giver Name",
		startMapID = 0,
		x = 50.0,
		y = 50.0,
		note = "EXAMPLE - Replace with a short hint (level requirement, prerequisites, etc.)",
	},

	-- Second EXAMPLE showing the minimum useful entry (name + waypoint only).
	{
		example = true,
		name = "EXAMPLE - Minimal Entry",
		startMapID = 0,
		x = 0,
		y = 0,
	},

	-- Add real zones below this line:

	-- Riverglades (Eastern Kingdoms, levels 35 to 45). Alliance breadcrumb:
	-- The Riverglades Report (95315), Captain Nials at Refuge Pointe. ID and
	-- level from questnavigator.io / foreverwiki.net, coords match ForeverDB's
	-- other Captain Nials quests (45.8, 47.5).
	{
		name = "Riverglades",
		faction = "Alliance",
		uiMapID = 2548,
		unlockQuestID = 95315,
		questGiver = "Captain Nials",
		startMapID = 1417, -- Arathi Highlands
		x = 45.8,
		y = 47.6,
		note = "Levels 35 to 45. Needs level 36. Or walk in from Lakeshire: road north, right fork before the Burning Steppes gate, then south to Farholde Keep.",
	},

	-- Riverglades, Horde breadcrumb: Report to Rog'mar (95141), Commander
	-- Aggro'gosh at Grom'gol. All from ForeverDB.
	{
		name = "Riverglades",
		faction = "Horde",
		uiMapID = 2548,
		unlockQuestID = 95141,
		questGiver = "Commander Aggro'gosh",
		startMapID = 1434, -- Stranglethorn Vale
		x = 32.2,
		y = 28.8,
		note = "Levels 35 to 45. Or take the boat from Steamwheedle Port in Tanaris to Powderfuse Port, then the road to Rog'mar.",
	},

	-- Shen'dralas (Kalimdor, south of Desolace, levels 35 to 45). Breadcrumb:
	-- Valley of Bones (92841), Warug in Desolace. ID, giver and coords from
	-- ForeverDB. Reputation needs and prior quest from metaforge.app.
	{
		name = "Shen'dralas",
		uiMapID = 2652,
		unlockQuestID = 92841,
		questGiver = "Warug",
		startMapID = 1443, -- Desolace
		x = 74.9,
		y = 68.1,
		note = "Levels 35 to 45. Follows A Conqueror's Crown and needs Magram and Gelkis reputation. The way in is the Valley of Bones, south Desolace.",
	},

	-- Mount Hyjal (Kalimdor, levels 55 to 60, open since Dec 9, 2026). No
	-- breadcrumb or attunement. The entry hides once you finish Seeds for a
	-- New Season (95568, wowhead), one of Ketharas's first quests in the
	-- Tainted Foothills. The waypoint is Evie Whirlbrew in Everlook (60.8,
	-- 37.8, wowhandbook.com), who gives the optional stealth-potion quest.
	{
		name = "Mount Hyjal",
		unlockQuestID = 95568,
		startMapID = 1452, -- Winterspring
		x = 60.8,
		y = 37.8,
		note = "Levels 55 to 60. Ride south from Everlook through Darkwhisper Gorge (elite demons) to the Tainted Foothills, first quests from Ketharas. Optional: Shroud of the Winter Wilds from Evie Whirlbrew gives stealth potions.",
	},
}
