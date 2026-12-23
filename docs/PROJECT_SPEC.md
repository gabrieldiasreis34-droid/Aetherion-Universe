# Especificação do Projeto

## Produto
**Aetherion Universe** é um jogo de ficção científica em mundo aberto, multiplataforma, que combina exploração, simulação de vida, construção, economia, organização social e multiplayer.

## Plataformas e renderização
- Plataformas iniciais: PC com Windows e Android.
- Unreal Engine 5 é a engine proposta; a versão exata e as ferramentas para Android serão definidas após validar o ambiente de desenvolvimento.
- Usar níveis de qualidade gráfica escaláveis e configurações específicas para cada plataforma.
- Não presumir que recursos gráficos ou desempenho do PC estarão disponíveis no Android.
- Câmera em primeira e terceira pessoa, com alternância quando possível.

## Simulação do mundo
- Universos/instâncias separados, contendo sistemas estelares, estrelas, planetas, luas e regiões espaciais.
- Biomas planetários como oceanos, desertos, florestas, montanhas e ambientes alienígenas.
- Exploração de estações, asteroides, cometas e outros fenômenos espaciais.
- Eventos do mundo e ações dos jogadores podem deixar consequências persistentes no universo salvo.

## Personagens e sociedade
- Diversas espécies humanoides e alienígenas.
- Fases da vida, necessidades, saúde, alimentação, água e descanso.
- Habilidades, profissões, personalidade, relacionamentos, famílias e descendentes.
- Moradia, propriedades, cultura e costumes sociais.

## IA e ecologia
- Rotinas, memória, personalidade, trabalho, comércio e comportamento social dos NPCs.
- Unidades militares e de apoio controladas por IA.
- Fauna terrestre, aquática, aérea e alienígena.
- Alimentação, caça, reprodução, crescimento, envelhecimento, migração e comportamento territorial.
- Mudanças nos ecossistemas causadas por eventos ambientais e atividades dos jogadores.

## Construção, tecnologia e economia
- Casas, comunidades, cidades, bases, estações, fábricas, fazendas e estruturas de guildas.
- Naves espaciais, caças, transportes, cargueiros, veículos terrestres, robôs e drones.
- Personalização, melhorias, combustível, manutenção e reparos.
- Comércio entre jogadores, empresas, empregos, salários, propriedades, extração e produção de recursos, impostos e simulação de mercado.

## Organizações, governança e conflitos
- Guildas, alianças, governos, impérios, territórios, frotas e exércitos.
- Líderes de organizações e ocupantes de cargos políticos serão jogadores reais.
- A governança poderá incluir leis, nomeações, diplomacia, tratados, impostos, guerra e paz.
- Exércitos poderão combinar personagens de jogadores reais com unidades NPC controladas por IA.
- Conflitos poderão afetar comunidades, infraestrutura, planetas, rotas, mercados e ecossistemas.
- Destruição e recuperação deverão ser registradas como mudanças persistentes no estado do mundo, não apenas como efeitos visuais.

## Comunicação
- Texto: mensagens privadas, grupos e canais de guilda, aliança, planeta, sistema, universo e guerra.
- Voz: chamadas privadas/em grupo, voz por proximidade e canais de organizações/operações.
- Moderação: controles de volume, silenciar, bloquear, denunciar e ferramentas de moderação.

## Limitações do multiplayer
- Modelo preferencial: sessões hospedadas por jogadores, conexão direta/P2P e LAN quando viável.
- Não está planejada uma frota própria de servidores dedicados de jogo.
- Ainda poderão ser necessários serviços externos de retransmissão, travessia de NAT, autenticação, busca de partidas ou voz.
- Migração de host e persistência exigem projeto explícito de consistência, segurança e recuperação.
- A arquitetura hospedada por jogadores tem limites: não garante disponibilidade 24/7, há riscos de autoridade do host, limites de banda e escala finita por sessão.

## Fora do escopo da primeira versão jogável
- Um MMO de escala galáctica.
- Quantidade ilimitada de jogadores simultâneos.
- Simulação completa de todos os planetas o tempo todo.
- Migração de host sem perda garantida em qualquer falha de rede.
- Gráficos no nível máximo e idênticos no PC e no Android.

## Primeiro protótipo funcional
Um ambiente pequeno com um personagem, movimentação, alternância de câmera, interação, um NPC básico, uma criatura simples e sistema de salvar/carregar. O multiplayer será adicionado depois que o ciclo de simulação para um jogador estiver mensurável e estável.
