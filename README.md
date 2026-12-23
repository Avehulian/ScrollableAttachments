# ScrollableAttachments

Makes the attachment dropdown in the weapon modding / edit build screens *scrollable*, so long
attachment lists are reachable instead of overflowing the menu.

This is the **SPT 5.0.0 (SPTushonka 5.0.0)** build - the IL2CPP / BepInEx 6 client - ported from
the original mod by [peinwastaken](https://github.com/peinwastaken/SPTScrollableAttachments).
Version 3.0.x targets SPT 5.0.0; the previous SPT 4.1.6 port is preserved at tag `v2.2.0`.

## Features

* Mouse-wheel scrolling for the attachment dropdown - the wheel scrolls the list instead of
  flipping the selected attachment.
* Configurable **scroll speed**, **grid column count** and **menu height**.
* The menu snaps back to the top whenever it (re)opens.
* Settings apply live from the F12 ConfigurationManager.
* **Trader Modding scroll fix** - with the *Choo&sup2; Trader Modding* plugin, the weapon no longer
  zooms in/out while you scroll the open attachment list.

## Requirements

* SPT 5.0.0 (IL2CPP client, BepInEx 6)
* (optional) Choo&sup2; Trader Modding - only if you want the scroll-wheel zoom fix

## Install

Copy the `BepInEx` folder from the release zip into the SPT folder, or let `build.ps1` deploy it.

Result: `BepInEx\plugins\pein-ScrollableAttachments\ScrollableAttachments.dll`

## Settings

The plugin writes `BepInEx/config/com.pein.attachmentscrolling.cfg` (F12 ConfigurationManager):

| Setting | Default | Range | Description |
| --- | --- | --- | --- |
| Scroll speed | `32` | 0-100 | Scroll wheel sensitivity of the menu. |
| Attachment menu columns | `6` | 1-16 | Columns used by the attachment grid. |
| Attachment menu height | `420` | 0-1080 | Height of the open menu in pixels. |

## Build the source

Requirements: the **.NET 10 SDK** and a complete **SPT 5.0.0 install**. The build compiles against
the Il2CppInterop assemblies the install generates (`BepInEx\interop`), BepInEx 6 and
`SPTushonka.Reflection`, so there is nothing to download separately.

```powershell
.\build.ps1                                  # uses SPT_PATH, then C:\SPTarkov-5.0.0
.\build.ps1 -SPTPath "D:\SPTarkov-5.0.0"     # explicit install
.\build.ps1 -NoDeploy                        # build + stage Release/, do not touch the install
```

Or double-click `build.cmd`. A successful build:

* writes `Release\BepInEx\plugins\pein-ScrollableAttachments\ScrollableAttachments.dll`
* deploys that DLL into `<SPTPath>\BepInEx\plugins\pein-ScrollableAttachments\`

See [PORT_NOTES.md](PORT_NOTES.md) for the full port details.

## Credits

* Original mod: **peinwastaken - [SPTScrollableAttachments](https://github.com/peinwastaken/SPTScrollableAttachments)**
* This fork originates from `peinwastaken/SPTScrollableAttachments` and is ported to SPT 5.0.0.
