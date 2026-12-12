# Validation — Trail Ledger 0.1.0

## Native game check

Checked on 2026-12-12 in Project Zomboid **42.22.2**, using a separate `-cachedir` profile and disposable single-player survivor. Normal saves were not used. The released mod has no item-spawning code.

The world context menu opened the actual panel. An edited bandage reserve of 5 survived quitting and reloading the survivor. An opt-in fixture then exercised the production inventory adapter against real Java inventory objects: ten assertions passed, with zero failures. The fixture creates test supplies only in that isolated profile and is excluded from the release archive.

[Native assertion report](native-test-report.txt) · [Fixture source](../scripts/native_fixture.lua)

![Actual in-game panel after native inventory checks](images/panel.png)

The screenshot shows one clean bandage, two batteries (one inside a bag), and one sealed can. The targets and shortage values come from the actual survivor inventory. The minus button uses an ASCII glyph for the game font. F10 avoids the game's F8 guide binding; opening through the context menu was visually verified. The F10 binding is present in code but a sustained key-input check was not performed.

## Portable checks

Five Python test cases pass, including 13 Lua 5.1 policy assertions, compilation of all production Lua, translation parity, read-only adapter checks and Build 42 packaging layout. CI repeats these checks on Linux. They cover nested bags, shared references, cycles, depth limits, malformed targets and excluded dirty dressings.

## Scope and remaining work

Single-player Build 42.22.2 only. Multiplayer, split-screen, Build 41, very large modded inventories and a full Portuguese UI playthrough have not been validated. Counts represent inventory entries, not remaining charge or crafting uses. No workshop publication is claimed.

## Reproduce the native fixture

Run `scripts/prepare_test.py`, then `scripts/prepare_native_fixture.py`, and launch the installed game with the generated TestProfile as `-cachedir`. First create a disposable survivor, open the panel, set the bandage target to 5, quit and reload. The fixture requires the isolated profile marker under `TestProfile/Lua`; do not install the fixture into a normal save. See the scripts before running: they deliberately add test items to that disposable survivor.
