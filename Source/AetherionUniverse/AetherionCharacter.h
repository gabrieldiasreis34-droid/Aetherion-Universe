#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "AetherionCharacter.generated.h"

class USpringArmComponent;
class UCameraComponent;
class UAetherionSurvivalComponent;

/**
 * Personagem base do Aetherion Universe.
 * Implementa movimentacao, cameras e atributos de sobrevivencia.
 */
UCLASS()
class AETHERIONUNIVERSE_API AAetherionCharacter : public ACharacter
{
    GENERATED_BODY()

public:
    AAetherionCharacter();

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Survival")
    TObjectPtr<UAetherionSurvivalComponent> SurvivalComponent;

protected:
    virtual void SetupPlayerInputComponent(UInputComponent* PlayerInputComponent) override;

    void MoveForward(float Value);
    void MoveRight(float Value);
    void Turn(float Value);
    void LookUp(float Value);

    UFUNCTION(BlueprintCallable, Category = "Camera")
    void ToggleCameraMode();

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Camera")
    TObjectPtr<USpringArmComponent> CameraBoom;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Camera")
    TObjectPtr<UCameraComponent> PlayerCamera;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Camera")
    float ThirdPersonCameraDistance = 350.0f;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Camera")
    float FirstPersonCameraHeight = 64.0f;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Camera")
    bool bIsFirstPerson = false;
};
