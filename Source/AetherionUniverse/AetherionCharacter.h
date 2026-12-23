#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "AetherionCharacter.generated.h"

class USpringArmComponent;
class UCameraComponent;

/**
 * Personagem base do Aetherion Universe.
 * Implementa movimentacao e alternancia entre camera em primeira e terceira pessoa.
 */
UCLASS()
class AETHERIONUNIVERSE_API AAetherionCharacter : public ACharacter
{
    GENERATED_BODY()

public:
    AAetherionCharacter();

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