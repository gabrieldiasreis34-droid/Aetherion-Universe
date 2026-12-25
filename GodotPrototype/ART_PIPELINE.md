# Aetherion Universe — Direção de arte e pipeline de assets

Este documento orienta a produção e integração dos recursos visuais do vertical slice Godot para Android, com escalabilidade futura para PC. O objetivo é substituir progressivamente as formas procedurais temporárias por assets 3D autorais, otimizados e consistentes.

## Direção visual

- Ficção científica exploratória com leitura visual clara em telas pequenas.
- Silhuetas reconhecíveis à distância; detalhes finos reservados para close-ups.
- Materiais PBR com roughness/metallic moderados, emissivos apenas em energia, sinalização e tecnologia.
- Paleta do planeta inicial Nexus-01: rochas grafite e azul-petróleo, vegetação verde-esmeralda, cristais ciano, tecnologia em azul frio e pequenos acentos âmbar.
- Iluminação atmosférica com ciclo dia/noite, névoa distante e sombras econômicas no perfil Android.
- Evitar aparência de protótipo de primitivas: os meshes procedurais atuais são placeholders funcionais e devem ser substituídos por modelos com silhuetas, UVs, materiais e detalhes próprios.

## Pacote visual prioritário

### 1. Nexus-01 — cenário inicial
- Terreno modular com variação de altitude, encostas, afloramentos rochosos e áreas caminháveis.
- Bioma alienígena inicial: árvores/fungos de copa larga, plantas baixas, cristais energéticos e pequenas poças.
- Céu, horizonte, nuvens/névoa e iluminação dia/noite.
- Posto avançado com módulos, antena, portas, painéis luminosos e pontos de interação.
- LODs e instanciamento para vegetação, pedras e detritos.

### 2. Explorador — personagem jogável
- Modelo humanoide original com traje espacial modular, capacete/visor, mochila de suporte de vida, luvas e botas.
- Rig humanoide compatível com animações: idle, caminhada, corrida, salto, queda, aterrissagem e interação.
- Materiais separados para tecido, polímero, metal, visor e luzes emissivas.
- Colisor simples independente do mesh visual.

### 3. Fauna alienígena
- Criatura terrestre pequena de Nexus-01 com corpo, membros e cauda articuláveis.
- Animações: idle, andar, correr/fugir, observar e alimentar-se.
- Próximas famílias: voadora, aquática e espécies de outros biomas.
- Lógica de comportamento separada do modelo visual.

### 4. Construções e veículos
- Base modular: fundação, parede, porta, janela, teto, terminal, gerador e antena.
- Naves: cápsula de pouso inicial, nave exploradora e cargueiro em fases posteriores.
- Veículos terrestres e drones como conteúdo posterior ao vertical slice.

### 5. UI e efeitos
- HUD legível em 16:9 e telas Android variadas, com áreas seguras para controles touch.
- Ícones vetoriais consistentes, painéis translúcidos e hierarquia tipográfica.
- Efeitos leves: brilho de cristal, partículas ambientais, poeira, faíscas e feedback de coleta/construção.

## Especificação técnica de assets

- Formato de integração preferido: glTF 2.0 (.glb) para modelos, rigs e animações.
- Texturas: PNG/WebP; preferir mapas 1K para assets comuns e 2K apenas para protagonistas/peças em close.
- Materiais: Metallic-Roughness PBR; evitar excesso de transparência e emissivos.
- Escala: personagem humanoide com cerca de 1,8 m; aplicar transformações e escala antes da exportação.
- Malhas: normais consistentes, pivôs úteis, nomes claros e colisões simplificadas separadas.
- Android: meshes de baixa/média complexidade, LODs, atlas de textura, instancing e limite de luzes/sombras dinâmicas.
- PC: permitir qualidade maior por escalabilidade de resolução, sombras, distância de desenho e densidade de vegetação.
- Convenção de nomes: `ENV_Nexus01_*`, `CHR_Explorer_*`, `CRE_*`, `BLD_*`, `VEH_*`, `UI_*`, `VFX_*`.

## Organização prevista

```
GodotPrototype/
  assets/
    environments/nexus01/
    characters/explorer/
    creatures/terrestrial/
    structures/outpost/
    vehicles/
    materials/
    textures/
    animations/
    ui/
    vfx/
  scenes/
  scripts/
  tests/
```

Os diretórios de assets devem conter arquivos-fonte/exportados reais; não adicionar arquivos vazios nem fingir que modelos finais existem. Os recursos procedurais atuais continuam como fallback até cada asset ser integrado e validado.

## Ordem de produção e critérios de aceite

1. Nexus-01: terreno, rochas, vegetação, cristais, posto avançado e atmosfera.
2. Explorador: modelo, materiais, rig e animações básicas.
3. Criatura terrestre: modelo, rig, animações e integração com comportamento existente.
4. Construções modulares e props interativos.
5. UI, ícones e VFX.
6. Naves e veículos para a expansão do vertical slice.

Cada pacote só é considerado integrado quando:
- abre sem erros no Godot 4;
- escala e colisões estão corretas;
- materiais aparecem corretamente no renderer Mobile;
- desempenho é aceitável no Android-alvo;
- existe fallback ou LOD adequado;
- a cena e os testes automatizados continuam funcionando.

## Estado atual

O protótipo já cria cenário, explorador, criatura, posto avançado, cristais e vegetação por código dentro do Godot. Esses elementos são modelos procedurais simples, não modelos finais de alta qualidade. Este documento define a direção e o pipeline; não representa assets 3D externos já produzidos.
