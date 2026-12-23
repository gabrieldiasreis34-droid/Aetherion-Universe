#pragma once

#include "CoreMinimal.h"
#include "GameFramework/PlayerController.h"
#include "AetherionPlayerController.generated.h"

class UAetherionHUDWidget;

/** Controlador local que apresenta a interface do jogador. */
UCLASS()
class AETHERIONUNIVERSE_API AAetherionPlayerController : public APlayerController
{
    GENERATED_BODY()

public:
    AAetherionPlayerController();

protected:
    virtual void BeginPlay() override;

    UPROPERTY(EditDefaultsOnly, Category="Interface")
    TSubclassOf<UAetherionHUDWidget> AetherionHUDWidgetClass;
};
