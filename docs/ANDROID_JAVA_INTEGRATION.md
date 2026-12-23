# Integração Java no Android — Aetherion Universe

## Decisão de arquitetura

O núcleo do jogo permanece em C++ e Blueprint na Unreal Engine. Java será usado somente como camada de integração com APIs nativas do Android, por meio do sistema de plugins Android da Unreal e de chamadas controladas entre C++/Blueprint e Java.

Não duplicar em Java sistemas que pertencem ao motor do jogo.

## Usos previstos

1. **Permissões Android:** solicitar permissões em tempo de execução quando um recurso realmente precisar delas.
2. **Vibração e feedback tátil:** oferecer retorno tátil para ações de interface, alertas e eventos, respeitando as configurações do aparelho.
3. **Compartilhamento nativo:** abrir o menu de compartilhamento do Android para convites e conteúdo criado pelo jogador.
4. **Notificações locais:** lembretes e avisos locais, somente quando autorizados pelo jogador e compatíveis com as políticas atuais do Android.
5. **Integrações opcionais da plataforma:** preparar pontos de integração para serviços oficiais de jogos, login ou conquistas, caso sejam escolhidos posteriormente.

## O que continua no C++/Unreal

- Movimento, câmera, combate, física e gameplay.
- IA de NPCs e simulação de ecossistemas.
- Mundo, planetas, construção e economia.
- Estado autoritativo da sessão multiplayer e validação de ações.
- Salvamento principal do jogo usando os sistemas de SaveGame/Unreal.
- Interface de jogo multiplataforma, preferencialmente em UMG/Blueprint.

## Segurança e privacidade

- Não guardar segredos, chaves privadas ou credenciais permanentes dentro do APK.
- Java no cliente não é uma autoridade de segurança: decisões críticas de economia, cargos, inventário e multiplayer precisam de validação pela autoridade da sessão/serviço confiável.
- Pedir somente permissões necessárias, no momento em que forem necessárias.
- Notificações e integrações devem ser opcionais e respeitar consentimento e configurações do usuário.

## Plano de implementação

1. Fixar e validar uma versão da Unreal Engine e a cadeia de ferramentas Android compatível.
2. Criar um plugin Android mínimo com uma função de teste Java chamada pela Unreal.
3. Validar compilação e execução em aparelho Android real.
4. Adicionar uma função por vez (primeiro feedback tátil; depois compartilhamento e notificações, se aprovados).
5. Manter fallback seguro: se a integração Android não estiver disponível, o jogo deve continuar funcionando sem esse recurso.

## Estado

Este documento define o escopo planejado. Ainda não há código Java integrado nem APK compilado. A implementação deve começar depois de validar a versão da Unreal e o fluxo de build Android, para evitar adicionar classes ou configurações incompatíveis com a versão do motor.
