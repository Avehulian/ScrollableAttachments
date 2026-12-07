# ScrollableAttachments

Makes the attachment dropdown in the weapon modding / edit build screens *scrollable*, so long
attachment lists are reachable instead of overflowing the menu.

This is the **SPT 4.1.6** build (BepInEx 5.4.23 / Mono client, EFT 0.16.9), ported from
the original mod by [peinwastaken](https://github.com/peinwastaken/SPTScrollableAttachments).

## Features

* Mouse-wheel scrolling for the attachment dropdown - the wheel scrolls the list instead of
  flipping the selected attachment.
* Configurable **scroll speed**, **grid column count** and **menu height**.
* The menu snaps back to the top whenever it (re)opens.
* Settings apply live from the F12 ConfigurationManager.
* **Trader Modding scroll fix** - with the *Choo&sup2; Trader Modding* plugin, the weapon no longer
  zooms in/out while you scroll the open attachment list.

## Requirements

* SPT 4.1.6
* (optional) Choo&sup2; Trader Modding - only if you want the scroll-wheel zoom fix

## Install

Copy the `BepInEx` folder from the release zip into the SPT folder.

## Settings

The plugin writes `BepInEx/config/com.pein.attachmentscrolling.cfg` (F12 ConfigurationManager):

| Setting | Default | Range | Description |
| --- | --- | --- | --- |
| Scroll speed | `32` | 0-100 | Scroll wheel sensitivity of the menu. |
| Attachment menu columns | `6` | 1-16 | Columns used by the attachment grid. |
| Attachment menu height | `420` | 0-1080 | Height of the open menu in pixels. |

## Build the source

Requirements: .NET SDK (6.0+) and the SPT 4.1.6 managed reference assemblies
(`client-refs.zip` or a local 4.1.6 install).

```powershell
.\build.ps1 -RefsZip ..\client-refs.zip   # or: .\build.ps1 -SPTPath "<path-to-your-SPT-install>"
```

Or double-click `build.cmd` (uses `client-refs.zip` from the repo root when present).

See [PORT_NOTES.md](PORT_NOTES.md) for the full port details.

## Credits

* Original mod: **peinwastaken – [SPTScrollableAttachments](https://github.com/peinwastaken/SPTScrollableAttachments)**
* This fork originates from `peinwastaken/SPTScrollableAttachments` and is ported to SPT 4.1.6.
