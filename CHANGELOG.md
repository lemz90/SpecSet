# Changelog

## 1.0.5

- Fixed the active spec's equipment set sometimes being unassigned after logging in.

## 1.0.4

- Added the Equipment Manager icon next to the dropdown, so it's clear what it's for once a set is chosen.
- The dropdown is grayed out until you've saved an equipment set, and its tooltip explains how to make one.

## 1.0.3

- Renamed from SpecGear to SpecSet. If you had SpecGear installed, delete its folder from your AddOns and pick your sets again in the talent window.

## 1.0.2

- Fixed the Equipment Set dropdown not updating when switching between the Primary and Secondary tabs, which could make an assignment look like it had reset to None.

## 1.0.1

- Fixed the first equipment set in the list being impossible to select (it was treated the same as "None").

## 1.0.0

- First release: pick an Equipment Manager set for each talent spec from the talent window, and SpecSet equips it when that spec becomes active.
- Swaps wait until combat ends, or until locked items are free.
- Assignments are saved per character and survive renaming a set.
