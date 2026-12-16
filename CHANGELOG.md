# Changelog

Each version's section is what goes in CurseForge's Changelog field (Markdown)
when uploading that version.
Start each bullet with the feature's name and a colon ("Bag glow: ...").

## 2.0.0 (2026-12-15)

- Game versions: works on Retail (12.1), Classic Era (1.15) and World of Warcraft: Forever (1.60).
- Deleting: JunkDrop deletes items; it does not sell them. `/jd` deletes the next stack in line, `/jd 3` the next 3, and `/jd all` everything that qualifies. The game allows one delete per click, so each stack after the first has its own Delete button.
- Looking first: `/jd list` shows the next stack without deleting anything, so you can decide whether a new item is worth looting. `/jd list 3` and `/jd list all` show more. `/jd debug` lists every stack in delete order and marks the ones deleted; on its own it still deletes, so use `/jd list debug` to only look.
- Commands: `/jd help` describes every option. An unknown option is refused instead of falling through to a delete.
- What can be deleted: choose any of Poor (the default), Common, Uncommon, Rare and Epic, and whether the lowest quality goes first or simply the cheapest price.
- Safeguards: quest items are never picked, at any quality. Anything better than Poor needs a vendor price (so the Hearthstone is never picked) and is confirmed first, with a list of exactly what will go. Nothing is deleted while you're holding an item, and a stack that is locked or has changed is skipped.
- One-time warnings: the first time a bar click or `/jd` would delete with no question asked, and the first time you use `/jd all`, a warning shows what would go and asks you to confirm. A click and a typed `/jd` share one warning. Resetting your settings brings them back.
- Never delete: type words separated by commas, such as `knife, fishing pole, bag`, and any item whose name contains one is never deleted. A Test button lists what your words match in your bags.
- Bar item: shows the next stack in line and its value, with colored dots for the qualities you chose, and lists the next few stacks in its tooltip. Left-click deletes the first stack listed; right-click opens settings.
- Item values: shown as gold, silver and copper icons.
- Settings: under Options > AddOns > JunkDrop (also `/jd options`): label, value-only display, stack size, quality dots, coin style, tooltip rows, confirmations, chat reports of deleted items, and the bag glow. They follow your EllesmereUI theme when that addon is installed.
- Reset: `/jd reset` and the Reset to defaults button put every setting back. Both ask first.
- Bag glow: with EllesmereUI Bags installed, the next stack to be deleted pulses with a red glow while your bags are open (optional).
- Loot note: when your bags are full and the loot window is open, a note beside it says whether each item that won't fit is worth taking, and which of your items to delete for it. A button deletes the suggested stacks, one click each (optional). It follows your EllesmereUI theme when that addon is installed.
- Fixed: the reagent bag is now scanned on Retail, and Classic Era no longer looks in your first bank bag.

## 0.8 (2012-09-11)

- Verified with WoW 5.0.4 and updated the TOC.
