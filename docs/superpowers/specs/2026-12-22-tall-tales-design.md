# Tall Tales: design

Status: DRAFT, awaiting Josh's approval.

## Intent
A roleplaying addon for WoW Forever that turns things your character really did into stories they can tell in a tavern. Josh asked for something unlike existing RP addons.

## Goals
- Notice tale-worthy moments while you play, with no input needed.
- Write an in-character telling of each one, from honest to outrageous.
- Let you edit it, then say it aloud with a click.
- Work when nobody else has the addon.

## Non-goals
- Character profiles, custom items or quests (Total RP 3 covers these).
- Addon-to-addon messaging.
- AI or any outside app.

## Anti-goals
- Tellings that obviously repeat.
- Anything posted to chat without a click.
- Popups or noise during combat.

## Constraints
- `## Interface: 16001`, plain Blizzard Lua, no libraries.
- Follow `WoW Addons\CLAUDE.md`: no semicolons, no stray globals, `/tales debug` window with a capped saved log.
- Some values are secret in combat. Check `issecretvalue` and skip what can't be read; never guess.
- Chat messages are limited to 255 characters.
- Outdoors, `/say` is expected to need a button click (confirm in game).

## Approaches
| Approach | Good | Bad |
|---|---|---|
| **A. Built-in story writer (chosen)** | Instant, no setup | Repeats unless the bank is large |
| B. You write, addon records facts | Your voice, never repeats | Too much typing mid-game |
| C. AI through an outside app | Most variety | Needs an app and UI reloads |

Josh chose A. From B: your edited lines can be saved and reused.

## Moments (first version)
Names below were found in the community Forever API dump (atraeau.github.io); behaviour is untested in game.

| Tale | How it is noticed |
|---|---|
| Death | `PLAYER_DEAD`, with zone and last readable enemy |
| Narrow escape | `PLAYER_REGEN_ENABLED` while alive with health under 15% |
| Great foe | Kill of a rare or elite (`PARTY_KILL`, `UnitClassification`) |
| Boss | `ENCOUNTER_END` with success |
| Treasure | `CHAT_MSG_LOOT`, your own loot of blue quality or better |
| Coming of age | `PLAYER_LEVEL_UP` |

Narrow escape uses health at the end of the fight, because health during it may be unreadable. A dip that you heal before the fight ends is missed.

## Telling
- Each tale stores **facts** (type, zone, foe or item, level, date). Wording is built from the facts.
- A telling is opening + middle + ending, drawn from a bank per moment type.
- Three embellishment levels: **Honest**, **Seasoned**, **Outrageous**. Outrageous may inflate counts and dangers; names and places stay true.
- Recently used pieces are remembered and avoided.
- Missing facts pick lines that don't need them, so no blanks appear.
- Longer tellings split at sentence ends into parts, one click per part.

## Window
`/tales` opens it: a list of tales (newest first), the embellishment choice, the telling in an editable box, and buttons **Another telling**, **Tell it** (`/say`), **Save my version**, **Delete**. A one-line chat notice announces a new tale after combat.

## Saved data
`TallTalesDB`, per character: up to 200 tales (oldest dropped, saved versions kept), recent-line memory, debug log.

## Layout
`Forever-Addon\TallTales\`: `TallTales.toc`, `Config.lua`, `Debug.lua`, `Core.lua`, `Modules\Moments.lua`, `Modules\Teller.lua`, `Data\Lines.lua`, `UI\Window.lua`. Copied to `_forever_\Interface\AddOns\` for testing.

## My calls (change any)
- Name "Tall Tales", command `/tales`.
- Three levels, not a free slider.
- `/say` only; party and `/yell` can come later.
- About 15 openings, 15 middles and 15 endings per moment type, written in a plain tavern voice that suits any race or class.

## Left to the builder
Window styling, exact line text, internal structure.

## Testing
I can't run WoW here. Josh tests in game, including a `/tales test` command that creates one sample tale of each type.
