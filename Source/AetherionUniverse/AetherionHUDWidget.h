#pragma once

#include "CoreMinimal.h"
#include "Blueprint/UserWidget.h"
#include "AetherionHUDWidget.generated.h"

class UProgressBar;
class UTextBlock;
class UCanvasPanel;
class UVerticalBox;

/** HUD criada em C++ para exibir os atributos de sobrevivencia. */
UCLASS()
class AETHERIONUNIVERSE_API UAetherionHUDWidget : public UUserWidget
{
    GENERATED_BODY()

public:
    virtual void NativeConstruct() override;
    virtual void NativeTick(const FGeometry& MyGeometry, float InDeltaTime) override;

private:
    void BuildHUD();
    UProgressBar* AddAttributeRow(UVerticalBox* Container, const FText& Label, const FLinearColor& Color);

    UPROPERTY(Transient)
    TObjectPtr<UProgressBar> HealthBar;

    UPROPERTY(Transient)
    TObjectPtr<UProgressBar> EnergyBar;

    UPROPERTY(Transient)
    TObjectPtr<UProgressBar> HungerBar;

    UPROPERTY(Transient)
    TObjectPtr<UProgressBar> HydrationBar;
};
