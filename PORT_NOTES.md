# ScrollableAttachments — SPT 4.1.6 port notes

Port of **ScrollableAttachments 2.0.0** (upstream: peinwastaken/SPTScrollableAttachments) to
**SPT 4.1.6 (SPTushonka 4.1.6)** — the Mono / BepInEx 5 client line. Port version: **2.2.0**.

Status: **builds with 0 errors / 0 warnings against the supplied SPT 4.1.6 reference assemblies**
(the install's `Assembly-CSharp.dll` hash matches `Refs/Assembly-CSharp.dll`), and the built plugin
is deployed to the local 4.1.6 test install (`G:\Games\SPTarkov-4.1.6`).

## 1. What the mod does

Makes the attachment `DropDownMenu` (weapon modding + edit build screens) scrollable: adds a
`ScrollRect` to the menu root, re-hosts `_noneItemContainer` inside `_itemsContainer`, sets a
`ContentSizeFitter` on the item grid, and suppresses `ScrollTrigger.OnScroll` while the pointer is
over an open menu (so the wheel scrolls the list instead of changing the selected attachment).

## 2. What changed for 4.1.6

The 2.0.0 feature set is unchanged; the port is about the 4.1.6 API surface and dependencies
(plus the Trader Modding wheel-zoom fix from the 5.0 3.0.1 line, see below):

- **Target**: `netstandard2.1` against the supplied 4.1.6 managed assemblies (`client-refs.zip`:
  `Assembly-CSharp.dll`, `BepInEx.dll`, `0Harmony.dll`, `spt-reflection.dll`, the UnityEngine
  modules and `Sirenix.Serialization.dll`). `build.ps1` stages them into `Refs/` (git-ignored).
- **Dependency removed**: upstream declared `[BepInDependency("com.arys.unitytoolkit", "2.0.2")]`
  and used `ZLinq` (`AsValueEnumerable`) for two set operations. Neither UnityToolkit nor ZLinq is
  part of the 4.1.6 client, so both are gone: the two LINQ queries are plain snapshot loops
  (`SnapshotLiveComponents`), with identical behaviour.
- **4.1.6 API re-verified** (Il2Cpp-free Mono reflection, all compile-checked and inspected in the
  supplied `Assembly-CSharp.dll`):
  - `EFT.UI.WeaponModding.DropDownMenu` (the type moved out of `EFT.UI` in this build) with public
    fields `_itemsContainer` / `_noneItemContainer`, `Open` property and a real
    `event Action<ModdingScreenSlotView> OnMenuOpen` — the component subscribes/unsubscribes with
    `+=` / `-=` as in the original.
  - `EFT.UI.ItemObserveScreen<,>` still owns `public DropDownMenu _menu`, inherited by
    `EFT.UI.EditBuildScreen` and `EFT.UI.WeaponModding.WeaponModdingScreen`.
  - `EFT.UI.EditBuildScreen.Awake` / `WeaponModdingScreen.Awake` are still the patch targets;
    `EFT.UI.ScrollTrigger.OnScroll(PointerEventData eventData)` is unchanged (prefix returns `false`
    to skip the original).
  - `EFT.UI.UIElement.RectTransform` is available to the postfixes.
- **Version**: `2.2.0` (upstream 2.0.0 feature set, retargeted to 4.1.6, plus the Trader Modding
  wheel-zoom fix).

### Compatibility: Trader Modding wheel-zoom (2.2.0, backported from 3.0.1)

Choo² Trader Modding zooms the weapon preview from raw `Input.mouseScrollDelta` in a postfix of
`ItemObserveScreen<EditBuildScreen..., EditBuildScreen>.Update` — that path never goes through the
event system, so the `ScrollTrigger` suppression can't stop it: scrolling the attachment list also
zoomed the weapon. `Patches/TraderModdingZoomPatch.cs` detours Trader Modding's
`ItemObserveScreenPatch.Postfix` and skips it whenever the mouse is over one of our open menus, so
the wheel only drives the list. Zooming over the weapon preview itself is untouched.

Verified against the supplied 4.1 Trader Modding build (**2.1.2**, `com.choochoo.tradermodding`):
the target is `public static void TraderModding.ItemObserveScreenPatch.Postfix(...)`, and its body
is the same raw-wheel zoom as the 5.0 line. The shim is a soft dependency — installed only when
that type exists, retried from `Attach` in case load order flips, one warning (then idle) if the
patch shape ever changes.

## 3. Runtime verification needed

1. Open a weapon on the modding screen (hideout workbench) or an edit-build screen — the menu should
   become a scrolling grid with the configured columns/height.
2. Wheel over the open menu scrolls the list; the selected attachment does not change.
3. Menu re-opens at the top of the list.
4. F12 settings apply live.
5. With Trader Modding 2.1.2 loaded: scroll with the pointer over the open list — the list scrolls
   and the weapon must **not** zoom; scroll over the weapon preview — the weapon still zooms. The log
   should contain
   `Trader Modding compatibility: weapon zoom is suppressed while scrolling over the attachment list.`
6. Watch `BepInEx/LogOutput.log` for `Unable to enable scrollable attachments ...` — that message
   means the dropdown prefab differs and names the exact missing piece.
