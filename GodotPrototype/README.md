# Aetherion Universe — protótipo Godot 4

Projeto separado da estrutura Unreal, preservada no repositório. Esta etapa entrega um primeiro cenário explorável e sistemas básicos locais.

## O que está implementado
- Cena 3D com céu procedural, iluminação e terreno.
- Vegetação, rochas, cristais luminosos, pequeno posto avançado e criatura alienígena construídos proceduralmente.
- Personagem 3D com movimento, gravidade, pulo e câmera em primeira/terceira pessoa.
- Controles: teclado WASD, Shift, Espaço, E e V no PC; joystick por toque no lado esquerdo, arraste no lado direito para olhar e botões na tela no Android.
- Corrida com consumo e regeneração de fôlego, também acessível pelo botão CORRER no Android.
- HUD com planeta/setor, barras de vida, fome, sede e fôlego, inventário e mensagens.
- Sobrevivência com fome e sede que diminuem ao longo do tempo; vida é afetada quando uma necessidade chega a zero.
- Recursos coletáveis separados por categoria: 12 cristais, 6 frutas e 5 recipientes de água.
- Consumo de frutas para recuperar fome e água para recuperar sede.
- Coleta de cristais por proximidade e inventário de energia.
- Construção funcional de uma baliza de sinalização por 3 cristais, com luz própria.
- Fauna com detalhes adicionais, movimento de errância e reação de fuga quando o jogador se aproxima.
- Ciclo contínuo de dia e noite com rotação e intensidade dinâmica da luz solar.
- Salvamento automático a cada 15 segundos e ao fechar: posição do jogador, inventário, vida, fome, sede, fôlego, recursos ainda disponíveis, balizas construídas e horário do ciclo.
- Objetos do cenário posicionados acompanhando a altura do terreno procedural.
- Renderizador Mobile como padrão para Android; projeto 3D permanece portátil para PC.
- GitHub Actions importa o projeto e executa a cena em modo headless.

## Abrir no Android
1. Baixe o Godot 4 para Android: https://godotengine.org/download/android/
2. Baixe/clonar o repositório no dispositivo.
3. Importe o projeto em GodotPrototype/project.godot.
4. Abra a cena principal e execute.

## Controles
| Ação | Android | PC |
|---|---|---|
| Mover | Toque e arraste em qualquer ponto da zona inferior esquerda | WASD |
| Olhar | Arraste no lado direito | Mouse |
| Pular | Botão PULAR | Espaço |
| Interagir/coletar | Botão USAR | E |
| Alternar câmera | Botão CÂMERA | V |
| Correr | Botão CORRER | Shift ou botão CORRER |

## Estado e limitações
Este é um vertical slice inicial, não o jogo completo. A fauna ainda é decorativa; fome, sede, vida e fôlego agora têm efeitos básicos integrados; inventário, necessidades, posição, recursos coletáveis restantes e balizas construídas são persistidos em `user://aetherion_save.json`. Não há ainda combate, sistema amplo de construção, multiplayer ou APK validado. O salvamento local foi implementado, mas ainda precisa ser verificado em execução real no Android. A baliza é a primeira receita de construção funcional; ainda não é um sistema modular de bases. Os elementos 3D desta etapa são modelos procedurais feitos no próprio Godot, não imagens conceituais externas.

## Validação
O workflow .github/workflows/godot-check.yml importa o projeto e inicia a cena em modo headless. A aprovação dessa verificação não substitui teste gráfico e de toque em um aparelho Android real.
