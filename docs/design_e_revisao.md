# ECO — revisão de design da Fase 1

## Ideia central

O jogador não controla um personagem que enxerga no escuro. Ele compartilha a limitação de Theo: só conhece o mundo no instante em que o som volta. Por isso, a tela preta não é ausência de cenário; é a regra emocional do jogo.

## Decisões tomadas na revisão

### 1. Eco em toque e carga

Um toque em `ESPAÇO` emite o eco normal ao soltar a tecla. Segurar carrega um eco maior. Isso cria uma escolha constante:

- eco rápido para confirmar a borda;
- eco forte para planejar, pagando com recarga maior.

A pose de Theo muda durante a carga: ele levanta a cabeça, abre a boca e anéis se formam ao redor dele. O jogador entende a força sem precisar olhar só para a barra.

### 2. Revelação por varredura

A plataforma não acende inteira instantaneamente. A frente da onda atravessa o cenário e cada parte aparece quando é tocada. Isso vende a sensação de sonar e faz o jogador acompanhar o pulso com os olhos.

### 3. Silêncio como informação

O buraco não produz retorno. Em vez de apenas “não ver” o chão, o jogador ouve a ausência dele. Essa é a diferença entre um jogo escuro comum e um jogo sobre escuta.

### 4. Profundidade sem quebrar o preto

Quando o eco passa, aparecem camadas:

- colina distante;
- arcos e árvores;
- plataformas com sombra e volume;
- cipós em primeiro plano;
- poeira suspensa.

Quando o eco apaga, tudo volta ao preto. A profundidade existe como memória, não como cenário permanentemente visível.

### 5. Final sem vitória completa

Theo não encontra o irmão na Fase 1. Ele ouve uma resposta. A frase final mantém a busca aberta e transforma o eco em promessa: alguém está ouvindo do outro lado.

## Ritmo da fase

1. **Aprender:** plataforma próxima e eco automático fraco na introdução.
2. **Confiar:** ponte quebrada; o buraco precisa ser lido pela ausência de retorno.
3. **Precisão:** plataforma alta; o jogador precisa memorizar e saltar antes de apagar.
4. **Emoção:** pegadas, fita, silhueta e chamada distante.

## Progressão sugerida

| Fase | Alcance | Duração | Cor | Sensação |
|---|---:|---:|---|---|
| 1 | 250 | 1,5 s | branco | medo e descoberta |
| 2 | 320 | 2,1 s | branco azulado | confiança nascendo |
| 3 | 410 | 2,8 s | dourado pálido | memória e esperança |

A cor não deve virar apenas “upgrade”. Ela pode representar Theo reconhecendo lugares, pessoas e lembranças. O dourado da Fase 3 pode aparecer primeiro só em objetos do irmão.

## Cuidados para as próximas fases

- Não aumentar alcance e duração ao mesmo tempo em todos os trechos; às vezes o desafio deve mudar de natureza, não só de número.
- Manter o HUD mínimo. A barra de eco existe porque o jogador precisa saber quando pode ouvir de novo.
- Usar som como mecânica, não enfeite: direção, atraso, material e silêncio devem importar.
- Evitar sustos baratos. O medo do ECO vem de não saber onde pisar e de ouvir alguém que talvez não esteja lá.
