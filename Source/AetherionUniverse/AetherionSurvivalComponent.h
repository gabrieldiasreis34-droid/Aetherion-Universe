#pragma once

#include "CoreMinimal.h"
#include "Components/ActorComponent.h"
#include "AetherionSurvivalComponent.generated.h"

/**
 * Atributos basicos de sobrevivencia. O servidor controla a simulacao;
 * os valores sao replicados para os clientes.
 */
UCLASS(ClassGroup=(Aetherion), meta=(BlueprintSpawnableComponent))
class AETHERIONUNIVERSE_API UAetherionSurvivalComponent : public UActorComponent
{
    GENERATED_BODY()

public:
    UAetherionSurvivalComponent();

    UFUNCTION(BlueprintCallable, Category="Survival")
    void ConsumeFood(float Amount);

    UFUNCTION(BlueprintCallable, Category="Survival")
    void ConsumeWater(float Amount);

    UFUNCTION(BlueprintCallable, Category="Survival")
    void Rest(float Seconds);

    UFUNCTION(BlueprintCallable, Category="Survival")
    void ApplyDamage(float Amount);

    UPROPERTY(Replicated, BlueprintReadOnly, Category="Survival")
    float Health = 100.0f;

    UPROPERTY(Replicated, BlueprintReadOnly, Category="Survival")
    float Energy = 100.0f;

    UPROPERTY(Replicated, BlueprintReadOnly, Category="Survival")
    float Hunger = 100.0f;

    UPROPERTY(Replicated, BlueprintReadOnly, Category="Survival")
    float Hydration = 100.0f;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Survival|Rates")
    float HungerLossPerSecond = 0.015f;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Survival|Rates")
    float HydrationLossPerSecond = 0.025f;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Survival|Rates")
    float StarvationDamagePerSecond = 0.5f;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Survival|Rates")
    float DehydrationDamagePerSecond = 1.0f;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Survival|Rates")
    float RestEnergyPerSecond = 2.0f;

protected:
    virtual void BeginPlay() override;
    virtual void TickComponent(float DeltaTime, ELevelTick TickType, FActorComponentTickFunction* ThisTickFunction) override;
    virtual void GetLifetimeReplicatedProps(TArray<FLifetimeProperty>& OutLifetimeProps) const override;

    UFUNCTION(Server, Reliable)
    void ServerConsumeFood(float Amount);

    UFUNCTION(Server, Reliable)
    void ServerConsumeWater(float Amount);

    UFUNCTION(Server, Reliable)
    void ServerRest(float Seconds);

    UFUNCTION(Server, Reliable)
    void ServerApplyDamage(float Amount);

private:
    void SimulateSurvival(float DeltaTime);
};
