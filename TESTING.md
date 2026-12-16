# Writ Planner test checklist

## Offline

From the repository root run the following in a development environment with Lua 5.1 and Python 3.10 or newer.

```sh
find WritPlanner tests -name '*.lua' -exec luac5.1 -p {} +
lua5.1 -e "dofile('tests/run.lua') dofile('tests/client.lua')"
python3 scripts/package.py v0.1.0
```

Optional adapter contract with a local Auctionator 359 installation, using mock prices, events and lists and its actual v1 functions.

```sh
lua5.1 tests/auctionator.lua "/path/to/Interface/AddOns/Auctionator"
```

The development run used Lua 5.2 via lua.vm.js, outside WoW. Syntax loading, 27 unit groups, 120 exhaustive small-instance comparisons and the mocked client exercise passed. The installed Auctionator 359 contract also passed. The release workflow targets Lua 5.1. These are offline results, not an in-game sign-off.

## Live checklist

Use a test character first. Enable Lua errors if desired. Keep spending and turn-ins manual. Record the client build, locale, faction, level, scan time and addon versions. Repeat on both factions.

- [ ] Start with only Writ Planner enabled. Confirm all five views, minimap visibility, search with Enter, row paging, details, item links, column choice and saved sort order.
- [ ] Repeat after enabling Auctionator 359. Run a full scan. Check at least one common item, an unsold item, a stale quote and one exact quantity against Auctionator. Verify that manual overrides clear on blank.
- [ ] Alliance sees Azeroth Commerce Authority and Marcy Baker. Horde sees Durotar Supply and Logistics and Dokimi. Compare the current standing and Diplomat rank to the client. Test manual values and clear them.
- [ ] Verify level gates at 10, 20 and 35. Inspect an owned writ, an accepted writ without its item, a ready quest, an abandoned quest and a completed quest. Inspect a completed item link for a warning.
- [ ] Test 200 Crafted Solid Shot with 73 units owned. The list must request 127. Open the bank, close it, switch among bank modes and check the snapshot timestamp.
- [ ] Generate Next and Custom plans. Test a zero budget, current gold, unreachable Exalted, empty candidates, an excluded writ, and a locked writ over budget. Confirm a payout can never increase upfront purchasing power.
- [ ] Compare with three hand-calculated candidates. Test Expected with no samples, record one pouch, then check recorded mean, sample count and Optimistic. Check that unrelated gold does nothing.
- [ ] If eligible, check Special Deliveries before acceptance, at two of three, after the third writ, and after turning in the bonus quest. No repeated 4,000 credit.
- [ ] Back up any preexisting list named Writ Planner. Export each missing-item mode. Verify unrelated lists are intact. Inspect exact searches, quantities and plain text. Buy only if desired, refresh, review and regenerate.
- [ ] Check two deliveries to the same NPC, one object and one moving recipient. Try native waypoints and optional TomTom separately. Test correction and reset, manual ticks and actual turn-ins.
- [ ] Resize, move and reopen. Use /reload. Verify saved selection, locks, bank history and position. Switch characters and verify no completions, manual prices or plans leak. Check account-wide payout observations are retained.
- [ ] Check repeated inventory and AH updates with the window closed. Confirm the next opening is current, no continuous solver activity or Lua errors, and no scans or purchases started by the addon.
