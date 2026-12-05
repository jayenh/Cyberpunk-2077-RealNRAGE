# Phase 5: a seamless world (built script-only)

Plan: https://claude.ai/artifact/EbD7Y58fhAZj8KyqyvPZSv. This is what was built and what was decided.

## Decisions (James 22:35 asked me to decide and report)

| Decision | Choice | Why |
| --- | --- | --- |
| Data tool | **No TweakXL dependency.** The spike proved TweakXL works on 2.5, but everything Phase 5 needs can be done from script with the game's own systems | Players install nothing extra; fewer things to break on a game update |
| Vehicles on by default? | **Off** (Settings > Gang vehicles) | Unproven in play; the plan said off first, on once tested |
| Density presets before vehicles | **Yes**, shipped in Phase 4b (Settings > Event density) | As planned |
| Police tolerance per gang | **Not built** | Needs the game's attitude/prevention data tables; no script switch for it. Left as a future data-tool step |
| Civilian reactions | **Left to the game** | Civilians already flee gunfire and fights; clashes and street groups trigger that without extra code |
| Faction-branded cars | **Not built** | The branded records could not be confirmed in 2.5's tweakdb; generic gang-style cars (all confirmed to exist) are used |

## What was built

- **War state shown on the street.** A street group's rival clash (two gangers of another faction nearby; the game's own hostility does the rest) now happens 65% of the time when the group's faction is at war (30% otherwise). The war state comes from the Phase 3 world sim (RNTurfSystem relations).
- **Gang cars at the kerb (experimental, off).** With Settings > Gang vehicles ON, 40% of street groups have a car parked at the nearest road to V (from the game's police spawn system, `GetNearestRoadFromPlayerInfo`), only if that road point is within 35 m of the group, 25+ m from V and out of sight. Cars: archer_quartz, makigai_maimai, thorton_colby, villefort_cortes, archer_hella, mahir_supron (checked in tweakdb.bin). The car leaves with the group. Log lines "street car: ...".
- **Ambient life** is the sum of the above plus street groups, clashes, infighting and the hourly world. Density (Settings) scales how often.

## Not built, and why

Hunters arriving by driven vehicle and cars joining traffic need driving AI commands that cannot be tested without the game; they stay in the plan as future work behind the Gang vehicles setting.
