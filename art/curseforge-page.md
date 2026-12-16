# CurseForge page text for JunkDrop

Not part of the addon package (`art` is in `.pkgmeta`'s ignore list). Paste these into the project's page at authors.curseforge.com.

## Project name and slug

- Project name: `JunkDrop`
- Slug: `junkdrop`

## Summary (256 characters at most)

Delete your lowest-value items with one command or click, so you can keep looting with full bags. Choose which qualities count, protect items by name, and see what's next on your bar and in your bags.

## Logo

`art/curseforge-icon-400.png`, exactly 400x400. Regenerate or tweak it with `art/make-logo.py` (needs Pillow).

## Categories

- Main category: Bags & Inventory
- Additional categories: Plugins, Data Broker

## License tab

GNU General Public License version 3 (GPLv3). This matches the `LICENSE` file and the TOC.

## Source and issues

- Source: https://github.com/DesertDwarf/JunkDrop
- Issues: https://github.com/DesertDwarf/JunkDrop/issues

## Changelog

`CHANGELOG.md` is uploaded in full as each release's changelog, so it holds only the changelog itself. Newest version first, headed `## version (date)`, as in Guild Gatekeeper. Start each bullet with the feature's name and a colon ("Bag glow: ..."). Add the section when releasing, then tag `vX.Y.Z` (a tag containing "beta" or "alpha" uploads as that type).

## Description

**JunkDrop deletes items. It does not sell them, and deleted items cannot be recovered.** By default it only considers Poor (grey) items.

JunkDrop clears bag space with one command or one click, so you can keep looting when your bags are full. It works on retail, Classic Era and World of Warcraft: Forever.

### How it ranks items

A stack is one bag slot, and its value is the vendor price of the whole stack. A slot of six 2-copper items is worth 12 copper, so it ranks above a single 10-copper item. The lowest-value stack goes first.

You can choose which item qualities may be deleted (Poor, Common, Uncommon, Rare, Epic), and whether to delete the lowest quality first or simply the cheapest price first.

Quest items (ones you need for a quest, or that start one) are never picked, at any quality. Safeguards for anything better than Poor: an item must have a vendor price (so the Hearthstone is never picked), and a confirmation window lists exactly what will be deleted.

### Never delete

Type words separated by commas, such as `knife, fishing pole, bag`. An item whose name contains any of them is never deleted. A Test button lists what your words match in your bags right now.

### Commands

Type `/jd` or `/junkdrop`:

- `/jd` deletes the next stack in line. `/jd 3` deletes the next 3. `/jd all` deletes everything that qualifies.
- The game allows one delete per click, so after the first stack JunkDrop asks about each of the others, one **Delete** button press at a time.
- `/jd list` shows the next stack without deleting anything, so you can decide whether a new item is worth looting. `/jd list 3` and `/jd list all` show more.
- `/jd debug` shows every stack in delete order. On its own it still deletes; `/jd list debug` only looks.
- `/jd options` opens the settings. `/jd reset` resets every setting (it asks first). `/jd help` lists the commands.

### One-time warnings

The first time a click on the bar item or `/jd` would delete with no question asked, and the first time you use `/jd all`, a warning shows exactly what would go and asks you to confirm. Once you accept, it doesn't appear again unless you reset your settings.

### On your bar

JunkDrop adds an item to data-broker bars (EllesmereUI, ElvUI DataTexts, Titan Panel and others). It shows the next stack and its value, with colored dots for the qualities you've chosen. Hover to see the next few stacks, left-click to delete the first one, right-click for settings.

### Glow in your bags

With EllesmereUI Bags installed, the next stack to be deleted pulses red while your bags are open. You can turn it off in settings.

### At the loot window

When the loot window is open and your bags are full, JunkDrop shows a note beside it. For each item that won't fit, it says whether the item is worth more than the next stack JunkDrop would delete, with a short checklist (delete this, then take that) or a "Skip". A button deletes the suggested stacks, one click each, asking first for anything better than Poor. It works with any loot window, and follows your EllesmereUI theme.

### Settings

Under **Esc > Options > AddOns > JunkDrop**, or type `/jd options` or right-click the bar item. Label, value-only display, stack size, quality dots, coin style, tooltip rows, confirmations, chat reports, the loot note and the bag glow. It follows your EllesmereUI theme when that addon is installed.

---

Source and bug reports: https://github.com/DesertDwarf/JunkDrop
