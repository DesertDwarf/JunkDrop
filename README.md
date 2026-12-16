# JunkDrop

Deletes the lowest-value items in your bags with one command or one click, so you can keep looting when your bags are full. For World of Warcraft retail, Classic Era and World of Warcraft: Forever.

**JunkDrop deletes items. It does not sell them, and deleted items cannot be recovered.** By default it only considers Poor (grey) items.

## Install

1. Close WoW.
2. Copy the `JunkDrop` folder into your client's `Interface/AddOns` folder.
3. Start WoW and make sure JunkDrop is enabled in the AddOns list on the character select screen.

## Commands

Type `/jd` or `/junkdrop`, followed by any of these options:

| Command | What it does |
| --- | --- |
| `/jd` | Delete the next stack in line. The first time, a warning asks you to confirm |
| `/jd 3` | Delete the next 3 stacks, one click each (see below) |
| `/jd all` | Delete every stack that qualifies (cannot be combined with a number). The first time, a warning asks you to confirm |
| `/jd list` | Delete nothing; show the next stack in line. Handy for deciding whether a new item is worth looting |
| `/jd list 3` or `/jd list all` | Show the next 3 stacks, or every stack, in delete order |
| `/jd debug` | Show every stack found, in delete order, and mark the ones deleted. On its own it still **deletes** as usual; `/jd list debug` only looks |
| `/jd options` | Open the settings under Options > AddOns > JunkDrop (right-clicking the bar item does the same) |
| `/jd reset` | Reset every setting to its default. It asks first, because it also clears your Never delete words |
| `/jd help` | List the commands |

The game allows only one delete per click or key press. When there is more than one stack to delete, JunkDrop deletes the first and then asks about each of the others, one **Delete** button press at a time.

Options can be combined, for example `/jd list 3` or `/jd 3 debug`. An option JunkDrop doesn't recognize is refused, and nothing is deleted.

A stack is one bag slot, and its value is the vendor price of the whole stack. A slot holding six 2-copper items is worth 12 copper, so it ranks above a single 10-copper item.

## What gets deleted

Items are ranked, and the first in line is deleted first. In **Settings**:

- **What can be deleted:** choose any of Poor, Common, Uncommon, Rare and Epic. Only Poor is on by default.
- **Delete order:** either *lowest quality first* (then cheapest), or *cheapest price first* regardless of quality.

**Quest items are never deleted, at any quality**: that means items you need for a quest and items that start one.

Safeguards for anything better than Poor:

- An item must have a vendor price. So the Hearthstone, which sells for nothing, can never look like the cheapest item in your bags.
- A confirmation window lists exactly what will be deleted, and deletes only that. You can turn it off in Settings.

### Never delete

Type words separated by commas, for example `knife, fishing pole, bag`. An item whose name contains any of them is never deleted, at any quality. Matching ignores capitals. **Test** lists what your words match in your bags right now, and says whether each match is actually being kept safe.

## The bar item

JunkDrop adds an item to any bar that supports data-broker (LibDataBroker) plugins, such as EllesmereUI's data bars, ElvUI's DataTexts, or Titan Panel.

- It shows the next stack in line, with its value, next to the name. A colored dot after the name shows which qualities are selected.
- Hovering lists the next few stacks. **Left-click** deletes the first stack listed. **Right-click** opens Settings.
- The first time you delete with a left-click or with `/jd` (or `/jd 3`), and the first time you use `/jd all`, a warning shows exactly what would go and asks you to confirm. The click and the typed command share one warning, so accepting it in either place covers both. `/jd all` has its own. After you accept, they don't appear again. Resetting your settings brings them back.

## Glow in your bags

With [EllesmereUI](https://www.curseforge.com/wow/addons/ellesmereui) Bags installed, the next stack to be deleted pulses with a red glow while your bags are open. It's on by default and can be turned off in Settings. Other bag addons are not affected.

## Advice at the loot window

When the loot window is open and your bags are full, JunkDrop shows a small note beside it. For each item that won't fit it says whether the item is worth more than the next stack JunkDrop would drop:

- **Drop** the item named first, then **Take** the loot below it: the loot is worth more than that stack, so swap them. It reads as a checklist, in the order to do it.
- **Skip**: the loot is worth no more than what you'd drop, so leave it. The reason is underneath.
- Quest items are always worth taking. Items with no vendor price are left to you. With several items, your best loot gets the first stacks to go.

A button on the note deletes the suggested stacks, asking first if any is better than Poor. An item that fits is never mentioned: a new item that joins a partly filled stack needs no free slot, and specialty bags (herbs, gems and so on) are only counted for the items they take. The note is JunkDrop's own window, so it works with any loot window, and it follows your EllesmereUI theme when that addon is installed. You can turn it, or its button, off in Settings.

## Settings

They are under **Esc > Options > AddOns > JunkDrop**; `/jd options` or a right-click on the bar item takes you straight there (not during combat). The controls follow your EllesmereUI theme when that addon is installed.

- What can be deleted, delete order, and the never-delete words.
- Bar text: the label (`JunkDrop`, `JD` or none), name and value or value only, stack size, quality dots, coin icons or letters, and how many stacks the tooltip lists.
- Behavior: confirm before deleting from the bar, always confirm for items better than Poor, print each deleted item in chat, the bag glow, and the loot-window advice with its button.

Settings are shared by every character on your account.

## Building and testing

You only need this section to work on the addon.

### Tests

The tests run the addon's real Lua files against a stand-in for the WoW API, using Lua 5.1 like the game does. They check ranking, safeguards, confirmations, the bar text, the options window and the bag glow.

```
py -m pip install -r tests/requirements.txt
py -m unittest discover -s tests
```

Stand-ins prove the logic and catch typos, not how things look or behave in the real client, so always check in game too.

### Installing a build into your own client

Put the AddOns folders to update in `tools/deploy-targets.txt` (one per line, not in git), then run `tools/deploy.bat`. It copies the same files the release package contains, never deletes anything, and lists any stale files. `tools/deploy.bat -WhatIf` only shows what would happen. Then type `/reload` in game, or restart if files were added or removed.

### Releasing

1. Add a section for the new version at the top of `CHANGELOG.md`, written for players. CurseForge shows it as the release notes.
2. Run the tests, then commit and push `main`.
3. Tag the release and push the tag: `git tag -a v1.0.1 -m "Short description"` then `git push origin v1.0.1`.

The packager (`.github/workflows/release.yml`) builds the zip and uploads it. It only runs for tags starting with `v`. A tag containing `alpha` or `beta` is uploaded as that release type, and **will publish to CurseForge** once the `CF_API_TOKEN` secret and the project ID in the TOC exist, so only push one when you want a public beta file.

## License

GNU General Public License v3. See `LICENSE`.
