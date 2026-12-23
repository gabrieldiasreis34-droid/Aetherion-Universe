# Avaliacao de engines para Aetherion Universe

## Contexto
O projeto tem como alvo Android e PC, multiplayer por sessoes hospedadas por jogadores, simulacao de vida, mundo aberto e ambicao visual elevada. O desenvolvimento atual esta sendo acompanhado pelo usuario em um dispositivo Android, sem computador Windows disponivel.

## Comparacao preliminar

| Engine | Pontos fortes | Limitacoes relevantes |
|---|---|---|
| Unreal Engine 5 | Recursos visuais avancados, C++, ecossistema para mundos 3D complexos. | Ferramentas e compilacao exigem ambiente desktop potente; nao e pratico desenvolver diretamente no telefone. |
| Unity | Ecossistema maduro para Android e PC, ferramentas e plugins numerosos, plano Personal gratuito sujeito aos criterios oficiais. | Editor e fluxo de desenvolvimento exigem computador; arquitetura e ferramentas de mundo aberto precisam ser montadas. |
| Godot 4 | Gratuito, codigo aberto, exportacao Android/desktop, APIs multiplayer e editor Android em acesso antecipado. | Editor Android tem limitacoes; para escala visual AAA e mundos enormes sera necessario trabalho tecnico significativo e validacao de desempenho. |
| O3DE | Codigo aberto, C++, renderizacao PBR e arquitetura modular. | Fluxo mais exigente, ferramentas desktop; nao oferece vantagem pratica clara para desenvolvimento pelo telefone. |

## Recomendacao provisoria

**Godot 4 e a opcao mais pratica para um primeiro prototipo acompanhado pelo Android.** Isso nao significa que seja a melhor engine para atingir todos os objetivos visuais e de escala do projeto. Unity seria a alternativa comercial mais forte caso haja acesso futuro a um computador adequado. Unreal permanece uma opcao valida se for possivel usar uma maquina Windows/Linux de desenvolvimento ou uma build farm compativel.

## Proximo passo antes de migrar

1. Criar um prototipo minimo em Godot: personagem 3D, camera primeira/terceira pessoa, terreno simples e HUD.
2. Testar a edicao e exportacao no Android real.
3. Medir desempenho no aparelho e validar exportacao desktop por pipeline apropriado.
4. Comparar o resultado com a estrutura Unreal existente.
5. Somente entao decidir se a migracao completa vale o custo.

## Preservacao do trabalho atual

A implementacao Unreal existente deve permanecer no repositorio como prototipo de referencia ate a decisao final. Nao apagar nem reescrever os arquivos Unreal antes de validar o prototipo alternativo. As regras de gameplay, economia, sobrevivencia, multiplayer e simulacao devem ser documentadas de forma independente da engine sempre que possivel.

## Fontes oficiais consultadas
- Unity: https://unity.com/products
- Godot Android export: https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html
- Godot Android editor: https://docs.godotengine.org/en/stable/tutorials/editor/using_the_android_editor.html
- Godot features: https://docs.godotengine.org/en/stable/about/list_of_features.html
- O3DE platforms: https://docs.o3de.org/docs/welcome-guide/supported-platforms/
