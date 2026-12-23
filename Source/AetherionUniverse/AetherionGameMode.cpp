#include "AetherionGameMode.h"
#include "AetherionCharacter.h"

AAetherionGameMode::AAetherionGameMode()
{
    DefaultPawnClass = AAetherionCharacter::StaticClass();
}