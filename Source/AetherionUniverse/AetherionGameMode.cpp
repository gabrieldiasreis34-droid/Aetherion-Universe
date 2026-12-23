#include "AetherionGameMode.h"
#include "AetherionCharacter.h"
#include "AetherionTestArena.h"
#include "Engine/World.h"

AAetherionGameMode::AAetherionGameMode()
{
    DefaultPawnClass = AAetherionCharacter::StaticClass();
}

void AAetherionGameMode::BeginPlay()
{
    Super::BeginPlay();

    if (UWorld* World = GetWorld())
    {
        World->SpawnActor<AAetherionTestArena>(AAetherionTestArena::StaticClass(), FVector::ZeroVector, FRotator::ZeroRotator);
    }
}