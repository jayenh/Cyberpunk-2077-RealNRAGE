# Generators

- `names.py` + `gen.py` write `mod/r6/scripts/RealNRAGE/Core/Names.reds` (per-faction name tables). Lists are
  append-only: saves store indices into them.
- `chrome.py` reads a dump of the game's `Character.*` record names (path in `RN_RECORDS`, default `records.txt`) and
  writes `chrome.json` (records per faction, tier and body). `genchrome.py` turns `chrome.json` plus the hand-picked
  Tyger Claws tiers into `Core/Chrome.reds`.

```bash
python3 tools/gen/gen.py
RN_RECORDS=/path/to/records.txt python3 tools/gen/chrome.py   # only when the game's records change
python3 tools/gen/genchrome.py
```
