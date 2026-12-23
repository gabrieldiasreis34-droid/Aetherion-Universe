#include "AetherionSurvivalComponent.h"

#include "Net/UnrealNetwork.h"

UAetherionSurvivalComponent::UAetherionSurvivalComponent()
{
    PrimaryComponentTick.bCanEverTick = true;
    PrimaryComponentTick.TickInterval = 1.0f;
    SetIsReplicatedByDefault(true);
}

void UAetherionSurvivalComponent::BeginPlay()
{
    Super::BeginPlay();
}

void UAetherionSurvivalComponent::TickComponent(float DeltaTime, ELevelTick TickType, FActorComponentTickFunction* ThisTickFunction)
{
    Super::TickComponent(DeltaTime, TickType, ThisTickFunction);

    if (GetOwner() && GetOwner()->HasAuthority())
    {
        SimulateSurvival(DeltaTime);
    }
}

void UAetherionSurvivalComponent::SimulateSurvival(float DeltaTime)
{
    Hunger = FMath::Clamp(Hunger - HungerLossPerSecond * DeltaTime, 0.0f, 100.0f);
    Hydration = FMath::Clamp(Hydration - HydrationLossPerSecond * DeltaTime, 0.0f, 100.0f);

    if (Hunger <= 0.0f)
    {
        Health = FMath::Clamp(Health - StarvationDamagePerSecond * DeltaTime, 0.0f, 100.0f);
    }

    if (Hydration <= 0.0f)
    {
        Health = FMath::Clamp(Health - DehydrationDamagePerSecond * DeltaTime, 0.0f, 100.0f);
    }
}

void UAetherionSurvivalComponent::ConsumeFood(float Amount)
{
    if (GetOwner() && GetOwner()->HasAuthority())
    {
        Hunger = FMath::Clamp(Hunger + FMath::Max(0.0f, Amount), 0.0f, 100.0f);
    }
    else
    {
        ServerConsumeFood(Amount);
    }
}

void UAetherionSurvivalComponent::ConsumeWater(float Amount)
{
    if (GetOwner() && GetOwner()->HasAuthority())
    {
        Hydration = FMath::Clamp(Hydration + FMath::Max(0.0f, Amount), 0.0f, 100.0f);
    }
    else
    {
        ServerConsumeWater(Amount);
    }
}

void UAetherionSurvivalComponent::Rest(float Seconds)
{
    if (GetOwner() && GetOwner()->HasAuthority())
    {
        Energy = FMath::Clamp(Energy + RestEnergyPerSecond * FMath::Max(0.0f, Seconds), 0.0f, 100.0f);
    }
    else
    {
        ServerRest(Seconds);
    }
}

void UAetherionSurvivalComponent::ApplyDamage(float Amount)
{
    if (GetOwner() && GetOwner()->HasAuthority())
    {
        Health = FMath::Clamp(Health - FMath::Max(0.0f, Amount), 0.0f, 100.0f);
    }
    else
    {
        ServerApplyDamage(Amount);
    }
}

void UAetherionSurvivalComponent::ServerConsumeFood_Implementation(float Amount)
{
    ConsumeFood(Amount);
}

void UAetherionSurvivalComponent::ServerConsumeWater_Implementation(float Amount)
{
    ConsumeWater(Amount);
}

void UAetherionSurvivalComponent::ServerRest_Implementation(float Seconds)
{
    Rest(Seconds);
}

void UAetherionSurvivalComponent::ServerApplyDamage_Implementation(float Amount)
{
    ApplyDamage(Amount);
}

void UAetherionSurvivalComponent::GetLifetimeReplicatedProps(TArray<FLifetimeProperty>& OutLifetimeProps) const
{
    Super::GetLifetimeReplicatedProps(OutLifetimeProps);

    DOREPLIFETIME(UAetherionSurvivalComponent, Health);
    DOREPLIFETIME(UAetherionSurvivalComponent, Energy);
    DOREPLIFETIME(UAetherionSurvivalComponent, Hunger);
    DOREPLIFETIME(UAetherionSurvivalComponent, Hydration);
}
