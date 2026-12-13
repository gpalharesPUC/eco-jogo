# ECO — Fase 1

**Theo só enxerga quando o mundo responde.**

Theo tem 11 anos, ficou cego depois de um acidente e está procurando o irmão desaparecido. Nesta primeira fase, ele atravessa uma ruína tomada pela mata usando apenas ecolocalização: o jogador também joga no escuro e precisa memorizar o cenário enquanto o eco ainda está aceso.

O projeto foi feito em **Godot 4 + GDScript**, sem plugins, sem imagens externas e sem arquivos de áudio externos. Personagem, plataformas, árvores, ruínas, sombras, partículas e sons são gerados por código.

## Como rodar

### Jeito fácil: executável Windows

Se você recebeu o pacote **ECO-Fase1-Windows.zip**, extraia e abra **ECO.exe**. Não precisa instalar nem abrir o Godot.

### Jeito de desenvolvimento: projeto no Godot

1. Instale o **Godot 4.x** (a versão usada no teste foi a 4.3 estável).
2. Abra o Godot e clique em **Importar**.
3. Selecione o arquivo `project.godot` desta pasta.
4. Com o projeto aberto, aperte **F5**.
5. Se o Godot perguntar a cena principal, ela já está configurada como `scenes/level_1.tscn`.

Não é necessário instalar plugin, baixar fonte, imagem ou som.

## Controles

| Ação | Teclado | Toque/mouse |
|---|---|---|
| Andar | `A`/`D` ou setas esquerda/direita | botões na tela |
| Pular | `W` ou seta para cima | botão `↑` |
| Eco rápido | toque em `ESPAÇO` | toque/clique rápido |
| Eco forte | segure `ESPAÇO` e solte | segure e solte |
| Reiniciar | `R` | — |
| Sair | `Esc` | — |

O pulo é variável: soltar `W`/seta cedo produz um salto mais curto, útil para precisão. O jogo também tem coyote time e jump buffer, então o pulo responde bem mesmo quando o jogador aperta um instante antes de pousar ou logo depois de sair da borda.

## A Fase 1

A fase tem três desafios principais:

1. **Plataforma próxima** — ensina a emitir o eco e confiar na memória.
2. **Ponte quebrada com buraco** — sem eco, o vazio é só silêncio; com eco, as bordas aparecem.
3. **Plataforma alta** — exige salto preciso e leitura rápida do cenário.

No fim fica o **Ponto de Eco do Irmão**. Ao chegar lá, um pulso volta do outro lado, toca uma chamada distante sintetizada — “Theo!” — e aparece a frase: **“Você está perto... continue ouvindo.”**

Se Theo cair, ele renasce no último trecho seguro, com um eco pequeno e gratuito para se reorientar.

## Como o eco funciona

Na Fase 1:

- alcance normal: **250 px**;
- duração normal: **1,5 s**;
- cor: **branco**;
- eco carregado: até **435 px** e **2,45 s**;
- recarga do eco totalmente carregado: **2,0 s**;
- recarga do eco rápido: **0,55 s**.

A onda não acende a fase inteira de uma vez. Cada fatia de plataforma, árvore, arco e cipó aparece quando a frente do pulso chega nela. Depois, a imagem apaga suavemente e volta o preto.

Para mudar a progressão, selecione o nó **EchoSystem** na cena e altere no Inspetor:

- `echo_range`
- `echo_duration`
- `echo_color`
- `echo_cooldown`
- `charged_echo_range`
- `charged_echo_duration`
- `charge_time`

Sugestões já comentadas no código:

- **Fase 2:** alcance 320, duração 2,1 s, branco azulado/ciano bem claro.
- **Fase 3:** alcance 410, duração 2,8 s, dourado pálido e recarga menor.

## Som procedural

O arquivo `scripts/procedural_audio.gd` gera os sons em memória:

- clique do Theo, fraco ou forte;
- retorno de **pedra**: “TAC” seco;
- retorno de **madeira**: batida oca;
- retorno de **terra**: baque abafado;
- retorno de **folhas**: chiado curto;
- retorno de **metal**: ressonância fina, já preparado para fases futuras;
- passos, bengala, pulo e pouso;
- vento, ar úmido e gotas em loop;
- chamada distante do irmão, sintetizada por formantes e reverberação.

O sistema lança raios em várias direções. Obstáculo perto devolve som rápido e agudo; obstáculo longe devolve som atrasado e grave. Buraco e vazio não devolvem eco: fica o silêncio.

## Visual e animações

Tudo é desenhado por código, mas não é só contorno:

- Theo com cabelo, olhos fechados, casaco, cachecol ao vento, braços, pernas, bengala, respiração, corrida, pulo, queda, pouso com squash e pose de carga do eco;
- plataformas com corpo, chanfro iluminado, sombra projetada, estratos, rachaduras, pedras, tábuas, raízes, grama balançando e poeira revelada;
- fundo em camadas com colinas, árvores, folhas, arcos de ruína e colunas quebradas;
- primeiro plano com cipós e mato perto da câmera;
- vinheta suave, barras de cinema na introdução/final e câmera com inércia;
- anéis de sonar com partículas, arcos interrompidos e reverberações visuais.

## Estrutura do projeto

```text
ECO/
├── project.godot
├── icon.svg
├── scenes/
│   └── level_1.tscn
├── scripts/
│   ├── player.gd            # Theo: movimento e animação procedural
│   ├── echo_system.gd       # pulso, carga, cooldown, raios e retornos
│   ├── echo_surface.gd      # plataformas reveladas pelo eco
│   ├── echo_backdrop.gd     # fundo/primeiro plano em profundidade
│   ├── echo_reveal.gd       # cálculo compartilhado de revelação
│   ├── brother_point.gd     # ponto final e silhueta do irmão
│   ├── procedural_audio.gd  # todos os sons gerados por código
│   ├── level_1.gd           # câmera, HUD, checkpoints e sequência final
│   └── vignette.gd          # vinheta desenhada por código
├── docs/
│   └── design_e_revisao.md
└── tests/
    └── smoke_test.gd
```

## Três formas de deixar a Fase 2 mais difícil

1. **Eco que mente um pouco:** superfícies molhadas ou metálicas devolvem um segundo contorno deslocado, obrigando o jogador a confirmar com um eco curto antes de pular.
2. **Vento e chuva:** rajadas apagam o eco mais rápido em áreas abertas e empurram Theo durante saltos longos; lugares abrigados viram pontos de respiro.
3. **Chamadas falsas:** outros sons distantes imitam o irmão por um instante. O jogador precisa comparar direção, timbre e atraso do retorno para escolher o caminho certo.

Outras ideias rápidas: plataformas que só existem enquanto o eco está aceso, morcegos que roubam parte do pulso, sinos que revelam uma área inteira mas atraem perigo e trechos em que Theo precisa andar devagar para não fazer barulho.

## Teste de desenvolvimento

O teste não roda no F5 normal. Para executá-lo pelo terminal:

```bash
godot --headless --path . --script res://tests/smoke_test.gd
```

Ele confere carregamento da cena, chão, movimento, pulo, eco, áudios procedurais, checkpoints e sequência final.

## Observação honesta sobre a voz

A chamada “Theo!” é sintetizada por código, sem gravação externa. Ela funciona como uma voz distante e lembrada, com duas sílabas, respiração e reverberação. Se depois você quiser uma voz humana gravada, basta trocar esse som no `procedural_audio.gd` ou tocar um arquivo próprio na sequência final em `level_1.gd`.
