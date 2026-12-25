# Luxora

Quebra-cabeça vertical para Godot 4. Testado com Godot 4.8 em modo sem janela. Importe project.godot e pressione F5. Não exige plugins.

Acenda todos os cristais ao mesmo tempo. Selecione uma peça e toque em um ponto livre ou arraste a peça da bandeja. Para mover, arraste o centro. Para girar um espelho ou divisor, selecione-o e arraste a barra Girar acima do tabuleiro ou o anel dourado em volta dele. O ângulo acompanha o gesto, sem encaixe. Afaste o dedo do centro durante o giro para aumentar a precisão. Solte sobre a bandeja para retirar a peça. O jogo responde diretamente ao toque no Android e ao mouse no computador.

Na versão 1.4, a fonte emite luz branca. Apenas o prisma separa a luz branca em sete cores. Cada saída forma um leque estreito de aproximadamente 4,1° entre o vermelho e o violeta. Uma cor que atravessa outro prisma mantém sua identidade nas duas saídas.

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

As fases 13 a 18 introduzem portais em pares. O feixe entra por qualquer um deles e sai pelo outro na mesma direção, inclusive na diagonal. As duas casas ficam reservadas. Quem terminou as 12 fases originais começa na fase 13 com o mesmo arquivo de progresso.

O círculo vermelho indica posição inválida. Soltar a peça ali cancela o movimento. A dica distingue colocar, mover, girar e devolver peças. Para criar uma fase com portais, acrescente ao mapa os portais no sexto campo, por exemplo `[13,55]`. Use uma lista vazia nas demais fases. O sétimo campo indica as cores exigidas de 0 a 6 (vermelho, laranja, amarelo, verde, ciano, azul e violeta). O oitavo indica os deslocamentos em pixels dos centros dos cristais.
