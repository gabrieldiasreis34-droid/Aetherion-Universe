using UnrealBuildTool;
using System.Collections.Generic;

public class AetherionUniverseTarget : TargetRules
{
    public AetherionUniverseTarget(TargetInfo Target) : base(Target)
    {
        Type = TargetType.Game;
        DefaultBuildSettings = BuildSettingsVersion.Latest;
        IncludeOrderVersion = EngineIncludeOrderVersion.Latest;
        ExtraModuleNames.Add("AetherionUniverse");
    }
}
