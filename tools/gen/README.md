# Generators

- `names.py` + `gen.py` write `mod/r6/scripts/RealNRAGE/Core/Names.reds` (per-faction name tables). Lists are
  append-only: saves store indices into them.
- `chrome.py` reads a dump of the game's `Character.*` record names (path in `RN_RECORDS`, default `records.txt`) and
  writes `chrome.json` (records per faction, tier and body). To add a faction, add it to `F` in `chrome.py`. `genchrome.py` turns `chrome.json` plus the hand-picked
  Tyger Claws tiers into `Core/Chrome.reds`, for every faction in `chrome.json`.

- `epithets.py` + `genepithets.py` write `Core/Epithets.reds`: titles survivors earn, grouped by how they nearly died
  (append-only too: saves store index + 1). The generator refuses duplicates.
- `dialogue.py` + `gendialogue.py` write `Core/Dialogue.reds`: what V and vendors say when V asks for news or a lead
  (`Nemesis/Talk.reds`). N54 headlines save pool and line numbers (Head* and Boss* pools): add new pools and lines
  at the end only. Other pools save nothing and can be edited freely. The generator refuses
  duplicates and unknown placeholders.

```bash
python3 tools/gen/gen.py
RN_RECORDS=/path/to/records.txt python3 tools/gen/chrome.py   # only when the game's records change
python3 tools/gen/genchrome.py
python3 tools/gen/genepithets.py
python3 tools/gen/gendialogue.py
```

## Personal gang texts

`gengangtexts.py` builds `mod/r6/scripts/RealNRAGE/Core/GangTexts.reds` from `gangtexts/<Gang>.txt`: a gang member's
own texts to V by gang, personality (hothead, climber, savage, loyalist, cold, snake, coward; see `RNPersona` in
`Core/HuntTexts.reds`) and type (`back`: back in their seat, not hunting; `coming`: the warning before a hunt; `both`:
back and hunting at once). At least 12 lines per section, no line used twice anywhere. A sent text saves only
persona * 100 + line index: reword freely, but add new lines at the end of a section and never remove or reorder.
