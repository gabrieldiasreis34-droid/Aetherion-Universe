# Sistema de sobrevivencia do personagem

## Objetivo
A primeira camada de simulacao de vida do personagem e composta por quatro atributos: vida, energia, fome e hidratacao. A implementacao inicial fica em `UAetherionSurvivalComponent`, anexada ao personagem `AAetherionCharacter`.

## Atributos iniciais
Todos os atributos usam uma escala de 0 a 100:

| Atributo | Inicial | Comportamento atual |
|---|---:|---|
| Vida | 100 | Diminui quando fome ou hidratacao chegam a zero; tambem pode receber dano direto. |
| Energia | 100 | Pode ser restaurada pela funcao de descanso. |
| Fome | 100 | Diminui continuamente enquanto o componente esta ativo. |
| Hidratacao | 100 | Diminui continuamente enquanto o componente esta ativo. |

## Regras e valores provisórios
- Fome: perda de 0,015 ponto por segundo.
- Hidratacao: perda de 0,025 ponto por segundo.
- Fome zerada: dano de 0,5 ponto de vida por segundo.
- Hidratacao zerada: dano de 1 ponto de vida por segundo.
- Descanso: recupera 2 pontos de energia por segundo solicitado.
- Consumo de alimento e agua, descanso e dano direto sao expostos como funcoes para Blueprint/C++.

Esses numeros sao apenas parametros iniciais de prototipo. Precisam ser ajustados com testes de ritmo de jogo e balanceamento.

## Multiplayer e autoridade
- O componente e configurado para replicacao.
- A simulacao periodica e executada somente no servidor/autoridade.
- Vida, energia, fome e hidratacao sao propriedades replicadas.
- As operacoes de consumo, descanso e dano possuem chamadas RPC para o servidor quando solicitadas por um cliente.

A implementacao ainda nao substitui validacoes completas contra trapaças. Antes de um multiplayer publico, as solicitacoes devem validar origem, limites, inventario, itens consumidos, cooldowns e contexto da acao no servidor.

## Limites atuais
- Ainda nao existe HUD para mostrar as barras de atributos.
- Nao ha inventario, itens de comida/bebida, animacoes, estados de sono ou efeitos visuais.
- Energia ainda nao afeta corrida, combate ou outras acoes.
- Nao ha salvamento persistente dos atributos.
- O codigo ainda nao foi compilado ou testado na Unreal Engine.

## Proximas etapas
1. Criar HUD responsiva para PC e Android.
2. Conectar alimento e agua a um inventario real, sem permitir restauracao arbitraria.
3. Fazer energia influenciar corrida e outras atividades.
4. Implementar descanso em camas/locais apropriados e estados de sono.
5. Integrar salvamento e carregamento dos atributos.
6. Testar replicacao, perda de conexao e limites de chamadas RPC.
