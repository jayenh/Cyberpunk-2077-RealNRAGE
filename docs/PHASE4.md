# Phase 4: NPC consistency

Plan: https://claude.ai/artifact/2Ed8aC8aWf9kDAPcppMiuD. Decisions (James 19:59): follow the plan's recommendations; named
characters (Claire at the Afterlife...) are never renamed by the mod.

## Step 1: people registry

- `RNPerson` keeps `charID` (the Character record) and `named`. A person is `named` when the NPC's own display name is not
  empty, not "Vendor" and not their shop's name. Named people keep the game's name (`Name()` reads the record's display
  name, falling back to the shop name, never a made-up one). Everyone else still gets a generated name from their id.
- Visit takes the NPC's record id and display name from the shop screen hook and from vendor talk; the log says
  "named character" or "generic vendor" for each first visit so a wrong guess shows up in `gamelog.log`.
- Opinion = like - fear/2. Shop prices follow it: friends (20+) up to 10% off, wronged or frightened (-20 or below) up to 15% more
  (`RNStreetRules.OpinionPrice`, applied in `Hooks/VendorPriceHook.reds` next to the full-heat markup).
