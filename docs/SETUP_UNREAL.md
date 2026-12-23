# Preparação do Projeto na Unreal Engine

## Estado desta etapa
O repositório contém agora o descritor inicial do projeto Unreal (.uproject), o módulo C++ principal, os alvos de compilação e configurações iniciais. Esses arquivos formam um esqueleto de projeto; ainda não comprovam que o projeto compila ou executa.

## Antes de abrir
1. Instale uma versão estável da Unreal Engine 5 compatível com o seu PC.
2. No instalador da Unreal Engine, instale também os componentes de desenvolvimento C++ para Windows.
3. Para Android, instale e configure os componentes Android exigidos pela versão escolhida da Unreal Engine (SDK, NDK, JDK e ferramentas de compilação).
4. Associe o arquivo `AetherionUniverse.uproject` à versão instalada da Unreal Engine.
5. Gere os arquivos de projeto da IDE, abra a solução e compile o alvo Editor em configuração Development.
6. Abra o projeto no editor e confirme que o mapa inicial carrega.

## Plataformas
- Windows: primeira plataforma de validação do editor e da compilação.
- Android: habilitar e validar depois de confirmar a versão da Unreal Engine e a cadeia de ferramentas Android exigida por ela.

## Próximas tarefas técnicas
- Criar o personagem jogável e os controladores de câmera em primeira/terceira pessoa.
- Configurar joystick virtual padrão e mapeamentos equivalentes para gamepad no Android.
- Criar interface UMG mobile com botões de pulo e alternância de câmera; a função de alternância já fica exposta para Blueprint.
- Criar um mapa de teste pequeno.
- Adicionar interação e salvamento/carregamento.
- Medir desempenho no PC e em um aparelho Android real.

## Controles mobile preparados
O projeto aponta para a interface padrão de joysticks virtuais da Unreal e mapeia os eixos de gamepad usados por ela. A interface visual final (incluindo botão de câmera e layout adaptado a diferentes telas) ainda precisa ser criada em UMG e testada em aparelho real.

## Observação
A versão da Unreal Engine e as versões de SDK/NDK/JDK não foram fixadas neste repositório. Elas devem ser escolhidas em conjunto, conforme a documentação oficial da versão instalada. Não tente compilar antes dessa validação.
