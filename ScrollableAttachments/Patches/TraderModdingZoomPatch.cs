using System;
using System.Reflection;
using AttachmentScrolling.Components;
using HarmonyLib;

namespace AttachmentScrolling.Patches;

/// <summary>
/// Compatibility shim for "Choo² Trader Modding" (com.choochoo.tradermodding).
///
/// Trader Modding zooms the weapon preview from raw <c>Input.mouseScrollDelta</c> in a postfix of
/// <c>ItemObserveScreen&lt;EditBuildScreen...&gt;.Update</c>. That is a path our normal
/// <c>ScrollTrigger</c> suppression cannot intercept (it never goes through the event system), so
/// scrolling the attachment list would still zoom the weapon in and out.
///
/// While the mouse is over one of our open menus the wheel belongs to the list, so the shim
/// detours Trader Modding's postfix and skips it for those frames. Scrolling anywhere else (for
/// example over the weapon preview) still zooms as usual.
///
/// This is a soft dependency: it is only installed when Trader Modding's patch type is present.
/// If the mod is absent the shim stays idle; if its patch shape ever changes we log one warning
/// and carry on.
/// </summary>
public static class TraderModdingZoomPatch
{
    private const string TraderModdingPatchTypeName = "TraderModding.ItemObserveScreenPatch";
    private const string PostfixMethodName = "Postfix";

    private static bool _installed;

    /// <summary>
    /// Patches Trader Modding's wheel-zoom postfix if that mod is loaded. Safe to call repeatedly;
    /// retried from the screens until the type shows up.
    /// </summary>
    public static void TryInstall()
    {
        if (_installed)
        {
            return;
        }

        Type patchType = AccessTools.TypeByName(TraderModdingPatchTypeName);
        if (patchType == null)
        {
            // Trader Modding is not loaded (yet); retried on the next attach.
            return;
        }

        _installed = true;

        MethodInfo postfix = AccessTools.Method(patchType, PostfixMethodName);
        MethodInfo prefix = AccessTools.Method(typeof(TraderModdingZoomPatch), nameof(SuppressZoomPrefix));
        if (postfix == null || prefix == null)
        {
            Plugin.Logger?.LogWarning(
                $"Trader Modding compatibility: {TraderModdingPatchTypeName}.{PostfixMethodName} was not found; " +
                "scroll-wheel weapon zoom cannot be suppressed while the attachment list is hovered.");
            return;
        }

        try
        {
            Harmony harmony = new(ModInfo.Guid + ".tradermodding-zoom");
            harmony.Patch(postfix, prefix: new HarmonyMethod(prefix));
            Plugin.Logger?.LogInfo(
                "Trader Modding compatibility: weapon zoom is suppressed while scrolling over the attachment list.");
        }
        catch (Exception ex)
        {
            Plugin.Logger?.LogWarning($"Trader Modding compatibility patch failed: {ex.Message}");
        }
    }

    private static bool SuppressZoomPrefix()
    {
        return !AttachmentScrollComponent.IsPointerOverOpenMenu();
    }
}
