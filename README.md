# ECO — campanha em 10 fases (v0.3 otimizada)

**Theo aprende a enxergar ouvindo.**

Depois de um acidente, Theo, de 11 anos, começa a perder a visão enquanto procura o irmão desaparecido. Nas cinco fases iniciais, o jogador aprende ecolocalização junto com ele: a visão cai de **85% para 0%**. Depois da Fase 5, cinco fases mais complexas combinam sequências de quatro sinos, plataformas temporárias que só existem enquanto o eco vive, vento que empurra Theo, rotas verticais e a Catedral do Eco.

Projeto em **Godot 4 + GDScript**, sem plugins, sem imagens externas e sem arquivos de áudio externos. Personagem, cenário, sombras, clima, partículas, interface e sons são gerados por código.

## Como rodar

### Jeito fácil: executável Windows

Extraia **ECO-v0.3-Windows.zip** e abra **ECO.exe**. Não precisa instalar nem abrir o Godot.

### Jeito de desenvolvimento: projeto no Godot

1. Instale o **Godot 4.x** (teste feito na versão 4.3 estável).
2. Clique em **Importar** e selecione `project.godot`.
3. Aperte **F5**.
4. A cena principal é `scenes/main_menu.tscn`.

## As 5 fases

| Fase | Nome | Visão | Aprendizado |
|---|---|---:|---|
| 1 | O jardim ainda tem cor | 85% | andar, pular, eco rápido, mapa e sino |
| 2 | A rua fica longe | 62% | materiais e eco carregado |
| 3 | O bosque dos sinos | 38% | sequência sonora e plataforma móvel |
| 4 | A água lembra | 16% | mapa da memória e ecos falsos |
| 5 | Noite sem olhos | 0% | só ecolocalização e prova da noite |
| 6 | Corredor dos quatro sinos | 0% | sequência de quatro sons e dois portões |
| 7 | Plataformas que respiram | 0% | plataformas temporárias de eco |
| 8 | Vento contra | 0% | vento, voz falsa e plataforma temporária |
| 9 | Torre do mapa | 0% | rota vertical e duas plataformas móveis |
| 10 | Catedral do Eco | 0% | prova completa e chamada do irmão |

O progresso é salvo automaticamente. Concluir uma fase libera a próxima. Cada fase tem **3 fragmentos de memória** opcionais (30 no total).

## Controles

| Ação | Teclado | Toque/mouse |
|---|---|---|
| Andar | `A`/`D` ou setas | botões na tela |
| Pular | `W` ou seta para cima | botão PULAR |
| Eco rápido | toque em `ESPAÇO` | toque/clique rápido |
| Eco forte | segure `ESPAÇO` e solte | segure e solte |
| Mapa da memória | `M` ou `Tab` | botão MAPA |
| Pista | `H` | — |
| Pausa | `P` ou `Esc` | — |
| Reiniciar fase | `R` | menu de pausa |

## Mapa da memória

O mapa não revela a fase inteira. Ele só guarda plataformas, sinos, portas, fragmentos e objetivo que Theo viu de perto ou tocou com o eco.

- Nas primeiras fases, a visão descobre uma área maior.
- Na Fase 4, o mapa vira ferramenta principal.
- Na Fase 5, só o eco desenha o mapa.

## Puzzles

- **Sinos de ressonância:** emita eco perto deles para abrir portões.
- **Sino pesado:** exige eco carregado.
- **Sequência de sinos:** repita a ordem por material; `H` toca a pista.
- **Cristais:** acordam plataformas móveis.
- **Ecos falsos:** a voz aguda imita o irmão; a verdadeira é mais grave.
- **Fragmentos:** memórias opcionais marcadas no mapa depois de descobertas.
- **Plataformas temporárias:** cristalinas, só ficam sólidas enquanto o eco vive nelas; piscam antes de sumir.
- **Vento:** riscos no ar e o cachecol mostram a direção; o vento empurra Theo nos pulos.

## Progressão do eco

| Fase | Alcance | Duração | Eco forte | Recarga forte |
|---|---:|---:|---:|---:|
| 1 | 220 px | 1,25 s | 360 px | 1,6 s |
| 2 | 255 px | 1,45 s | 405 px | 1,8 s |
| 3 | 290 px | 1,65 s | 450 px | 1,9 s |
| 4 | 325 px | 1,85 s | 490 px | 2,0 s |
| 5 | 365 px | 2,10 s | 540 px | 2,0 s |
| 6–10 | 380–445 px | 2,20–2,60 s | 560–655 px | 1,9 s |

Os valores ficam em `scripts/level_data.gd`. O sistema de pulso continua expondo `echo_range`, `echo_duration`, `echo_color` e `echo_cooldown` em `scripts/echo_system.gd`.

## Otimização v0.3

- Shader de visão sem leitura da tela e sem blur em tela cheia.
- MSAA desligado e interpolação de física ligada.
- Cenário, plataformas e interagíveis só redesenham perto da câmera; animações ambientes a 30 Hz.
- Menos segmentos/detalhes por plataforma, menos partículas do pulso e 40 raios de eco em vez de 64.
- Mapa só redesenha quando aberto ou quando descobre algo novo.
- Sons comuns pré-gerados no início da fase para evitar engasgos.
- HUD mostra versão e FPS para confirmar a build e a fluidez.

## Som procedural

`scripts/procedural_audio.gd` gera em memória:

- clique fraco/forte do Theo;
- retornos por material: pedra, madeira, terra, folhas e metal;
- sinos com altura própria por material e etapa da sequência;
- porta de pedra, fragmento, acerto e erro;
- passos, bengala, pulo e pouso;
- ambiente com vento, umidade e gotas;
- chamada distante do irmão, sintetizada por formantes e reverberação.

Obstáculo perto devolve som rápido e agudo; obstáculo longe devolve som atrasado e grave. Buraco e vazio não devolvem eco.

## Visual e animações

- Theo com mochila, fita do irmão, cachecol segmentado, cauda do casaco, cabelo com movimento secundário, respiração visível, varredura da bengala, ondulações nos passos, squash/stretch e pose de escuta.
- O olho de Theo abre menos a cada fase; na Fase 5 fica fechado.
- Cenário com parallax, céu em gradiente, lua, nuvens, pássaros, folhas caindo, vaga-lumes, chuva, árvores, ruínas, cipós, sombras e plataformas com estratos/raízes/grama.
- Visão parcial com dessaturação, borrão nas bordas, túnel visual e instabilidade na Fase 4.
- Portas, sinos, cristais e plataformas móveis animados por código.

## Estrutura

```text
ECO/
├── project.godot
├── scenes/
│   ├── main_menu.tscn
│   ├── campaign_level.tscn
│   └── level_1.tscn          # protótipo original preservado
├── scripts/
│   ├── game_state.gd         # progresso salvo
│   ├── level_data.gd         # dados das 5 fases
│   ├── main_menu.gd
│   ├── campaign_level.gd     # monta/controla as fases
│   ├── memory_map.gd
│   ├── vision_overlay.gd
│   ├── player.gd
│   ├── echo_system.gd
│   ├── echo_surface.gd
│   ├── echo_backdrop.gd
│   ├── echo_interactable.gd
│   ├── echo_door.gd
│   ├── moving_platform.gd
│   ├── temporary_platform.gd
│   ├── wind_zone.gd
│   ├── brother_point.gd
│   └── procedural_audio.gd
├── docs/
│   └── campanha_5_fases.md
└── tests/
    ├── smoke_test.gd
    └── campaign_smoke_test.gd
```

## Testes

```bash
godot --headless --path . --script res://tests/campaign_smoke_test.gd
```

O teste instancia menu e as dez fases, confere visão, movimento, eco, mapa, sequência de sinos, portas, áudio e desbloqueio. Ele não substitui o playtest humano no Windows.

## Limite honesto

A chamada “Theo!” é sintetizada por código, não uma gravação humana. Ela foi desenhada para soar como uma voz distante lembrada; uma gravação real pode substituí-la depois.
