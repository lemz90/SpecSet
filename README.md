# SpecGear

Automatically equips your Equipment Manager sets when you switch between your primary and secondary talent specs in WoW Forever.

No configuration window and no extra gear storage: you pick a set right in the talent window, and the game's own Equipment Manager does the swapping.

## Install

1. Download `SpecGear-1.0.2.zip`.
2. Extract it into your Forever AddOns folder:
   - Windows: `C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns\`
   - macOS: `/Applications/World of Warcraft/_forever_/Interface/AddOns/`
3. Check the result. The folder should be `AddOns\SpecGear\SpecGear.toc`, not `AddOns\SpecGear\SpecGear\SpecGear.toc`.
4. Restart the game, or `/reload` if you're already logged in. Make sure **SpecGear** is enabled in the AddOns list on the character screen.

## Usage

1. **Unlock dual spec.** The dropdown only appears once you have a secondary spec.
2. **Create your sets** in the Equipment Manager: open the Character window (`C`) and select the Equipment Manager tab in the stats sidebar.
3. **Open your talents** (`N`) and select the **Primary** or **Secondary** tab.
4. **Pick a set** from the **Equipment Set** dropdown in the bottom-left corner of the talent window. Choose **None** to turn it off for that spec.

That's it. When you activate a spec, its set is equipped as soon as the switch finishes.

## Good to know

- **Per character.** Each character remembers its own assignments.
- **In combat:** the swap waits until combat ends, and a chat message lets you know.
- **Renaming a set** is fine: the assignment follows the set.
- **Deleting a set** clears its assignment; the dropdown goes back to "No Equipment Set".
- **Missing items:** if part of a set isn't in your bags, you'll get a chat message and whatever is available gets equipped.
- **Other gear-swap addons:** don't let two addons swap gear on spec change at the same time (for example ExtraStats' "Assign spec" option). Use one or the other.

## Uninstall

Delete the `SpecGear` folder from your AddOns folder.

## License

MIT. See [LICENSE](LICENSE).
