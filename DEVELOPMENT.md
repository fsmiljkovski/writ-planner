# Maintaining Writ Planner

The TOC is the load-order manifest. All modules share WoW's private addon namespace. There are no runtime dependencies or external services. Keep the project limited to Craftsman's Writs.

## Structure

- Data/Catalog.lua contains versioned tier rules, standing boundaries and faction lookup. Data/Writs.lua contains stops, maps and individual registrations. Edit a single row by writ ID. An optional final options table accepts faction, quests keyed by faction, destinations keyed by faction and requires for a verified prerequisite. Populate new rows only with supported data, update dataVersion and tests, and record sources. Nil means unknown. Do not infer missing IDs.
- Core/Storage.lua sanitizes schema 2 and imports the schema 1 prototype fields. WritPlannerDB holds UI preferences, corrections and tier sample aggregates. WritPlannerChar is saved per character, including realm-specific manual prices, actual turn-ins, overrides, selected IDs, costs settings, delivery reminders and cached bank counts. Only aggregate payout statistics persist.
- Services isolate external calls. Auctionator failure never becomes a zero quote. Character.lua reads Diplomat, current faction, quest flags and stock. Core/Model.lua joins a snapshot and computes a bounded input fingerprint. Events debounce bursts, invalidate quotes on Auctionator callbacks, and recalculate only when shown. Bank visits and confirmed turn-ins still update their local records.
- Engine contains testable arithmetic, optimization and grouping. UI reuses frames for paged views. No OnUpdate polling. Click handlers alone initiate search, list replacement and waypoints.

## Optimization and limits

Each eligible ID appears once. A choice includes actual upfront copper, an objective score and reputation. Within a reputation class, equal differences between score and cash mean the cheapest k candidates minimize both costs for a fixed k. Generate those prefixes plus mandatory locks. Current data has 150 distinct required item IDs. For future shared stock, enumerate only the subsets within that item group in ascending writ ID order. Stop and ask for manual selection above ten sharing one item.

Dynamic programming joins groups. Each state records capped target progress and bonus progress through three writs. Keep nondominated score/cash alternatives when the cash constraint matters. For equal outcomes use smaller cost, smaller cash outlay, fewer writs and stable ID ordering. No negative reward is added to available cash. Net may deliberately include extra profitable selections. Budget maximizes capped reputation. Profit minimizes total modeled net cost only among observed positive-margin candidates. Unknown inputs are excluded where needed. A failed target returns the best feasible reputation in the priced eligible pool. An impossible lock fails explicitly.

Travel uses reciprocal zone and recipient frequencies among eligible candidates. Balanced applies a 25% weight to this effort in its cost score. Two prefixes per tier preserve cheap and clustered options. These objectives are heuristic. They do not solve travel time or shortest paths. For a fixed selection the delivery view groups by continent, current zone, zone volume and stop volume. Actual route information can differ. Live stock, unverified reward minima, temporary buffs and unobserved quests are outside the model.

The solver yields after 1,400 transitions and resumes using C_Timer.After. A state-count guard reports excessive complexity instead of claiming a result. Existing jobs are cancelled on input change or close. For release validation see [TESTING.md](TESTING.md).

## Release

Change the TOC and module versions together. Run offline checks and package with Python. Push main, then push the matching version tag. The release workflow checks syntax, runs the suite, validates the archive, and publishes the ZIP to the repository's Releases. Manual workflow dispatch accepts the same tag. A private repository limits download access to authorized GitHub accounts. Share the self-contained install ZIP directly for private testing.
