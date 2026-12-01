# Changelog

1.0.0 and 1.0.1 were built on game version 2.31; 1.1.0 and later are for 2.5.

## 1.3.1 - 2026-11-28
### Changed
- Back to the 1.2.3 layout (tab bar, rows with grey notes, collapsing group headers) with the colours of Cyberslop Shard Log: item names cyan, selection yellow, used-up items dim grey. The colours come from `cyberslop_ui.lua`, a new file next to `init.lua`. 1.3.0's Recent and Favourites tabs stay; a favourite shows a "* " in front.

## 1.3.0 - 2026-11-28
### Added
- Recent tab: the last used items, newest first, in one list. Options: "Items in Recent" (5 to 40, default 15) and "Clear recent". Saved in `recent.json`.
- Favourites tab: right-click any item in any tab to add or remove it; grouped like All. Saved in `favorites.json`.
- Items you have none of stay in Recent and Favourites, greyed out; clicking them does nothing.
- The on-screen list follows the open tab.

## 1.2.3 - 2026-11-28
### Changed
- The gold window colours are gone; the window uses CET's default colours.
- Group headers are real collapsing headers instead of `[-]` / `[+]` rows. Clicks still save to `config.json`; "Open all groups" and "Close all groups" still work.

1.2.3 to 1.3.1 are for game version 2.5. Installed in the author's game; no written test record. Offline mock test: 69 of 69 (1.3.1).

## 1.2.2 - 2026-11-26
### Added
- Notes and the Medical > Mind and humanity group for the humanity items of Cyberslop Merc Stims; Rejectol's note reads "-15 % humanity damage".

## 1.2.1 - 2026-11-26
### Added
- The hover box shows the same effect lines as the inventory tooltip (the item's OnAttach / OnEquip UI data with its numbers filled in), above the flavour text. Lines with a negative number are red, so a side effect like "-40 Energy" stands out before use.

## 1.2.0 - 2026-11-26
### Added
- All and Boosters tabs side by side at the top of the window; the Boosters tab shows its count. The All tab leaves boosters out; a search in All still finds them.
- Notes for the Cyberslop Merc Stims items.
### Fixed
- Street drugs that are long-lasting items (Crank, Black Lace and others) landed in the wrong group.

## 1.1.0 - 2026-11-25
### Added
- Items grouped under collapsible headers: Medical (clinic cures, injury care, mind and humanity, addiction and recovery, boosters, other medicine), Vices (smokes, alcohol, street drugs, drug-making materials), Drinks, Food (by nutrition tier), other consumables, shards and recipes, eddie shards. Groups come from the item record (tags, consumable base, item type), not from name guessing.
- A grey note per row on what the item is for; the category box selects a section; search also matches notes and group names.
- Open / closed state of each header is saved; Options has "Open all groups", "Close all groups" and "Show what each item is for".
### Changed
- Sort (Name / Count) applies inside each group. An old config's categories and sort fall back to All and Name.

1.1.0 to 1.2.2 are for game version 2.5. Installed in the author's game; tested. Offline mock test: 55 of 55 (1.2.2).

## 1.0.1 - 2026-11-01
### Fixed
- Items were used by themselves. CET's `ImGui.Selectable` returns the row's selected state on every frame, not "was clicked"; 1.0.0 treated it as a click. Rows now count only a real, new click, and no click counts in the first 0.25 seconds after the overlay opens.
### Changed
- The same "not used" message for the same item is logged and shown at most every 2 seconds.
- The "Used" log line names the item record.
### Added
- Console commands `find` and `restore` to give back items that the 1.0.0 fault used up.

In use in the author's game and working; tested.

## 1.0.0 - 2026-11-01
- First version: overlay window and on-screen list to use backpack items without pausing the game.

Failed in game: items were used by themselves.
