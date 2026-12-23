using AttachmentScrolling.Config;
using AttachmentScrolling.Patches;
using BepInEx;
using BepInEx.Logging;
using BepInEx.Unity.IL2CPP;
using SPTushonka.Reflection.Patching;

namespace AttachmentScrolling;

[BepInPlugin(ModInfo.Guid, ModInfo.Name, ModInfo.Version)]
public class Plugin : BasePlugin
{
    internal static ManualLogSource Logger;

    public override void Load()
    {
        Logger = Log;

        GeneralConfig.Initialize(Config);

        // Patches the wheel-zoom postfix of Trader Modding if that mod is present (soft dependency).
        TraderModdingZoomPatch.TryInstall();

        // Enable each patch separately: a shifted game method should disable one screen, not the
        // whole plugin.
        TryEnable(new EditBuildAwakePatch());
        TryEnable(new WeaponModdingWakePatch());
        TryEnable(new ScrollTriggerDisablePatch());

        ModulePatch.Summarise(ModInfo.Name);
        Logger.LogInfo($"{ModInfo.Name} {ModInfo.Version} loaded for SPT {ModInfo.SupportedSptVersion} (IL2CPP).");
    }

    private static void TryEnable(ModulePatch patch)
    {
        try
        {
            patch.Enable();
        }
        catch (System.Exception ex)
        {
            Logger?.LogError($"Failed to enable {patch.GetType().Name}: {ex.Message}");
        }
    }
}
