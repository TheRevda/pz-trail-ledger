# Trail Ledger

A **Project Zomboid Build 42** inventory mod for one question before a supply run: what am I actually carrying?

Press **F10**, or right-click the world and choose **Open Trail Ledger**, to see a compact checklist. It counts carried supplies, follows nested bags, and compares them with reserve targets saved on the survivor. Nothing is spawned, consumed, moved or repaired by the released mod.

## The checklist

| Group | Included |
| --- | --- |
| Clean dressings | Clean bandages and ripped sheets; dirty dressings excluded |
| Standard batteries | `Base.Battery`; not vehicle batteries, and not remaining charge |
| Loose nails | `Base.Nails`; boxed nails must be unpacked first |
| Sealed canned food | Beans, corn, peas, tomatoes, sardines, soup and tuna; opened cans excluded |

Counts are inventory entries, not crafting uses, food calories or battery charge. Ground items, nearby containers, vehicle storage and other survivors' bags are outside the scan. Repeated references and container cycles are visited once. A 32-level nesting budget prevents pathological scans; the UI reports when that limit is reached.

Targets range from 0 to 999. Zero disables a shortage. Use the minus/plus buttons to adjust them, filter to shortages, or refresh immediately. While open, the window refreshes every two seconds. English and Brazilian Portuguese are included using Build 42 JSON localization.

## Install

1. Download the ZIP from [Releases](https://github.com/TheRevda/pz-trail-ledger/releases).
2. Extract `TrailLedger` into `%USERPROFILE%/Zomboid/mods`. Keep both `common` and `42` inside it.
3. Enable **Trail Ledger** in Mods, then enable it for a disposable new save first.
4. Press F10 in-game. If another mod uses that key, use the right-click menu instead.

Targeted to the installed **42.22.2** API. Build 41 and multiplayer synchronization are not supported or claimed. The mod does not require a private SDK or external library at runtime.

## Development

```text
python -m pip install lupa==2.8
python -m unittest discover -s tests
```

Tests run the policy in **Lua 5.1**, check all Lua syntax, validate translations and inspect the read-only adapter. Lupa is a development dependency only. [Validation notes](docs/validation.md) separate portable tests from game checks.

This is an original, AI-assisted portfolio project. Source and text are MIT licensed; it is not affiliated with The Indie Stone or Alderon Games. No game binaries or art are included.
