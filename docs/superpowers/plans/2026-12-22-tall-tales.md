# Tall Tales Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A WoW Forever addon that records tale-worthy moments and lets you tell them in character with a click.

**Architecture:** Game events produce plain "fact" tables. Pure Lua modules store them and turn them into text, so they can be tested outside the game. One window shows, edits and says the result.

**Tech Stack:** WoW Forever Lua (5.1), plain Blizzard API, no libraries. Tests run with `lua5.1`.

**Spec:** `docs/superpowers/specs/2026-12-22-tall-tales-design.md`

## Global Constraints

- `## Interface: 16001`; `## SavedVariablesPerCharacter: TallTalesDB`; `## Author: Josh`; `## Version: 0.1.0`.
- No semicolons. No globals except `TallTalesDB`, `SLASH_TALLTALES*`, `SlashCmdList` entries and `TallTales`-prefixed frame names.
- Files start with `local addonName, ns = ...`. No debug `print()`; use `ns.Debug` and the `/tales debug` window.
- Values may be secret: read through `ns.Str` / `ns.Num` (as in `StreamMoments/Core.lua`) and skip what is nil.
- Nothing goes to chat without a button click. No popups during combat.
- Chat parts are at most 255 bytes. At most 200 tales. Debug log capped at 1000 lines.
- Confirm every API against the Forever dump (https://atraeau.github.io/WoW-Addons/api.json) before using it.
- Work on branch `tall-tales`. Commit per task. Do not push.

## Review Focus

- A fact with no foe, zone or item (secret or missing): the telling has no `{...}`, "nil" or double spaces.
- A `|` typed into an edited tale: it is sent as `||`, not an "invalid escape code" error.
- An edit with line breaks, or one long unbroken word: parts are still 255 bytes or less and no UTF-8 character is cut.
- Damaged or old saved data (missing tables): loads without errors.
- Selecting another tale or changing level halfway through telling parts: the part counter restarts.

## Shared types

```lua
-- fact
{ kind = "death"|"escape"|"foe"|"boss"|"treasure"|"level", when = number,
  zone = string?, foe = string?, item = string?, level = number?, hp = number?,
  rank = "rare"|"elite"|"rareelite"|"worldboss"? }
-- tale
{ id = number, fact = fact, saved = string? }
-- line
{ lvl = 1|2|3, text = string }   -- 1 Honest, 2 Seasoned, 3 Outrageous; placeholders {zone} {foe} {item} {level} {hp}
```

Tests live in `tools/tests/`, outside the addon folder. Each loads a module with `assert(loadfile("TallTales/<path>"))("TallTales", ns)` and runs from the repo root: `lua5.1 tools/tests/<name>_test.lua`, expected output `OK`.

---

### Task 1: Story writer

**Files:**
- Create: `TallTales/Modules/Teller.lua`, `TallTales/Data/Lines.lua`
- Test: `tools/tests/teller_test.lua`

**Interfaces:**
- Produces:
  - `ns.Lines[kind] = { openings = line[], middles = line[], endings = line[] }`
  - `ns.Tell(fact, lvl, recent, rand) -> string` where `recent` is a string array (mutated, newest last, max 40) and `rand(n) -> 1..n`
  - `ns.ForChat(text) -> string[]`: newlines to spaces, `|` to `||`, split into parts of 255 bytes or less

- [ ] **Step 1: Write failing tests**
  - `test_bank_complete`: for all six kinds and all three slots, each level has at least 5 lines, at least 2 of them with no `{`.
  - `test_no_blanks`: for every kind and level, 200 tellings of `{kind=k, when=0}` contain no `{`, `}`, `nil` or two spaces in a row.
  - `test_uses_facts`: with `foe="Hogger"` a telling never names a different foe, and at least one of 50 contains `Hogger`.
  - `test_avoids_recent`: two consecutive tellings with the same `recent` differ; `#recent <= 40` after 100 calls.
  - `test_for_chat`: `#part <= 255` for a 700-byte sentence text, a 600-byte single word and a run of `é`; no part ends mid-character; `ForChat("a|b")[1] == "a||b"`; `ForChat("a\nb")[1] == "a b"`; `ForChat("   ")` is `{}`.
- [ ] **Step 2: Run** `lua5.1 tools/tests/teller_test.lua`. Expected: FAIL (files missing).
- [ ] **Step 3: Implement** `Tell` and `ForChat`. A line is eligible when its level matches and every placeholder it uses is in the fact. Prefer lines not in `recent` (key = `kind:slot:index`), falling back to any eligible one. Split at sentence end, then space, then a UTF-8 boundary.
- [ ] **Step 4: Write `Lines.lua`**: 15 openings, 15 middles, 15 endings per kind (5 per level). Plain tavern voice, no race or class assumptions. Level 3 may inflate counts and dangers, never change names or places.
- [ ] **Step 5: Run the test.** Expected: `OK`.
- [ ] **Step 6: Commit** `feat(talltales): story writer and line bank`

### Task 2: Tale book, core and TOC

**Files:**
- Create: `TallTales/TallTales.toc`, `TallTales/Config.lua`, `TallTales/Debug.lua`, `TallTales/Core.lua`, `TallTales/Modules/Book.lua`
- Test: `tools/tests/book_test.lua`

**Interfaces:**
- Produces:
  - `ns.BookInit(db) -> db` (fills `tales={}`, `nextId=1`, `recent={}`, `debugLog={}`, `lvl=2`, replacing wrong types)
  - `ns.AddTale(db, fact) -> tale`, `ns.DeleteTale(db, id)`
  - `ns.db`, `ns.On(event, fn)`, `ns.Str(v)`, `ns.Num(v)`, `ns.Print(msg)`, `ns.Debug(...)`, `ns.ToggleDebugWindow(arg)`
  - `ns.NewTale(fact)`: adds the tale, refreshes the window if `ns.Refresh` exists, and prints one "new tale" line, held until `PLAYER_REGEN_ENABLED` if `InCombatLockdown()`

- [ ] **Step 1: Write failing tests**
  - `test_init_repairs`: `BookInit({tales="x", lvl=9})` gives an empty table and `lvl == 2`.
  - `test_cap`: after 201 adds there are 200 tales and id 1 is gone.
  - `test_saved_kept`: with tale 1 `saved="mine"`, the 201st add drops id 2. With all 200 saved, the add succeeds and nothing is dropped.
  - `test_delete`: removes only that id; ids are never reused.
- [ ] **Step 2: Run** `lua5.1 tools/tests/book_test.lua`. Expected: FAIL.
- [ ] **Step 3: Implement.** Copy the patterns in `StreamMoments/Core.lua` and `Debug.lua`. Slash: `/tales` (window), `/tales debug [clear]`, `/tales test`, `/tales help`. TOC order: `Config, Debug, Modules\Book, Data\Lines, Modules\Teller, Core, Modules\Moments, UI\Window`.
- [ ] **Step 4: Run the test.** Expected: `OK`.
- [ ] **Step 5: Commit** `feat(talltales): saved tale book and core`

### Task 3: Noticing moments

**Files:**
- Create: `TallTales/Modules/Moments.lua`
- Test: `tools/tests/moments_test.lua` (stubs `ns.On`, `ns.NewTale` and the unit functions, then fires events)

**Interfaces:**
- Consumes: `ns.On`, `ns.Str`, `ns.Num`, `ns.NewTale`
- Produces: facts only, through `ns.NewTale`

- [ ] **Step 1: Write failing tests**
  - `test_death`: `PLAYER_DEAD` gives `kind="death"` with zone and last enemy; a second within 5 s gives nothing.
  - `test_escape`: `PLAYER_REGEN_ENABLED` alive at 14% gives `escape` with `hp=14`; at 15%, dead, or secret health gives nothing.
  - `test_foe`: a rare or elite dies, seen by `PARTY_KILL` from you or your pet, or by your target dying: one `foe` fact even if both fire. A second elite of the same name in the session gives nothing. Normal mobs and secret GUIDs give nothing.
  - `test_world_boss`: a `worldboss` death gives `kind="boss"`.
  - `test_boss`: `ENCOUNTER_END` success 1 (or `BOSS_KILL`) gives one `boss` fact; success 0 gives nothing.
  - `test_treasure`: your own loot of quality 3 or better gives `treasure` with the plain item name (no link codes); quality 2 or another player's gives nothing.
  - `test_level`: `PLAYER_LEVEL_UP 12` gives `level=12`.
- [ ] **Step 2: Run** `lua5.1 tools/tests/moments_test.lua`. Expected: FAIL.
- [ ] **Step 3: Implement.** Reuse the own-loot check, quality retry and target-death watch from `StreamMoments/Moments.lua`. Remember the last attackable target's name for `death` and `escape`.
- [ ] **Step 4: Run the test.** Expected: `OK`.
- [ ] **Step 5: Commit** `feat(talltales): notice tale-worthy moments`

### Task 4: Window, test command and install

**Files:**
- Create: `TallTales/UI/Window.lua`
- Modify: `README.md` (table row), `docs/USER_GUIDE.md` (Tall Tales section), spec (status: approved)
- Test: `tools/tests/load_test.lua`

**Interfaces:**
- Consumes: `ns.db`, `ns.Tell`, `ns.ForChat`, `ns.DeleteTale`, `ns.AddTale`
- Produces: `ns.ToggleWindow()`, `ns.Refresh()`, `ns.AddSamples()` (one sample of each of the six kinds, for `/tales test`)

- [ ] **Step 1: Write failing test** `load_test.lua`: with stub `CreateFrame` and globals, load every file in TOC order, fire `ADDON_LOADED`, run `/tales test`, and assert 6 tales, then `/tales` without error. Then `test_counter_restart`: with a two-part text, click **Tell it** once, select another tale, click again: the message sent is part 1 of the new tale.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Implement the window** (`TallTalesFrame`, closes on Escape): tale list newest first; Honest / Seasoned / Outrageous; multi-line edit box; **Another telling**, **Tell it**, **Save my version**, **Delete**. A saved tale opens with the saved text. **Tell it** sends one part per click to `SAY` and is labelled `Tell it (1/3)`; the counter restarts when the tale, level or text changes. Send with `C_ChatInfo.SendChatMessage`, falling back to `SendChatMessage`.
- [ ] **Step 4: Run all tests.** `for f in tools/tests/*_test.lua; do lua5.1 "$f" || exit 1; done`. Expected: `OK` four times.
- [ ] **Step 5: Update the docs, commit** `feat(talltales): window and docs`
- [ ] **Step 6: Install** by copying `TallTales/` to `D:\Gaming\World of Warcraft\_forever_\Interface\AddOns\TallTales\`.
- [ ] **Step 7: Hand Josh the in-game checks:** `/reload`; `/tales test`; `/tales`; try each level; **Tell it** outdoors; die once; `/reload` and confirm tales remain; `/tales debug` for errors.
