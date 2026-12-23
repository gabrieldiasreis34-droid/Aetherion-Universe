# HUD de sobrevivencia

## Implementacao inicial
A interface e criada em C++ pela classe `UAetherionHUDWidget`, sem depender de um asset UMG criado manualmente. O `AAetherionPlayerController` instancia a HUD para o controlador local, e o `AAetherionGameMode` seleciona esse controlador.

A HUD apresenta quatro barras:
- Vida
- Energia
- Fome
- Hidratacao

As barras leem os valores do `UAetherionSurvivalComponent` do personagem possuido. A interface e local a cada jogador; os valores exibidos chegam pela replicacao do componente de sobrevivencia.

## Arquivos
- `AetherionHUDWidget.h/.cpp`: construcao da interface e atualizacao das barras.
- `AetherionPlayerController.h/.cpp`: instancia a interface no cliente local.
- `AetherionGameMode.cpp`: configura o controlador personalizado.
- `AetherionUniverse.Build.cs`: inclui o modulo UMG.

## Limites e validacao pendente
- Layout inicial simples, no canto superior esquerdo.
- Ainda nao ha menu, inventario, botoes de toque, escalonamento responsivo ou traducao/localizacao.
- A aparencia usa estilos padrao da Unreal e precisa de refinamento visual.
- O codigo nao foi compilado nem executado na Unreal Engine; confirmar APIs e comportamento na versao escolhida antes de considerar a HUD validada.

## Proxima etapa
Criar interacoes de sobrevivencia: itens de comida e agua, inventario inicial, descanso e efeitos da energia sobre movimento. As acoes devem ser validadas no servidor e nao conceder atributos livremente a partir do cliente.
