using AttachmentScrolling.Config;
using AttachmentScrolling.Patches;
using BepInEx;
using BepInEx.Logging;

namespace AttachmentScrolling;

[BepInPlugin(ModInfo.Guid, ModInfo.Name, ModInfo.Version)]
public class Plugin : BaseUnityPlugin
{
    internal static new ManualLogSource Logger;

    private void Awake()
    {
        Logger = base.Logger;

        GeneralConfig.Initialize(Config);

        // Patches the wheel-zoom postfix of Trader Modding if that mod is present (soft dependency).
        TraderModdingZoomPatch.TryInstall();

        new EditBuildAwakePatch().Enable();
        new WeaponModdingWakePatch().Enable();
        new ScrollTriggerDisablePatch().Enable();
    }
}
