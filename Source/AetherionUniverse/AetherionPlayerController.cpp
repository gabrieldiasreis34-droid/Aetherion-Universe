#include "AetherionPlayerController.h"

#include "Blueprint/UserWidget.h"
#include "AetherionHUDWidget.h"

void AAetherionPlayerController::BeginPlay()
{
    Super::BeginPlay();

    if (IsLocalController() && AetherionHUDWidgetClass)
    {
        if (UUserWidget* HUD = CreateWidget<UUserWidget>(this, AetherionHUDWidgetClass))
        {
            HUD->AddToViewport(0);
        }
    }
}
