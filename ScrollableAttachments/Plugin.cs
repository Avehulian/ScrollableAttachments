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

        new EditBuildAwakePatch().Enable();
        new WeaponModdingWakePatch().Enable();
        new ScrollTriggerDisablePatch().Enable();

        ModulePatch.Summarise(ModInfo.Name);
        Logger.LogInfo($"{ModInfo.Name} {ModInfo.Version} loaded for SPT {ModInfo.SupportedSptVersion} (IL2CPP).");
    }
}
