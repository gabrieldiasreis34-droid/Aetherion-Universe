# Aetherion Universe

Jogo de ficção científica em mundo aberto e simulação de vida, multiplataforma para **PC com Windows e Android**, com Unreal Engine 5 como tecnologia proposta.

> **Estado do projeto:** fundação e protótipos iniciais em C++. Ainda não existe uma versão jogável nem um APK; o código ainda não foi compilado ou validado na Unreal Engine.

## Visão do projeto
Explorar mundos de ficção científica; acompanhar diferentes fases da vida de personagens; construir comunidades e organizações; interagir com personagens controlados por IA e ecossistemas vivos; e jogar online em sessões hospedadas pelos próprios jogadores.

## Plataformas-alvo
- PC com Windows
- Android

## Pilares principais
- **Exploração:** planetas, luas, sistemas solares, estações e viagens espaciais.
- **Simulação de vida:** evolução dos personagens, necessidades, relacionamentos, profissões e famílias.
- **Mundos vivos:** NPCs com IA, fauna, ecossistemas e consequências ambientais.
- **Construção e economia:** edificações, produção, comércio, propriedades e recursos.
- **Governança dos jogadores:** guildas, alianças, governos, diplomacia e guerras lideradas por jogadores reais.
- **Forças combinadas:** jogadores reais e unidades controladas por IA atuando nos mesmos exércitos.
- **Comunicação:** canais de texto e recursos de voz com ferramentas de moderação.
- **Multiplayer:** sessões hospedadas por jogadores, migração híbrida de host e salvamento/recuperação.

## Direção da rede
O projeto não prevê manter uma frota própria de servidores dedicados de jogo. As sessões serão hospedadas por jogadores, usando conexão direta/P2P ou rede local (LAN) quando viável. Ainda poderão ser necessários serviços externos para atravessar NAT, retransmissão de conexão, autenticação, busca de partidas ou voz. Essa arquitetura não equivale a um MMO massivo com mundo persistente 24 horas por dia.

## Estratégia de desenvolvimento
Primeiro será criado um protótipo pequeno e testável; depois, o projeto será expandido:
1. Fundação do projeto e configurações para cada plataforma.
2. Um pequeno ambiente explorável, personagem e interações básicas.
3. Necessidades do personagem e ciclo inicial de sobrevivência.
4. Simulação de NPCs e animais.
5. Construção e ciclo de coleta de recursos.
6. Multiplayer hospedado por jogadores, persistência e migração de host.
7. Sistemas sociais, organizações e simulação de mundos maiores.

## Documentação
- [Especificação do projeto](docs/PROJECT_SPEC.md)
- [Arquitetura de rede](docs/NETWORK_ARCHITECTURE.md)
- [Plano de desenvolvimento](docs/ROADMAP.md)
- [Preparação da Unreal Engine](docs/SETUP_UNREAL.md)
- [Sistema de sobrevivência](docs/SURVIVAL_SYSTEM.md)
- [HUD de sobrevivência](docs/HUD_SURVIVAL.md)
- [Avaliação de engines](docs/ENGINE_EVALUATION.md)

## Estrutura técnica inicial
O repositório contém um descritor .uproject, um módulo C++ e classes iniciais para personagem, cenário de teste, atributos de sobrevivência e HUD em C++. Essa estrutura ainda precisa ser aberta, associada a uma versão instalada da Unreal Engine e compilada para ser considerada validada.

## Observação importante
As metas de desempenho, os dispositivos compatíveis e o escopo das funcionalidades precisam ser validados por protótipos e testes em aparelhos reais. Recursos gráficos avançados exigirão configurações escaláveis e ajustes específicos para cada plataforma.
