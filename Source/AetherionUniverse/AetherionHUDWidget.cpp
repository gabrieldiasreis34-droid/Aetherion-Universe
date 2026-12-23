#include "AetherionHUDWidget.h"

#include "AetherionCharacter.h"
#include "AetherionSurvivalComponent.h"
#include "Blueprint/WidgetTree.h"
#include "Components/CanvasPanel.h"
#include "Components/CanvasPanelSlot.h"
#include "Components/ProgressBar.h"
#include "Components/TextBlock.h"
#include "Components/VerticalBox.h"
#include "Components/VerticalBoxSlot.h"

void UAetherionHUDWidget::NativeConstruct()
{
    Super::NativeConstruct();
    BuildHUD();
}

UProgressBar* UAetherionHUDWidget::AddAttributeRow(UVerticalBox* Container, const FText& Label, const FLinearColor& Color)
{
    UTextBlock* Text = WidgetTree->ConstructWidget<UTextBlock>(UTextBlock::StaticClass());
    Text->SetText(Label);
    Text->SetColorAndOpacity(FSlateColor(FLinearColor::White));
    Container->AddChildToVerticalBox(Text);

    UProgressBar* Bar = WidgetTree->ConstructWidget<UProgressBar>(UProgressBar::StaticClass());
    Bar->SetPercent(1.0f);
    Bar->SetFillColorAndOpacity(Color);
    if (UVerticalBoxSlot* Slot = Container->AddChildToVerticalBox(Bar))
    {
        Slot->SetPadding(FMargin(0.0f, 2.0f, 0.0f, 8.0f));
    }
    return Bar;
}

void UAetherionHUDWidget::BuildHUD()
{
    if (!WidgetTree || WidgetTree->RootWidget)
    {
        return;
    }

    UCanvasPanel* Canvas = WidgetTree->ConstructWidget<UCanvasPanel>(UCanvasPanel::StaticClass());
    WidgetTree->RootWidget = Canvas;

    UVerticalBox* Panel = WidgetTree->ConstructWidget<UVerticalBox>(UVerticalBox::StaticClass());
    if (UCanvasPanelSlot* PanelSlot = Canvas->AddChildToCanvas(Panel))
    {
        PanelSlot->SetAnchors(FAnchors(0.0f, 0.0f));
        PanelSlot->SetPosition(FVector2D(24.0f, 24.0f));
        PanelSlot->SetSize(FVector2D(260.0f, 0.0f));
        PanelSlot->SetAutoSize(true);
    }

    HealthBar = AddAttributeRow(Panel, FText::FromString(TEXT("VIDA")), FLinearColor(0.85f, 0.12f, 0.12f, 1.0f));
    EnergyBar = AddAttributeRow(Panel, FText::FromString(TEXT("ENERGIA")), FLinearColor(0.95f, 0.75f, 0.12f, 1.0f));
    HungerBar = AddAttributeRow(Panel, FText::FromString(TEXT("FOME")), FLinearColor(0.35f, 0.75f, 0.2f, 1.0f));
    HydrationBar = AddAttributeRow(Panel, FText::FromString(TEXT("HIDRATACAO")), FLinearColor(0.15f, 0.55f, 0.95f, 1.0f));
}

void UAetherionHUDWidget::NativeTick(const FGeometry& MyGeometry, float InDeltaTime)
{
    Super::NativeTick(MyGeometry, InDeltaTime);

    const AAetherionCharacter* Character = Cast<AAetherionCharacter>(GetOwningPlayerPawn());
    if (!Character || !Character->SurvivalComponent)
    {
        return;
    }

    const UAetherionSurvivalComponent* Survival = Character->SurvivalComponent;
    if (HealthBar) HealthBar->SetPercent(Survival->Health / 100.0f);
    if (EnergyBar) EnergyBar->SetPercent(Survival->Energy / 100.0f);
    if (HungerBar) HungerBar->SetPercent(Survival->Hunger / 100.0f);
    if (HydrationBar) HydrationBar->SetPercent(Survival->Hydration / 100.0f);
}
