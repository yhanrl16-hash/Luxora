# Luxora

Quebra-cabeça vertical para Godot 4. Testado com Godot 4.8 em modo sem janela. Importe project.godot e pressione F5. Não exige plugins.

Acenda todos os cristais ao mesmo tempo. Selecione uma peça e toque em um ponto livre ou arraste a peça da bandeja. Para mover, arraste o centro. Para girar um espelho ou divisor, selecione-o e arraste a barra Girar acima do tabuleiro ou o anel dourado em volta dele. O ângulo acompanha o gesto, sem encaixe. Afaste o dedo do centro durante o giro para aumentar a precisão. Solte sobre a bandeja para retirar a peça. O jogo responde diretamente ao toque no Android e ao mouse no computador.

A fonte emite luz branca. Apenas o prisma separa a luz branca em sete cores. Cada saída forma um leque estreito de aproximadamente 4,1° entre o vermelho e o violeta. Uma cor que atravessa outro prisma mantém sua identidade nas duas saídas.

Para concluir a fase, direcione a cor de cada cristal até o pequeno círculo central. Luz branca, outras cores e contatos apenas na borda não contam. Os cristais precisam ficar acesos simultaneamente. O jogo só confirma a vitória quando você solta a peça.

* Espelho azul reflete o feixe.
* Divisor lilás reflete uma cópia enquanto outra segue em frente.
* Prisma rosa produz duas saídas a 45 graus e dispensa rotação.
* O círculo dourado da dica mostra uma peça na posição sugerida. Se já houver uma peça ali, confira a orientação.

As setas superiores revisitam fases liberadas. O progresso fica em user://luz.cfg. Reiniciar limpa só a fase atual.

## Testes

Execute na pasta do projeto e confira o resultado.

    godot --headless -s test.gd
    godot --headless -s play_test.gd

optics.gd define mapas, estoque e trajetórias. main.gd desenha a interface, gerencia controles e salva o progresso. Cada mapa contém título, origem, cristais, paredes e uma solução possível. Apenas os mapas e as soluções de referência usam a codificação 10 × coluna + linha, com índices iniciando em zero.

## Portais violetas

As fases 13 a 18 introduzem portais em pares. O feixe entra por qualquer um deles e sai pelo outro na mesma direção, inclusive na diagonal. As duas casas ficam reservadas. O progresso das fases anteriores é mantido.

O círculo vermelho indica posição inválida. Soltar a peça ali cancela o movimento. A dica distingue colocar, mover, girar e devolver peças. Para criar uma fase com portais, acrescente ao mapa os portais no sexto campo, por exemplo `[13,55]`. Use uma lista vazia nas demais fases. O sétimo campo indica as cores exigidas de 0 a 6 (vermelho, laranja, amarelo, verde, ciano, azul e violeta). O oitavo indica os deslocamentos em pixels dos centros dos cristais.

## Lentes e obstáculos · 1.6

A bandeja mantém **Espelho**, **Divisor** e **Prisma** nas três primeiras posições. Nas fases 19 a 24 e 28, as lentes previstas na fase aparecem à direita, cada uma com seu estoque. Na fase 24, o menisco negativo e a biconvexa aparecem juntos. Arraste a lente ou selecione e toque no tabuleiro. Use o anel ou a barra Girar para ajustar a orientação. Arraste a peça de volta à bandeja para devolvê-la.

As fases 19 a 24 exploram as lentes. A biconvexa, a plano-convexa e o menisco positivo convergem raios paralelos. A bicôncava, a plano-côncava e o menisco negativo os afastam. Para desviar o raio central, mova o centro da lente um pouco para o lado. As linhas brancas finas ajudam a enxergar o foco e só servem como guia.

O cálculo usa uma aproximação de lente delgada com distâncias focais de ±120, ±175 e ±235 pixels. A luz mantém a cor ao atravessar o vidro.

Nas fases 25 a 28, a faixa opaca bloqueia a luz. As marcas douradas delimitam as fendas abertas. Nas fendas coloridas só passa a cor indicada. Passe a luz branca por um prisma antes do filtro. As fendas usam óptica geométrica, sem simulação de difração ou interferência.

## Direção da luz · 1.7

A fonte pode ficar em qualquer uma das quatro bordas. Uma seta dourada no sol indica o sentido inicial. A posição e a direção são fixas em cada fase e permanecem iguais ao reiniciar. O último campo dos mapas define a direção do feixe e das linhas auxiliares das lentes.
