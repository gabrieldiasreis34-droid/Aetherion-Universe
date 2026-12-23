#include "AetherionCharacter.h"

#include "Camera/CameraComponent.h"
#include "GameFramework/CharacterMovementComponent.h"
#include "GameFramework/SpringArmComponent.h"
#include "Components/InputComponent.h"

AAetherionCharacter::AAetherionCharacter()
{
    PrimaryActorTick.bCanEverTick = false;

    CameraBoom = CreateDefaultSubobject<USpringArmComponent>(TEXT("CameraBoom"));
    CameraBoom->SetupAttachment(RootComponent);
    CameraBoom->TargetArmLength = ThirdPersonCameraDistance;
    CameraBoom->bUsePawnControlRotation = true;
    CameraBoom->bDoCollisionTest = true;

    PlayerCamera = CreateDefaultSubobject<UCameraComponent>(TEXT("PlayerCamera"));
    PlayerCamera->SetupAttachment(CameraBoom, USpringArmComponent::SocketName);
    PlayerCamera->bUsePawnControlRotation = false;

    bUseControllerRotationYaw = false;
    GetCharacterMovement()->bOrientRotationToMovement = true;
    GetCharacterMovement()->RotationRate = FRotator(0.0f, 540.0f, 0.0f);
    GetCharacterMovement()->MaxWalkSpeed = 500.0f;
}

void AAetherionCharacter::BeginPlay()
{
    Super::BeginPlay();
    ToggleCameraMode();
    ToggleCameraMode(); // Mantem o modo inicial em terceira pessoa.
}

void AAetherionCharacter::SetupPlayerInputComponent(UInputComponent* PlayerInputComponent)
{
    Super::SetupPlayerInputComponent(PlayerInputComponent);

    check(PlayerInputComponent);

    PlayerInputComponent->BindAxis(TEXT("MoveForward"), this, &AAetherionCharacter::MoveForward);
    PlayerInputComponent->BindAxis(TEXT("MoveRight"), this, &AAetherionCharacter::MoveRight);
    PlayerInputComponent->BindAxis(TEXT("Turn"), this, &AAetherionCharacter::Turn);
    PlayerInputComponent->BindAxis(TEXT("LookUp"), this, &AAetherionCharacter::LookUp);

    PlayerInputComponent->BindAction(TEXT("Jump"), IE_Pressed, this, &ACharacter::Jump);
    PlayerInputComponent->BindAction(TEXT("Jump"), IE_Released, this, &ACharacter::StopJumping);
    PlayerInputComponent->BindAction(TEXT("ToggleCamera"), IE_Pressed, this, &AAetherionCharacter::ToggleCameraMode);
}

void AAetherionCharacter::MoveForward(float Value)
{
    if (Controller && !FMath::IsNearlyZero(Value))
    {
        const FRotator YawRotation(0.0f, Controller->GetControlRotation().Yaw, 0.0f);
        AddMovementInput(FRotationMatrix(YawRotation).GetUnitAxis(EAxis::X), Value);
    }
}

void AAetherionCharacter::MoveRight(float Value)
{
    if (Controller && !FMath::IsNearlyZero(Value))
    {
        const FRotator YawRotation(0.0f, Controller->GetControlRotation().Yaw, 0.0f);
        AddMovementInput(FRotationMatrix(YawRotation).GetUnitAxis(EAxis::Y), Value);
    }
}

void AAetherionCharacter::Turn(float Value)
{
    AddControllerYawInput(Value);
}

void AAetherionCharacter::LookUp(float Value)
{
    AddControllerPitchInput(Value);
}

void AAetherionCharacter::ToggleCameraMode()
{
    bIsFirstPerson = !bIsFirstPerson;

    if (bIsFirstPerson)
    {
        CameraBoom->TargetArmLength = 0.0f;
        CameraBoom->SetRelativeLocation(FVector(0.0f, 0.0f, FirstPersonCameraHeight));
        CameraBoom->bDoCollisionTest = false;
    }
    else
    {
        CameraBoom->TargetArmLength = ThirdPersonCameraDistance;
        CameraBoom->SetRelativeLocation(FVector::ZeroVector);
        CameraBoom->bDoCollisionTest = true;
    }
}