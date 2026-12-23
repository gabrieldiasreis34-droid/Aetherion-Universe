#pragma once

#include "CoreMinimal.h"
#include "GameFramework/PlayerController.h"
#include "AetherionPlayerController.generated.h"

/** Controlador local que apresenta a interface do jogador. */
UCLASS()
class AETHERIONUNIVERSE_API AAetherionPlayerController : public APlayerController
{
    GENERATED_BODY()

protected:
    virtual void BeginPlay() override;
};
