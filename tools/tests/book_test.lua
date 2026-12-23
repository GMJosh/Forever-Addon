local ns = {}
assert(loadfile("TallTales/Modules/Book.lua"))("TallTales", ns)
local function fact() return { kind = "death", when = 0 } end

-- test_init_repairs
local db = ns.BookInit({ tales = "x", lvl = 9 })
assert(type(db.tales) == "table" and #db.tales == 0 and db.lvl == 2)
assert(db.nextId == 1 and type(db.recent) == "table" and type(db.debugLog) == "table")
db = ns.BookInit({ tales = { "junk", { id = 7, fact = fact() }, { id = 8 } } })
assert(#db.tales == 1 and db.nextId == 8, "bad entries dropped, ids continue")
assert(ns.BookInit(nil).lvl == 2)

-- test_cap
db = ns.BookInit({})
for _ = 1, 201 do ns.AddTale(db, fact()) end
assert(#db.tales == 200 and db.tales[1].id == 2)

-- test_saved_kept
db = ns.BookInit({})
for _ = 1, 200 do ns.AddTale(db, fact()) end
db.tales[1].saved = "mine"
ns.AddTale(db, fact())
assert(db.tales[1].id == 1 and db.tales[2].id == 3)
for _, t in ipairs(db.tales) do t.saved = "mine" end
ns.AddTale(db, fact())
assert(#db.tales == 201 and db.tales[201].id == 202)

-- test_delete
db = ns.BookInit({})
ns.AddTale(db, fact()) ns.AddTale(db, fact())
ns.DeleteTale(db, 2)
assert(#db.tales == 1 and db.tales[1].id == 1)
assert(ns.AddTale(db, fact()).id == 3)
-- lore is on unless turned off
assert(ns.BookInit({}).lore == true and ns.BookInit({ lore = false }).lore == false)
print("OK")
