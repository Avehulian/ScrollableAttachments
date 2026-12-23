# ScrollableAttachments — SPT 5.0.0 port notes

Port of **ScrollableAttachments 2.0.0** (upstream: peinwastaken/SPTScrollableAttachments) to
**SPT 5.0.0 (SPTushonka 5.0.0)** — the IL2CPP / BepInEx 6 client. Port version: **3.0.2**.

Status: **builds with 0 errors / 0 warnings against the supplied SPT 5.0.0 install** (reference
assemblies: the install's own `BepInEx/interop` set, BepInEx 6 `core`, and
`BepInEx/plugins/sptushonka/SPTushonka.Reflection.dll`). The built DLL is deployed to
`BepInEx/plugins/pein-ScrollableAttachments/`.

## 1. What the mod does

Unchanged from 2.x: the attachment `DropDownMenu` (weapon modding + edit build screens) gets a
`ScrollRect` on its root, `_noneItemContainer` is re-hosted inside `_itemsContainer`, a
`ContentSizeFitter` is put on the item grid, and `ScrollTrigger.OnScroll` is suppressed while the
pointer is over an open menu (so the wheel scrolls the list instead of changing the selected
attachment).

## 2. What changed for 5.0.0

SPT 5.0.0 moved the client from Mono / BepInEx 5 to **IL2CPP / BepInEx 6**, so the port is about
the new runtime and its interop layer rather than new features.

| Concern | SPT 4.1.6 (2.2.0) | SPT 5.0.0 (3.0.2) |
|---|---|---|
| Target framework | `netstandard2.1` | `net10.0` |
| Plugin base | `BaseUnityPlugin` + `Awake()` | `BepInEx.Unity.IL2CPP.BasePlugin` + `Load()` |
| References | staged Mono `Assembly-CSharp.dll` etc. in `Refs/` | live install: `BepInEx/core`, `BepInEx/interop`, `BepInEx/plugins/sptushonka` |
| Patch helper | `SPT.Reflection.Patching.ModulePatch` | `SPTushonka.Reflection.Patching.ModulePatch` |
| Game fields | plain fields (`DropDownMenu._itemsContainer`) | Il2CppInterop properties (`get__itemsContainer`) |
| Component creation | `gameObject.AddComponent<T>()` | `AddComponent(Il2CppType.Of<T>()).TryCast<T>()` |
| Menu-open reset | `DropDownMenu.OnMenuOpen += …` | poll `DropDownMenu.Open` in `LateUpdate` |

### IL2CPP-specific changes

- **Component injection.** `AttachmentScrollComponent` is a `MonoBehaviour`; it is added through
  `Il2CppType.Of<T>()` (which registers the mono type in the il2cpp domain) and cast back with
  `TryCast<T>()`.
- **No `as` casts on il2cpp objects.** `menu.transform as RectTransform` returns `null` in IL2CPP
  because the managed wrapper is a `Transform`; the component uses `TryCast<RectTransform>()`
  instead.
- **Event subscription removed.** `DropDownMenu.OnMenuOpen` is an il2cpp event
  (`Il2CppSystem.Action<ModdingScreenSlotView>` backing field), so subscribing from a managed
  plugin needs delegate marshalling. The component polls the `Open` property in `LateUpdate` and
  resets the scroll position on the false→true edge — same behaviour, no interop risk.
- **`Awake` is protected.** `EditBuildScreen.Awake` / `WeaponModdingScreen.Awake` are
  `protected virtual` in 5.0.0, so the patches look the method up by name instead of `nameof()`.
- **Patches fail soft.** Each patch is enabled individually; a missing/changed target method is
  logged (`Failed to enable …Patch`) and the remaining patches still run, so one moved screen
  cannot take the whole plugin down.
- **The plugin DLL references only game-supplied assemblies** (`BepInEx.Unity.IL2CPP 6.0.0.0`,
  `Il2CppInterop.Runtime 1.6.26.0`, `Il2Cppmscorlib 4.0.0.0`, `Assembly-CSharp 0.0.0.0`,
  `SPTushonka.Reflection 5.0.0.0`, `UnityEngine.*`) and nothing is copied next to the plugin.

### API surface (verified by reflection on the shipped interop assemblies)

| Concern | Value |
|---|---|
| Menu type | `EFT.UI.WeaponModding.DropDownMenu : EFT.UI.UIElement` |
| Containers | `RectTransform _itemsContainer`, `RectTransform _noneItemContainer` |
| Menu state | `bool Open` (property) |
| Screen field | `EFT.UI.ItemObserveScreen<TController, TScreen>._menu` : `DropDownMenu` |
| Screen roots | `EFT.UI.EditBuildScreen`, `EFT.UI.WeaponModding.WeaponModdingScreen` |
| Awake | `protected virtual void Awake()` on both screens |
| Wheel suppression | `EFT.UI.ScrollTrigger.OnScroll(PointerEventData)` |
| Root rect | `EFT.UI.UIElement.RectTransform` |
| Slot view | `EFT.UI.WeaponModding.ModdingScreenSlotView` (moved under `WeaponModding`) |
| Unity UI | `ScrollRect`, `GridLayoutGroup`, `ContentSizeFitter`, `RectMask2D`, `LayoutRebuilder` in `UnityEngine.UI`; `RectTransformUtility`, `Canvas` in `UnityEngine.UIModule`; `Input.mousePosition` in `UnityEngine.InputLegacyModule` |

## 3. Runtime verification checklist

1. Open a weapon on the hideout workbench modding screen, or an edit-build screen — the attachment
   menu becomes a scrolling grid with the configured columns/height.
2. Wheel over the open menu scrolls the list; the selected attachment does not change.
3. Re-opening the menu starts at the top of the list.
4. F12 settings apply live.
5. `BepInEx/LogOutput.log` contains
   `ScrollableAttachments 3.0.2 loaded for SPT 5.0.0 (IL2CPP).`
   and **no** `Unable to enable scrollable attachments …` error.
6. If *Choo² Trader Modding* is installed: scrolling over the open list must not zoom the weapon
   preview; over the preview it still zooms. The log then contains
   `Trader Modding compatibility: weapon zoom is suppressed while scrolling over the attachment list.`

`Unable to enable scrollable attachments …` names the exact missing piece (RectTransform,
`_itemsContainer`, `_noneItemContainer` or the `GridLayoutGroup`), which is what to check first if
the 5.0.0 dropdown prefab layout changed.

## 4. Build notes

- `build.ps1` requires a full SPT 5.0.0 install (`-SPTPath`, `SPT_PATH`, or the default
  `C:\SPTarkov-5.0.0`), validates the required interop/BepInEx/SPTushonka assemblies, builds, stages
  `Release/BepInEx/plugins/pein-ScrollableAttachments/` and (unless `-NoDeploy`) copies the DLL into
  the install.
- `Directory.Build.props` keeps the version and the SPT line in one place.
- `Directory.Build.targets` fails fast with a readable message when `SPTPath` does not point at a
  5.0.0 install.

## 5. Versioning

- **3.0.2** — SPT 5.0.0 release retarget (stable client, IL2CPP). The 3.0.x line is the SPT 5.0
  port; 2.2.0 was the SPT 4.1.6 port.
- **2.2.0** — SPT 4.1.6 port (upstream 2.0.0 feature set + Trader Modding wheel-zoom fix).
