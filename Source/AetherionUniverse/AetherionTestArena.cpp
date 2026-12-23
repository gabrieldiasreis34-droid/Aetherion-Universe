#include "AetherionTestArena.h"

#include "Components/SceneComponent.h"
#include "Components/StaticMeshComponent.h"
#include "Components/DirectionalLightComponent.h"
#include "UObject/ConstructorHelpers.h"

AAetherionTestArena::AAetherionTestArena()
{
    PrimaryActorTick.bCanEverTick = false;

    USceneComponent* SceneRoot = CreateDefaultSubobject<USceneComponent>(TEXT("SceneRoot"));
    SetRootComponent(SceneRoot);

    Ground = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("Ground"));
    Ground->SetupAttachment(SceneRoot);
    Ground->SetRelativeLocation(FVector(0.0f, 0.0f, -100.0f));
    Ground->SetRelativeScale3D(FVector(50.0f, 50.0f, 1.0f));
    Ground->SetCollisionProfileName(TEXT("BlockAll"));

    ObstacleA = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("ObstacleA"));
    ObstacleA->SetupAttachment(SceneRoot);
    ObstacleA->SetRelativeLocation(FVector(500.0f, 0.0f, 100.0f));
    ObstacleA->SetRelativeScale3D(FVector(2.0f, 2.0f, 2.0f));
    ObstacleA->SetCollisionProfileName(TEXT("BlockAll"));

    ObstacleB = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("ObstacleB"));
    ObstacleB->SetupAttachment(SceneRoot);
    ObstacleB->SetRelativeLocation(FVector(-500.0f, 0.0f, 100.0f));
    ObstacleB->SetRelativeScale3D(FVector(2.0f, 2.0f, 2.0f));
    ObstacleB->SetCollisionProfileName(TEXT("BlockAll"));

    ObstacleC = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("ObstacleC"));
    ObstacleC->SetupAttachment(SceneRoot);
    ObstacleC->SetRelativeLocation(FVector(0.0f, 500.0f, 100.0f));
    ObstacleC->SetRelativeScale3D(FVector(2.0f, 2.0f, 2.0f));
    ObstacleC->SetCollisionProfileName(TEXT("BlockAll"));

    ObstacleD = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("ObstacleD"));
    ObstacleD->SetupAttachment(SceneRoot);
    ObstacleD->SetRelativeLocation(FVector(0.0f, -500.0f, 100.0f));
    ObstacleD->SetRelativeScale3D(FVector(2.0f, 2.0f, 2.0f));
    ObstacleD->SetCollisionProfileName(TEXT("BlockAll"));

    SunLight = CreateDefaultSubobject<UDirectionalLightComponent>(TEXT("SunLight"));
    SunLight->SetupAttachment(SceneRoot);
    SunLight->SetRelativeRotation(FRotator(-45.0f, -35.0f, 0.0f));
    SunLight->SetIntensity(8.0f);

    static ConstructorHelpers::FObjectFinder<UStaticMesh> CubeMesh(
        TEXT("/Engine/BasicShapes/Cube.Cube"));

    if (CubeMesh.Succeeded())
    {
        Ground->SetStaticMesh(CubeMesh.Object);
        ObstacleA->SetStaticMesh(CubeMesh.Object);
        ObstacleB->SetStaticMesh(CubeMesh.Object);
        ObstacleC->SetStaticMesh(CubeMesh.Object);
        ObstacleD->SetStaticMesh(CubeMesh.Object);
    }
}