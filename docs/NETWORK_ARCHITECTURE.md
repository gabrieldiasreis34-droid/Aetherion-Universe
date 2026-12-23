# Arquitetura de Rede e Persistência

## Direção escolhida
Sessões híbridas hospedadas por jogadores:
- A sessão ativa é simulada pelo jogador que atua como host.
- Os demais jogadores se conectam diretamente quando possível; LAN será suportada quando viável.
- Serviços externos de retransmissão e travessia de NAT poderão ser necessários em redes que não permitem conexão direta.
- Quando todos saírem, o mundo será salvo e a sessão ativa será encerrada.
- Quando alguém retornar, o último ponto de salvamento válido será carregado e uma nova sessão será iniciada com outro host.

## Processo de migração de host
1. Detectar a queda do host por regras de sinal periódico (heartbeat) e tempo limite.
2. Congelar ou restringir ações críticas que alterem o estado durante a transição.
3. Eleger um jogador elegível com critérios determinísticos, como conectividade, estabilidade, capacidade do dispositivo e política acordada.
4. Transferir a cópia de estado mais recente validada e os eventos posteriores disponíveis nos demais jogadores.
5. Estabelecer a nova autoridade e reconectar os clientes.
6. Validar inventários, propriedade, economia e regras de integridade do mundo.
7. Retomar a sessão; se a migração falhar, recuperar o ponto de salvamento válido mais recente.

## Consistência e proteção contra exploração
- Cópias periódicas do estado (snapshots) e registros de eventos com tamanho limitado.
- Cópias de recuperação replicadas ou distribuídas para dados críticos.
- Versão do formato de salvamento e verificações de integridade.
- Identificadores de transação idempotentes para trocas e alterações de inventário.
- Não usar o termo “autoridade do servidor” para sugerir que existe um servidor dedicado: a autoridade é atribuída temporariamente ao host.
- A autoridade do host é uma limitação de confiança. Economias competitivas e combates PvP de alto impacto podem exigir validação externa confiável ou outra arquitetura.

## Ciclo de persistência
- **Ativa:** o host mantém o estado autoritativo da sessão.
- **Migração:** operações que alteram o estado são pausadas ou restringidas.
- **Inativa:** todos saíram; o ponto de salvamento é gravado e a sessão é encerrada.
- **Retomada:** carregar o salvamento, validar formato e integridade e iniciar uma nova sessão com um host.

## Limitações conhecidas
- Se o estado mais recente existir apenas no host que caiu, parte do progresso recente poderá ser perdida.
- A migração pode exigir uma pausa e falhar se não houver outro jogador adequado.
- Sessões hospedadas por jogadores não garantem simulação contínua 24 horas por dia.
- Coordenação entre universos, batalhas em grande escala e voz poderão exigir serviços externos.
- P2P não elimina custos de infraestrutura nem a complexidade de engenharia de rede.

## Testes de aceitação do protótipo
- Host encerra normalmente enquanto há dois ou mais jogadores conectados.
- Processo do host é fechado à força.
- O candidato a novo host desconecta durante a migração.
- Partições de rede e latência elevada.
- Reconexão após salvar e encerrar a sessão.
- Repetição de transações de inventário/troca não duplica itens nem moedas.
- Salvamento corrompido recupera a cópia válida anterior.
