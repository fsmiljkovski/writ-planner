# Writ Planner 0.2.1

## Movable minimap button

- Drag the round writ icon around the edge of a round or square minimap. Its position is saved across sessions.
- Left-click to toggle Writ Planner. Right-click to open Settings.
- Click **Minimap** in Settings to cycle through **Movable**, **Locked** and **Hidden**.
- Type `/writ reseticon` to show, unlock and reposition the button.

Extract the attached **WritPlanner-v0.2.1.zip** into `_forever_\Interface\AddOns` and replace the existing WritPlanner folder. No extra libraries are required.

Tested with simulated client events. Live in-game testing is still pending.

---

# Writ Planner 0.2.0

## Zone planning and reputation milestones

- Click **Zone**, then **Value** in All Writs. Excellent, Good, Average, Expensive and Poor now sort by rating within each zone. The zone picker shows matching counts. Use **Ungroup** to rank all zones together.
- Delivery shows writ counts, ready items, stops and reputation for each zone. Open one for a recipient checklist. A Special Deliveries return appears separately when it contributes to the projection.
- Milestones shows the cheapest upfront plan for each standing. It distinguishes a permanent shortfall from eligibility, price and budget limits. Compare shows the cost of reducing zones and stops.
- Overview adds quick actions, price coverage and expected net cost. Expected losses and break-even take precedence over the maximum payout. Settings lets you set your minimum rep per gold for price limits.
- Shopping shows remaining units and costs, exact searches, price changes, alternatives and manual spending. Unrelated price changes no longer block export. Use **Paid** for items still in the mailbox.
- Pouch detection checks the opened item, inventory and loot income. Review uncertain samples in Settings. Buy or craft compares learned writ recipes with Auctionator and vendor costs.

Extract the attached install ZIP into `_forever_\Interface\AddOns`. Existing saves migrate on load. Review old plans once before exporting. All purchases and quest interactions stay manual.

Tested offline with Lua 5.1 and simulated game events. Live Forever gameplay still needs verification. Zone plans are estimates. Check listings and pouch amounts in the client.

---

# Writ Planner 0.1.0

Initial Forever test build, 16 December 2026.

- Added 150 one-time writs and 103 delivery stops.
- Added Auctionator v1 and manual prices, owned-stock adjustments, tier pouch samples and per-character quest tracking.
- Added target, budget, modeled net, profit, low-travel and balanced planning. Special Deliveries is gated on active progress.
- Added a five-view UI, item tooltips, manual list export and native or TomTom waypoint support.
- Added automated tests, packaging checks and the manual Alliance and Horde test matrix.

Live client QA remains open. Pouch minimums and population averages are unknown. Route estimates are heuristic. Always check item availability and quest status in the client before spending gold.
