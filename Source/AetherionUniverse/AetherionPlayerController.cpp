#include "AetherionPlayerController.h"

#include "AetherionHUDWidget.h"

AAetherionPlayerController::AAetherionPlayerController()
{
    AetherionHUDWidgetClass = UAetherionHUDWidget::StaticClass();
}

void AAetherionPlayerController::BeginPlay()
{
    Super::BeginPlay();

    if (IsLocalController() && AetherionHUDWidgetClass)
    {
        if (UAetherionHUDWidget* HUD = CreateWidget<UAetherionHUDWidget>(this, AetherionHUDWidgetClass))
        {
            HUD->AddToViewport(0);
        }
    }
}
