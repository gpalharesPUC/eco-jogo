# Changelog do ECO

## v0.4.6 — 2026-12-13

- Versão web renderiza em resolução interna menor (55%) e amplia, pra tentar resolver o lag no navegador.

## v0.4.5 — 2026-12-13

- Versão web leve: no navegador o jogo roda a 30 FPS estáveis (física 30 Hz, menos raios/partículas do eco e redesenhos ambientes a 15 Hz), corrigindo os 5 FPS no GitHub Pages. Windows continua a 60 FPS.

## v0.4.4 — 2026-12-13

- Fase 7: plataforma temporária de retorno entre os sinos de madeira e folhas e plataformas temporárias durando mais, pra conseguir voltar se errar a sequência.
- Tecla R agora volta ao último checkpoint e recomeça a sequência de sinos (resgate anti-preso), em vez de reiniciar a fase inteira; dica no HUD.

## v0.4.3 — 2026-12-13

- Correção: nas fases 5 a 10 a parede final ficava antes do objetivo e impedia finalizar a fase; parede movida pra depois do ponto do irmão e chão final da Fase 5 estendido.

## v0.4.2 — 2026-12-13

- Créditos no menu principal deixando claro que o jogo foi feito com IA (ideia e direção de Gustavo, código e arte em colaboração com a Muse).
- README com seção "Feito com IA" e botão de download pelas Releases.

Histórico reconstruído a partir dos pacotes de cada entrega
(13/12/2026). A partir daqui, cada atualização entra como
commit novo e cada versão jogável ganha uma tag.

## v0.4.1 — 13/12/2026
- Correção: túnel de visão não apaga mais o eco nas bordas da tela
- Alcance do eco +45% e duração maior em todas as fases
  (Fase 5: 365→530 px, eco forte 540→785 px)

## v0.4.0 — 13/12/2026
- Fases 11–20 com rotas frente/sobe/volta e complexidade crescente
- Sombras do Silêncio (eco carregado atordoa) e zonas de silêncio
- Fase 21: boss Guardião do Silêncio (3 sinos → núcleo → eco carregado)
- Filminho de reencontro com o irmão depois do boss
- Mini tutorial de 4 telas quando não há jogo salvo
- Menu com 21 fases e 63 fragmentos

## v0.3.0 — 13/12/2026
- Otimização: shader leve, culling, draw calls 2.196 → ~530
- Fases 6–10: quatro sinos, plataformas temporárias, vento, torre
- HUD em cápsulas com versão e FPS

## v0.2.0 — 13/12/2026
- Campanha de 5 fases: visão 85% → 62% → 38% → 16% → 0%
- Mapa da memória, sinos, sequências, ecos falsos, fragmentos
- Menu com progresso salvo e desbloqueio de fases

## v0.1.0 — 13/12/2026
- Fase 1 jogável: Theo, pulso de eco, som procedural por material
- Três desafios de plataforma e chamada final do irmão
