# Tall Tales: lore and titles

Status: approved 2026-12-22.

## Intent
Make Tall Tales work with Josh's lore addons: real lore in the telling, and Loremaster titles as tales.

## Approaches
| Approach | Good | Bad |
|---|---|---|
| "Read the lore" button calling `/lore` | Copies nothing | Lore is not part of the spoken tale |
| **Copy one-line summaries (chosen)** | Lore is spoken, works without Lore Forever | Goes stale until regenerated; CC BY-SA terms apply |

## Lore in tellings
- A script, `tools/build_lore.py`, reads the installed Lore Forever data and writes `TallTales\Data\Lore.lua`: name, one-sentence summary and source article for people, items, zones, subzones, cities and dungeons. No quests or full articles.
- A tale looks up its foe, then its item, then its zone, by exact name. No match means no lore.
- The telling ends with `They say: <summary>`. The summary is never altered at any embellishment level.
- A checkbox, **Add lore**, turns this off. On by default.
- Lore sentences are quoted as written, so one may contain "it".

## Title tales
- A new Loremaster Forever title makes a "title" tale using the exact title name.
- Titles read from `LoremasterForeverCharDB` at login and shortly after a quest turn-in. Titles held on first run are recorded silently.
- Without that addon, nothing happens.

## Licence
`Lore.lua` is CC BY-SA 4.0 (some entries 3.0), not MIT. Its header, the README and the window credit Lore Forever, the Warcraft Wiki and Wowpedia; each entry keeps its source article. The repo is public, so this applies once pushed.

## Non-goals
The other two quest addons; editing any other addon.
