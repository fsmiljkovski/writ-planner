# Writ Planner

Compare one-time Craftsman's Writs in WoW Forever, plan a standing or budget, then buy only missing items and group deliveries. This independent addon has no required dependencies. It never buys, bids, accepts or turns in a quest.

**0.1.0 is a test build for Forever 1.60.1, interface 16001.** It has offline tests and still needs in-game verification. The catalog covers 150 writs, 103 destinations and 30 zones. See [data checks](DATA_SOURCES.md) and [testing](TESTING.md).

## Install

1. Close the client. Download the install ZIP from Releases. Extract its single `WritPlanner` folder into the Forever installation's `_forever_\Interface\AddOns\` directory.
2. The checked Windows installation uses `D:\Games\World of Warcraft\_forever_\Interface\AddOns\WritPlanner\WritPlanner.toc`. Ensure there is only one WritPlanner folder level.
3. Start Forever. Enable Writ Planner and optionally Auctionator in AddOns. Use `/writplanner` in game. The shorter commands `/writ` and `/writs` may conflict with other addons.

## First plan

1. Run a full scan at the Auction House with Auctionator. Open Writ Planner and press **Refresh**. The header counts fully quoted writs. Check current listings before buying. Cached prices do not guarantee stock, unit prices or stack sizes.
2. Choose **Plan next standing** or open **Planner**. **Upfront** minimizes cash needed for a target with Include inventory. **Budget** maximizes reputation within the entered amount or your current gold. Enter gold as `2.50` or `2g 50s`. Future payouts never fund purchases.
3. Use **All Writs** to add, remove, lock or exclude individual writs. Search with Enter. Click a header to sort or a row for details. Click an icon for its link or Shift-click into chat. Use Columns and Fields for additional metrics. View Completed to audit finished quests.
4. Press **Calculate** to replace the current selection while honoring locks and exclusions. Selections persist per character. After inputs change, recalculate or review and save before exporting.
5. Select All, Writs or Items and press **Auctionator** to replace only the list named **Writ Planner**. Avoid using this reserved list name for unrelated searches. **Copy list** offers a plain-text alternative. Buy manually. Refresh and regenerate as needed.
6. Check **Delivery** for stops and points. Bring your accepted writ if the objective still requires it. Ticks are reminders. Confirmed turn-ins remove entries. Check the quest marker in game, especially for moving NPCs.

## Interpreting the numbers

| Display | Meaning |
| --- | --- |
| Market | Full writ price plus the full stack's market value |
| Upfront | Missing purchases after accepted quests and inventory |
| Expected net | Upfront less the mean you recorded for the tier |
| Net | Upfront less the selected reward scenario |
| Rep/g | Reputation divided by the chosen cost in gold |
| Per 100 | Gold needed for 100 reputation |
| ? | Missing quote, reward, progress or other unknown |
| No cost | Zero or negative denominator. See profit separately. |

**Payouts.** In Settings, record each newly opened Coin Pouch manually in its correct tier. Expected uses the rounded sample mean. No average is assumed before your first observation. Conservative stays unknown where the minimum is unverified. Optimistic uses the published ceiling. Ignore uses zero by explicit choice. Small samples are uncertain. Possible profit at the ceiling is not a prediction. Net excludes missing estimates. Profit requires a positive observed expected margin as well as a positive modeled margin. An empty result can mean more observations are needed.

**Inventory.** Include uses missing units. Ignore charges for all crafted items in the ranking. Market values even an owned writ. Actual upfront totals, budget limits and shopping always use missing purchases. A consumed or already held writ is never repurchased. Bags are the default. Live bank needs an open bank. Cached bank shows the last snapshot when closed and can be stale. Retrieve those items before delivery.

**Reputation.** Diplomat uses the active Legacy rank if available. A manual rank replaces it. Settings accepts absolute reputation points with Neutral at 0, Friendly at 3,000, Honored at 9,000, Revered at 21,000 and Exalted at 42,000. The custom goal is an additional amount. Special Deliveries counts once only with confirmed active progress. Turn that quest in separately to receive the projected bonus. External prerequisites are informational only.

**Recommendations.** The current eligible pool is ranked by modeled cost per useful point. When a payout is unavailable the row uses its cost before payouts. Preference tiers default to the top 15%, 35%, 65% and 85% cutoffs. Details explain the rank. Use the planner for combinations. Travel and Balanced favor clusters heuristically. Delivery groups nearby stops by zone and recipient without claiming a fastest route.

## Commands and corrections

Use `/writplanner refresh`, `settings`, `all`, `planner`, `delivery`, `overview` or `resetwindow` after the command. Drag the title area or the lower-right corner. Use the minimap icon or hide it under Settings.

Without Auctionator, set per-unit prices in Details. Blank clears a manual price. Auto, marked done and marked open cycle per character. Confirmed completions cannot be forced open. **Correct stop** accepts map ID, X and Y percentages and recipient name separated by commas. Blank restores the reference location. These corrections persist account-wide. Other catalog changes are described in [development](DEVELOPMENT.md).

## Limitations

- Tested offline with mocked game APIs. Neither live gameplay nor the remote workflow has been certified by those tests.
- English labels and fallback names. Item links and AH names depend on client data loading. No extra pricing providers or independent scans.
- The addon does not observe gold changes automatically, model temporary reputation buffs or infer retroactive bonus credit outside the active quest log. If reputation is unavailable, use the manual setting to enforce the exact standing cap.
- No travel-time estimates. Some spawn coordinates are approximate. Native waypoint support is checked on use. TomTom is optional.
- Free software under [GPL version 3](LICENSE). See [notices](NOTICE.txt), [changelog](CHANGELOG.md) and [roadmap](ROADMAP.md).
