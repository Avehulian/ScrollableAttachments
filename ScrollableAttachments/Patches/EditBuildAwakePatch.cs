using AttachmentScrolling.Components;
using EFT.UI;
using HarmonyLib;
using SPTushonka.Reflection.Patching;
using System.Reflection;

namespace AttachmentScrolling.Patches;

public class EditBuildAwakePatch : ModulePatch
{
    protected override MethodBase GetTargetMethod()
    {
        // Awake is protected in SPT 5.0.0, so nameof() cannot be used from outside the screen.
        return AccessTools.Method(typeof(EditBuildScreen), "Awake");
    }

    [PatchPostfix]
    private static void PatchPostfix(EditBuildScreen __instance)
    {
        AttachmentScrollComponent.Attach(__instance._menu, __instance.RectTransform);
    }
}
