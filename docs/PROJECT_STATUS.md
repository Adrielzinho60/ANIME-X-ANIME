# Estado do projeto — Anime x Anime

Atualizado: 2026-12-23

## Trabalho atual
- Etapa: 2 — primeira versão jogável.
- Branch: `gpt/first-playable-island`.
- Base: `gpt/save-manager-stage-1` (PR #1 continua separado).
- Não mesclar na main sem aprovação do diretor.

## Implementado nesta branch
- Cena inicial passa a abrir a ilha 3D procedural.
- Cinco personagens definidos com classes, raridades, atributos e habilidades próprias.
- Sorteio inicial usa SaveManager existente e persiste o resultado uma única vez.
- HUD com controles direcionais touch, ataque, habilidade, seleção de personagem e menu de portais.
- Ilha com terreno, água, vegetação, cristais e cinco estruturas de portal.
- Portais de destino para três mundos; mundos 2 e 3 mostram requisitos e permanecem bloqueados até a progressão ser implementada.
- Dois portais extras iniciam encontros simples contra chefes; vitória concede cristal dimensional.

## Limitações conhecidas
- Modelos de personagem e cenário são meshes procedurais temporárias; ainda não são modelos anime finais.
- Ainda não há rig/clip de animação, IA de chefe, combate com hitbox/alcance, missões nem desbloqueio de mundos/personagens.
- O botão de ataque é um primeiro loop de teste, não o sistema de combate final.

## Validação pendente
- Executar CI e corrigir erros de parser/execução.
- Instalar e testar em Android ARM32 e ARM64.
- Validar controles, sorteio persistente, seleção e portais no aparelho.
