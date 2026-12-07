# Languages

RealNRAGE has two kinds of text.

| Text | Where it lives | Translatable |
| --- | --- | --- |
| Journal jobs (quest titles, descriptions, objectives) and the fixers' phone threads | `tools/assets/text/<lang>.json`, packed into `RealNRAGE.archive` | Yes |
| Everything else: menus (GANGS, WORLD, CONTACTS, SETTINGS), notices, texts in CONTACTS, vendor talk, names and titles | the scripts (`mod/r6/scripts/RealNRAGE/`) and `tools/gen/` | Not yet: English only |

## How the journal text works

- `tools/assets/text/en-us.json` holds every line. The build stops if a line is missing.
- The game reads journal text through ArchiveXL's `localization: onscreens:`. The build writes one line per game
  language into `RealNRAGE.archive.xl`, so no language ever sees a bare key.
- A language with its own `text/<lang>.json` gets its own file. A line it has not translated yet falls back to English.
- Every other language reads the English file.

## Adding a language

1. Copy `tools/assets/text/en-us.json` to `tools/assets/text/<lang>.json`, using the game's code: `ar-ar`, `cz-cz`, `de-de`,
   `es-es`, `es-mx`, `fr-fr`, `hu-hu`, `it-it`, `jp-jp`, `kr-kr`, `pl-pl`, `pt-br`, `ru-ru`, `th-th`, `tr-tr`, `ua-ua`,
   `zh-cn` or `zh-tw`.
2. Translate the values; keep the keys. Delete a line to leave it in English.
3. Run `tools/pack.ps1` (see SETUP.md). The build prints how many lines each language has.

## Rules the build checks

- Keys must be ones the journal uses.
- No `{placeholders}`: journal text is fixed when the archive is built, so it cannot be filled in at run time.
- English lines must not name a gang, district or person. The same line serves every job; who and where are on the map
  pin and in the mod's own menus. The fixers' names come from the game's own contacts.
- At most 220 characters, no stray or doubled spaces, no empty lines.

Vendor talk lines (`tools/gen/gendialogue.py`) are checked too: no empty lines, no stray or doubled spaces and at most
160 characters. News intros may end in a space, because the news item follows straight on.
