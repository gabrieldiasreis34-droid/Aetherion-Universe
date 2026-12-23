using UnrealBuildTool;
using System.Collections.Generic;

public class AetherionUniverseEditorTarget : TargetRules
{
    public AetherionUniverseEditorTarget(TargetInfo Target) : base(Target)
    {
        Type = TargetType.Editor;
        DefaultBuildSettings = BuildSettingsVersion.Latest;
        IncludeOrderVersion = EngineIncludeOrderVersion.Latest;
        ExtraModuleNames.Add("AetherionUniverse");
    }
}
