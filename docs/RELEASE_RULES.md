# Release rules

Standing order from the owner (2026-12-07), for **every build pushed to GitHub**.

## README.md

- Near the top, under the intro, a **Requirements** callout names the game version and every framework the mod needs,
  with a link down to the [Requirements](../README.md#requirements) section. Keep it in step with that section.
- **Latest changes** holds only the **last five builds on GitHub**, newest first. When a build is pushed, it goes on
  top and the oldest of the five comes out (it stays in the CHANGELOG).
- Each build is `### Build N (date): title` followed by a `| Feature | State |` table. Set the date to the day it is
  pushed (a build waiting for its push says "next push, not yet on GitHub").
- After the five builds, a line points readers to [CHANGELOG.md](../CHANGELOG.md).
- The **Features** section is kept up to date every build (keys, numbers, switches), not only Latest changes.

## CHANGELOG.md

- Every build since the first commit, **newest first**, in the same format as the README: a heading per build and a
  `| Feature | State |` table. No five-build cap.
- A pushed build's entry is the same table as in the README. When a later build changes or removes a feature, the old
  row's state can say so.

## State column

| State | Meaning |
| --- | --- |
| Working | Seen working in a play test |
| Needs testing | Built and checked by the compiler, not yet confirmed in game |
| Replaced in Build N | Changed later; see that build |
| Removed | Taken out |

States move to **Working** once the owner (or a tester's log) confirms them in game.

## Before any push

- The owner tests in game and says the build is ready; nothing is pushed before that.
- The owner sees a preview of the rewritten README first.
- No spike or test-only code in the branch.
