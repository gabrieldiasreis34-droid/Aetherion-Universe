#pragma once

#include "CoreMinimal.h"
#include "GameFramework/GameModeBase.h"
#include "AetherionGameMode.generated.h"

/** Modo de jogo inicial que seleciona o personagem principal. */
UCLASS()
class AETHERIONUNIVERSE_API AAetherionGameMode : public AGameModeBase
{
    GENERATED_BODY()

public:
    AAetherionGameMode();

protected:
    virtual void BeginPlay() override;
};