# Luxora

Quebra-cabeça vertical para Godot 4. Testado com Godot 4.8 em modo sem janela. Importe project.godot e pressione F5. Não exige plugins.

Acenda todos os cristais ao mesmo tempo. Selecione uma peça e toque numa casa livre ou arraste a peça da bandeja. Toque de novo para girar um espelho ou divisor. Arraste entre casas para mover ou devolva à bandeja para retirar. O toque usa a emulação de mouse do Godot.

* Espelho azul reflete o feixe.
* Divisor lilás reflete uma cópia enquanto outra segue em frente.
* Prisma rosa produz duas saídas a 45 graus e dispensa rotação.
* O círculo dourado da dica mostra uma peça na posição sugerida. Se já houver uma peça ali, confira a orientação.

As setas superiores revisitam fases liberadas. O progresso fica em user://luz.cfg. Reiniciar limpa só a fase atual.

## Testes

Execute na pasta do projeto e confira o resultado.

    godot --headless -s test.gd
    godot --headless -s play_test.gd

optics.gd define mapas, estoque e trajetórias. main.gd desenha a interface, gerencia controles e salva o progresso. Cada mapa contém título, origem, cristais, paredes e uma solução possível. As casas usam 10 × coluna + linha, com índices iniciando em zero.

## Portais violetas

As fases 13 a 18 introduzem portais em pares. O feixe entra por qualquer um deles e sai pelo outro na mesma direção, inclusive na diagonal. As duas casas ficam reservadas. Quem terminou as 12 fases originais começa na fase 13 com o mesmo arquivo de progresso.

Durante o arraste, o círculo azul indica uma casa livre. A dica distingue colocar, mover, girar e devolver peças. Para criar uma fase com portais, acrescente ao mapa um sexto campo com as duas casas, por exemplo `[13,55]`.
