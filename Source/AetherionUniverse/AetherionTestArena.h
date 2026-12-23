#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "AetherionTestArena.generated.h"

class UStaticMeshComponent;
class UDirectionalLightComponent;

/**
 * Cenario temporario de validacao: piso, obstaculos e luz.
 * Substituir por um mapa artistico quando o projeto abrir no editor.
 */
UCLASS()
class AETHERIONUNIVERSE_API AAetherionTestArena : public AActor
{
    GENERATED_BODY()

public:
    AAetherionTestArena();

private:
    UPROPERTY(VisibleAnywhere)
    TObjectPtr<UStaticMeshComponent> Ground;

    UPROPERTY(VisibleAnywhere)
    TObjectPtr<UStaticMeshComponent> ObstacleA;

    UPROPERTY(VisibleAnywhere)
    TObjectPtr<UStaticMeshComponent> ObstacleB;

    UPROPERTY(VisibleAnywhere)
    TObjectPtr<UStaticMeshComponent> ObstacleC;

    UPROPERTY(VisibleAnywhere)
    TObjectPtr<UStaticMeshComponent> ObstacleD;

    UPROPERTY(VisibleAnywhere)
    TObjectPtr<UDirectionalLightComponent> SunLight;
};