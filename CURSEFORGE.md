# CurseForge listing

Copy these into the CurseForge project form. This file isn't shipped in the addon zip.

## Summary (one line)

Automatically equips the right Equipment Manager set when you switch talent specs.

## Description

**SpecGear** adds the dual spec gear swap that WoW Forever is missing.

Pick an equipment set for your Primary and Secondary specs right in the talent window. When you switch specs, SpecGear equips that set for you. No config window, no slash commands, no extra gear database: it uses the game's own Equipment Manager sets.

### How to use

1. Unlock dual spec.
2. Save your sets in the Equipment Manager (Character window → Equipment Manager tab).
3. Open your talents (**N**) and pick the **Primary** or **Secondary** tab.
4. Choose a set from the **Equipment Set** dropdown in the bottom-left corner of the talent window.

That's it. Activate a spec and its gear goes on as soon as the switch finishes.

### Details

- **In combat?** The swap waits until combat ends.
- **Rename a set** and the assignment follows it.
- **Delete a set** and its assignment is cleared.
- Assignments are saved **per character**.
- Lightweight: one small file, no libraries, and it only runs when something actually changes.

### Notes

- WoW Forever only.
- Don't run two addons that swap gear on spec change at the same time.

Found a bug or have an idea? Open an issue on GitHub.

## Suggested settings

- **Category:** Bags & Inventory
- **License:** MIT
- **Game version:** 1.60.1
- **Release type:** Beta for the first upload, Release once a few people have confirmed it works
- **Source / Issues links:** your GitHub repository
