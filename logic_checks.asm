; Lógica de comprobaciones del juego (Conecta 4)
; Constantes y configuración:
ULTIMA_FICHA_COLUMNA EQU $C001 ; Byte (0-6) con la columna de la última ficha jugada
ULTIMA_FICHA_FILA EQU $C002    ; Byte (0-5) con la fila de la última ficha jugada
TABLERO_ANCHO EQU 7
TABLERO_ALTO EQU 6
ESTADO_TABLERO EQU $D000      ; dirección base en memoria donde se almacena el tablero (fila-major)
; Nota: se espera que otras rutinas escriban la columna/fila en las direcciones ULTIMA_FICHA_* antes de llamar

; LC_COMPROBAR_RESULTADO
; RECIBE: Nada (asume que la última jugada ha actualizado las variables de estado)
; DEVUELVE:
;   A = 0 si hay un ganador.
;   A = 32 si el tablero está lleno (empate).
;   A = 128 si el juego debe continuar (no hay ganador ni empate).
; USO: Determina el estado actual del juego (ganador, empate o continuar) después de una jugada.
; NOTAS: Llama a LC_COMPROBAR_VICTORIA_JUGADOR y LC_COMPROBAR_TABLERO_LLENO.
LC_COMPROBAR_RESULTADO:
    CALL LC_COMPROBAR_VICTORIA_JUGADOR
    CP 0: RET Z ; RET SI ALGUIEN GANÓ, A = 0
    CALL LC_COMPROBAR_TABLERO_LLENO
    CP 32: RET Z ; RET SI NADIE GANÓ Y SE LLENÓ EL TABLERO, A = 32
    LD A, 128: OR A ; OR A PARA MODIFICAR LOS FLAGS
    RET ; RET SI NADIE GANÓ Y NO SE LLENÓ EL TABLERO, A = 128

; LC_COMPROBAR_TABLERO_LLENO
; RECIBE: Nada (examina el contenido de TABLERO_ACTUAL)
; DEVUELVE:
;   A = 0 si encuentra un hueco vacío (no hay empate).
;   A = 32 si el tablero está completamente lleno (empate).
; USO: Verifica si todas las columnas del tablero tienen al menos una ficha,
;      indicando si el juego ha terminado en un empate por tablero lleno.
; NOTAS: Recorre la primera fila lógica de cada columna para determinar si hay espacio.
LC_COMPROBAR_TABLERO_LLENO:
    LD IX, TABLERO_ACTUAL
    LD B, 7 ; Contador de las 7 columnas
    LD DE, COLUMN_BOARD_SIZE   ; Desplazamiento de 6 en 6 para ir al siguiente slot de la columna
CTL_BUCLE:
    LD A, (IX)  ; Carga en A el valor de la celda actual que apunta IX
    OR A    ; Verifica si hay un hueco vacio
    RET Z ; RET SIN EMPATE, A = 0, hay hueco
    ADD IX, DE  ; Salta a la siguiente posicion para comprobar ( IX + 6, siguiente fila)
    DJNZ CTL_BUCLE
    LD A, 32 ; No encontro huecos
    RET ; RET CON EMPATE, A = 32
   
; LC_COMPROBAR_VICTORIA_JUGADOR
; RECIBE: Nada (asume que la última jugada ha sido registrada en las variables de estado)
; DEVUELVE:
;   A = 0 si se detecta una victoria.
;   A = 1 si no se detecta victoria (el juego debe continuar o es empate).
; USO: Revisa el tablero en todas las direcciones posibles (horizontal, vertical, diagonales)
;      a partir de la última ficha colocada para determinar si hay 4 en raya.
; NOTAS: Llama a LC_COMPROBAR_4_EN_RAYA_HORIZONTAL, LC_COMPROBAR_4_EN_RAYA_VERTICAL,
;        y LC_COMPROBAR_4_EN_RAYA_DIAGONALES.
LC_COMPROBAR_VICTORIA_JUGADOR:
    ; Comprobamos Horizontal
    CALL LC_COMPROBAR_4_EN_RAYA_HORIZONTAL
    CP 4                         ; Comparamos el resultado con 4
    JR NC, VICTORIA_CONFIRMADA   ; Si A >= 4 (No Carry), saltamos a victoria

    ; Comprobamos Vertical
    CALL LC_COMPROBAR_4_EN_RAYA_VERTICAL
    CP 4
    JR NC, VICTORIA_CONFIRMADA

    ; Comprobamos Diagonales
    CALL LC_COMPROBAR_4_EN_RAYA_DIAGONALES
    CP 4
    JR NC, VICTORIA_CONFIRMADA

    ; SI LLEGAMOS AQUÍ, NADIE GANÓ
    LD A, 1      ; Cargamos 1 (Código de "Sigue jugando")
    OR A         ; Aseguramos que el flag Z se apague 
    RET          ; Volvemos

; VICTORIA_CONFIRMADA (subrutina de LC_COMPROBAR_VICTORIA_JUGADOR)
; RECIBE: Nada
; DEVUELVE:
;   A = 0
; USO: Registra al jugador actual como ganador y prepara el valor de retorno para indicar victoria.
; NOTAS: Llama a HAY_GANADOR para almacenar el color del jugador.
VICTORIA_CONFIRMADA:
    CALL HAY_GANADOR  ; Guarda el ganador y pone A=0
    RET               ; Devuelve A=0 (Victoria)

; Guarda en la variable ganador el color del jugador actual
; HAY_GANADOR
; RECIBE: Nada (lee de COLOR_JUGADOR_ACTUAL)
; DEVUELVE:
;   A = 0
; USO: Almacena el color del jugador actual en la variable GANADOR.
; NOTAS: Resetea el registro A a 0 antes de retornar.
HAY_GANADOR:
    LD A, (COLOR_JUGADOR_ACTUAL)
    LD (GANADOR), A
    XOR A
    RET ; RET CON GANADOR, A = 0

; ############################################################################
; ############### COMPROBAR 4 EN RAYA EN DISTINTAS DIRECCIONES ###############
; ############################################################################

; LC_COMPROBAR_4_EN_RAYA_HORIZONTAL
; RECIBE: Nada (asume que U_CALC_TABLERO_POS ha sido llamado con la última ficha)
; DEVUELVE:
;   A: Número de fichas consecutivas encontradas horizontalmente (incluyendo la última ficha).
; USO: Verifica si hay 4 o más fichas consecutivas del mismo color en horizontal.
; NOTAS: Utiliza LEFT_COUNTER y RIGHT_COUNTER para almacenar los conteos.
;        Llama a U_CALC_TABLERO_POS para la posición inicial y CONTAR_TOTALES.
LC_COMPROBAR_4_EN_RAYA_HORIZONTAL:
    PUSH HL
    LD IX, TABLERO_ACTUAL
    CALL U_CALC_TABLERO_POS ; Calcula la direccion de memoria exacta de la ultima ficha puesta en IX
    LD DE, $FFF9 ; -7 en complemento a 2 para desplazarse por columnas hacia la izquierda en IX
    LD C, 0   
; CONTAR_IZQUIERDA (subrutina de LC_COMPROBAR_4_EN_RAYA_HORIZONTAL y otras diagonales)
; RECIBE:
;   IX: Puntero a la posición actual en el tablero.
;   JUGADOR_ACTUAL: Color del jugador actual.
; DEVUELVE: Nada (actualiza LEFT_COUNTER)
; USO: Cuenta el número de fichas consecutivas del jugador actual a la izquierda (o diagonalmente)
;      de la posición inicial.
CONTAR_IZQUIERDA:
    LD A, (JUGADOR_ACTUAL) ; Se guarda el color del jugador actual
    LD B, A ; Se guarda en B
    ADD IX, DE ; Desplazamos IX una columna a la izquierda
    LD A, (IX) ; Guardamos el contenido de IX en A
    CP B ; Comparamos con B
    CALL Z, INC_CNT_IZQ ; Si son iguales, debemos incrementar el contador de consecutivos que hay hacia la 'izquierda' de la ficha
    JR Z, CONTAR_IZQUIERDA ; Si fueron iguales, podemos continuar contando más fichas en esta dirección

    POP HL
    CALL U_CALC_TABLERO_POS ; Volvemos al IX de la ficha que fue soltada en este turno
    LD DE, COLUMN_BOARD_SIZE ; Cargamos 7 en DE
; CONTAR_IZQUIERDA (subrutina de LC_COMPROBAR_4_EN_RAYA_HORIZONTAL y otras diagonales)
; RECIBE:
;   IX: Puntero a la posición actual en el tablero.
;   JUGADOR_ACTUAL: Color del jugador actual.
; DEVUELVE: Nada (actualiza LEFT_COUNTER)
; USO: Cuenta el número de fichas consecutivas del jugador actual a la izquierda (o diagonalmente)
;      de la posición inicial.
; CONTAR_DERECHA (subrutina de LC_COMPROBAR_4_EN_RAYA_HORIZONTAL y otras diagonales)
; RECIBE:
;   IX: Puntero a la posición actual en el tablero.
;   JUGADOR_ACTUAL: Color del jugador actual.
; DEVUELVE: Nada (actualiza RIGHT_COUNTER)
; USO: Cuenta el número de fichas consecutivas del jugador actual a la derecha (o diagonalmente)
;      de la posición inicial.
CONTAR_DERECHA: ; Mismo concepto que CONTAR_IZQUIERDA, pero desplaza en columnas hacia la derecha en vez de la izquierda
    LD A, (JUGADOR_ACTUAL) 
    LD B, A 
    ADD IX, DE
    LD A, (IX)
    CP B 
    CALL Z, INC_CNT_DER
    JR Z, CONTAR_DERECHA
    CALL CONTAR_TOTALES ; Cuenta el total de consecutivos a la izquierda y derecha de la ficha soltada.
    RET

; LC_COMPROBAR_4_EN_RAYA_VERTICAL
; RECIBE: Nada (asume que U_CALC_TABLERO_POS ha sido llamado con la última ficha)
; DEVUELVE:
;   A: Número de fichas consecutivas encontradas verticalmente (incluyendo la última ficha).
; USO: Verifica si hay 4 o más fichas consecutivas del mismo color en vertical.
; NOTAS: Utiliza LEFT_COUNTER y RIGHT_COUNTER para almacenar los conteos.
;        Llama a U_CALC_TABLERO_POS para la posición inicial y CONTAR_TOTALES.
LC_COMPROBAR_4_EN_RAYA_VERTICAL: ; Mismo concepto que comprobación en horizontal, pero puede hacer DEC IX e INC IX directamente
    PUSH HL
    LD IX, TABLERO_ACTUAL
    CALL U_CALC_TABLERO_POS
    LD C, 0   
; CONTAR_ARRIBA (subrutina de LC_COMPROBAR_4_EN_RAYA_VERTICAL)
; RECIBE:
;   IX: Puntero a la posición actual en el tablero.
;   JUGADOR_ACTUAL: Color del jugador actual.
; DEVUELVE: Nada (actualiza LEFT_COUNTER)
; USO: Cuenta el número de fichas consecutivas del jugador actual hacia arriba.
CONTAR_ARRIBA:
    LD A, (JUGADOR_ACTUAL)
    LD B, A
    DEC IX
    LD A, (IX) 
    CP B
    CALL Z, INC_CNT_IZQ
    JR Z, CONTAR_ARRIBA

    POP HL
    CALL U_CALC_TABLERO_POS
; CONTAR_ABAJO (subrutina de LC_COMPROBAR_4_EN_RAYA_VERTICAL)
; RECIBE:
;   IX: Puntero a la posición actual en el tablero.
;   JUGADOR_ACTUAL: Color del jugador actual.
; DEVUELVE: Nada (actualiza RIGHT_COUNTER)
; USO: Cuenta el número de fichas consecutivas del jugador actual hacia abajo.
CONTAR_ABAJO:
    LD A, (JUGADOR_ACTUAL)
    LD B, A
    INC IX
    LD A, (IX)
    CP B
    CALL Z, INC_CNT_DER
    JR Z, CONTAR_ABAJO
    CALL CONTAR_TOTALES
    RET

; LC_COMPROBAR_4_EN_RAYA_DIAGONALES
; RECIBE: Nada (asume que U_CALC_TABLERO_POS ha sido llamado con la última ficha)
; DEVUELVE:
;   A: Número de fichas consecutivas encontradas diagonalmente (incluyendo la última ficha).
; USO: Verifica si hay 4 o más fichas consecutivas del mismo color en ambas direcciones diagonales.
; NOTAS: Utiliza LEFT_COUNTER y RIGHT_COUNTER para almacenar los conteos para cada diagonal.
;        Llama a U_CALC_TABLERO_POS para la posición inicial y CONTAR_TOTALES.
LC_COMPROBAR_4_EN_RAYA_DIAGONALES:
    LD IX, TABLERO_ACTUAL
    CALL U_CALC_TABLERO_POS
    ;LD C, 0   
    PUSH HL
; CONTAR_UPPER_LEFT (subrutina de LC_COMPROBAR_4_EN_RAYA_DIAGONALES)
; RECIBE:
;   H: Fila actual de la ficha
;   L: Columna actual de la ficha
;   JUGADOR_ACTUAL: Color del jugador actual.
; DEVUELVE: Nada (actualiza INC_CNT_IZQ)
; USO: Cuenta el número de fichas consecutivas del jugador actual en la dirección diagonal superior izquierda.
CONTAR_UPPER_LEFT:
    LD A, H
    OR A
    JR Z, FIN_UPPER_LEFT
    LD A, L
    OR A            ; CP 0
    JR Z, FIN_UPPER_LEFT

    DEC H: DEC L ; Movemos IX a la posición diagonal superior izquierda
    CALL U_CALC_TABLERO_POS ; Aqui B se corrompe con el numero de columna
    ; DESPLAZAMIENTO DE IX
    LD A, (JUGADOR_ACTUAL)  ; Se vuelve a leer quien esta jugando
    LD B, A ; Se restaura el valor correcto de B
    LD A, (IX)
    CP B    ; Ahora si se comparan los colores
    JR NZ, FIN_UPPER_LEFT
    CALL INC_CNT_IZQ
    JR CONTAR_UPPER_LEFT
FIN_UPPER_LEFT:
    POP HL
    PUSH HL
; CONTAR_LOWER_RIGHT (subrutina de LC_COMPROBAR_4_EN_RAYA_DIAGONALES)
; RECIBE:
;   H: Fila actual de la ficha
;   L: Columna actual de la ficha
;   JUGADOR_ACTUAL: Color del jugador actual.
; DEVUELVE: Nada (actualiza INC_CNT_DER)
; USO: Cuenta el número de fichas consecutivas del jugador actual en la dirección diagonal inferior derecha.
CONTAR_LOWER_RIGHT:
    LD A, H
    CP 5
    JR Z, FIN_LOWER_RIGHT
    LD A, L
    CP 6
    JR Z, FIN_LOWER_RIGHT

    INC H: INC L ; Movemos IX a la posición diagonal inferior derecha
    CALL U_CALC_TABLERO_POS
    ; DESPLAZAMIENTO DE IX
    LD A, (JUGADOR_ACTUAL)
    LD B, A    
    LD A, (IX)
    CP B
    JR NZ, FIN_LOWER_RIGHT
    CALL Z, INC_CNT_DER
    JR CONTAR_LOWER_RIGHT
FIN_LOWER_RIGHT:
    POP HL
    CALL CONTAR_TOTALES ; Contamos totales en esa diagonal Superior Izquierda + Inferior Derecha
    RET NZ ; RET aquí si ya se consiguió que los totales superaran 3.
    PUSH HL
; CONTAR_UPPER_RIGHT (subrutina de LC_COMPROBAR_4_EN_RAYA_DIAGONALES)
; RECIBE:
;   H: Fila actual de la ficha
;   L: Columna actual de la ficha
;   JUGADOR_ACTUAL: Color del jugador actual.
; DEVUELVE: Nada (actualiza INC_CNT_DER)
; USO: Cuenta el número de fichas consecutivas del jugador actual en la dirección diagonal superior derecha.
CONTAR_UPPER_RIGHT:
    ; Si Fila (H) = 0 o Columna (L) = 6, no podemos subir a la derecha
    LD A, H
    OR A
    JR Z, FIN_UPPER_RIGHT
    LD A, L
    CP 6
    JR Z, FIN_UPPER_RIGHT

    DEC H: INC L
    CALL U_CALC_TABLERO_POS
    ; MOVIMIENTO
    LD A, (JUGADOR_ACTUAL)
    LD B, A
    ; COMPROBACIÓN
    LD A, (IX)
    CP B 
    JR NZ, FIN_UPPER_RIGHT
    
    CALL INC_CNT_DER ; Usamos el contador "derecho" para una mitad de esta diagonal
    JR CONTAR_UPPER_RIGHT
FIN_UPPER_RIGHT:

    POP HL ; Recuperamos origen
    PUSH HL ; Guardamos para la ultima dirección

; CONTAR_LOWER_LEFT (subrutina de LC_COMPROBAR_4_EN_RAYA_DIAGONALES)
; RECIBE:
;   H: Fila actual de la ficha
;   L: Columna actual de la ficha
;   JUGADOR_ACTUAL: Color del jugador actual.
; DEVUELVE: Nada (actualiza INC_CNT_IZQ)
; USO: Cuenta el número de fichas consecutivas del jugador actual en la dirección diagonal inferior izquierda.
CONTAR_LOWER_LEFT:
    ; Si Fila (H) = 5 o Columna (L) = 0, no podemos bajar a la izquierda
    LD A, H
    CP 5
    JR Z, FIN_LOWER_LEFT
    LD A, L
    OR A
    JR Z, FIN_LOWER_LEFT

    INC H: DEC L
    CALL U_CALC_TABLERO_POS
    ; MOVIMIENTO
    LD A, (JUGADOR_ACTUAL)
    LD B, A
    ; COMPROBACIÓN
    LD A, (IX)
    CP B 
    JR NZ, FIN_LOWER_LEFT
    
    CALL INC_CNT_IZQ ; Usamos el contador "izquierdo" para la otra mitad
    JR CONTAR_LOWER_LEFT
FIN_LOWER_LEFT:
    
    POP HL 
    CALL CONTAR_TOTALES
    RET

; CONTAR_TOTALES
; RECIBE: Nada (lee de LEFT_COUNTER y RIGHT_COUNTER)
; DEVUELVE:
;   A: El número total de fichas consecutivas (izquierda + derecha + 1 para la ficha actual).
;      Si el total es >= 4, el Carry Flag se resetea (NC). Si es < 4, el Carry Flag se activa (C).
; USO: Calcula el número total de fichas consecutivas en una línea (horizontal, vertical o diagonal).
; NOTAS: Resetea LEFT_COUNTER y RIGHT_COUNTER si el total es menor que 4.
CONTAR_TOTALES:
    LD A, (LEFT_COUNTER) ; Guardamos el contador lateral 1
    LD C, A ; Lo guardamos en C
    LD A, (RIGHT_COUNTER) ; Guardamos el contador lateral 2 
    ADD A, C ; Le agregamos C - A = Left_Counter + Right_Counter
    INC A ; A = Left_Counter + Right_Counter + 1
    ; Ficha soltada + consecutivas a un lado + consecutivas al opuesto
    CP 4 ; Comparamos con 4
    JR NC, SALIDA_CONTAR_TOTALES ; Si fue 4 o más, el flag carry estará en 0 = NC
    LD A, 0 ; Guardar A = 0
    LD (LEFT_COUNTER), A ; Reiniciamos los contadores
    LD (RIGHT_COUNTER), A
SALIDA_CONTAR_TOTALES:
    OR A ; No modifica A pero activa flags según el caso
    RET ; RET CON EL VALOR DE GANADOR (A != 0) o NO

; INC_CNT_IZQ
; RECIBE: Nada
; DEVUELVE: Nada (incrementa LEFT_COUNTER)
; USO: Incrementa el contador de fichas consecutivas hacia la izquierda (o en una dirección).
; NOTAS: Guarda y restaura el registro AF.
INC_CNT_IZQ:
    PUSH AF
    LD A, (LEFT_COUNTER)
    INC A ; Incrementa el contador por 1
    LD (LEFT_COUNTER), A ; Guarda el nuevo valor en la variable
    POP AF
    RET

; INC_CNT_DER
; RECIBE: Nada
; DEVUELVE: Nada (incrementa RIGHT_COUNTER)
; USO: Incrementa el contador de fichas consecutivas hacia la derecha (o en una dirección).
; NOTAS: Guarda y restaura el registro AF.
INC_CNT_DER:
    PUSH AF
    LD A, (RIGHT_COUNTER)
    INC A ; Incrementa el contador por 1
    LD (RIGHT_COUNTER), A ; Guarda el nuevo valor en la variable
    POP AF
    RET


; LC_SLOT_POINTER
; RECIBE:
;   H: Número de fila del tablero (0-5).
;   L: Número de columna del tablero (0-6).
; DEVUELVE:
;   HL: Dirección de videoram correspondiente a la celda (fila, columna) del tablero.
; USO: Convierte las coordenadas lógicas de fila y columna del tablero en una dirección
;      física en la memoria de video (VRAM) del ZX Spectrum para dibujar o leer atributos.
; NOTAS: El cálculo es específico para la organización de la VRAM del ZX Spectrum.
;        Guarda y restaura el registro AF.
LC_SLOT_POINTER:

    PUSH AF
    LD A, L
    ADD L: ADD L: ADD 5
    LD L, A
    LD A, H ; 0 0 0 H4 H3 H2 H1 H0
    ADD H: ADD H: ADD 2
    LD H, A
    SLA A: SLA A: SLA A: SLA A: SLA A ; H2 H1 H0 0 0 0 0 0
    OR L ; H2 H1 H0 L4 L3 L2 L1 L0
    LD L, A
    LD A, H ; 0 0 0 H4 H3 H2 H1 H0
    SRA A: SRA A: SRA A; 0 0 0 0 0 0 H4 H3 
    OR $58 ; 0 1 0 1 1 0 H4 H3
    LD H, A
    ; HL = 0 1 0 1 1 0 H4 H3 H2 H1 H0 L4 L3 L2 L1 L0
    POP AF
    RET 

; LC_VALIDPLAY
; RECIBE:
;   D: Carácter de la tecla pulsada ('Q', 'W', 'E', 'I', 'O', 'P').
;   HL: Contiene la fila y columna actual de la ficha (H=fila, L=columna).
; DEVUELVE:
;   A = 1 si la jugada no es válida.
;   A = 2 si la jugada es válida.
; USO: Comprueba si la acción de movimiento o colocación de ficha solicitada por el jugador es válida
;      según las reglas del juego y el estado actual del tablero.
; NOTAS: Se ha eliminado la comprobación de la tecla 'F' tras la refactorización.
LC_VALIDPLAY:
    LD A, D
    CP 'Q': JR Z, VALIDLEFT
    CP 'I': JR Z, VALIDLEFT
    CP 'W': JR Z, VALIDRIGHT
    CP 'O': JR Z, VALIDRIGHT
    CP 'E': JR Z, VALIDENTER
    CP 'P': JR Z, VALIDENTER
    CP 'F': JR Z, VALID ; F = Fin de la partida, siempre es válido

; Comprueba si fue una pulsación váida para mover la ficha a la izquierda
; VALIDLEFT (subrutina de LC_VALIDPLAY)
; RECIBE:
;   HL: Fila y columna actual de la ficha.
; DEVUELVE:
;   Carry Flag (C): Set si la jugada a la izquierda es válida, Reset si no.
; USO: Verifica si la ficha puede moverse una posición a la izquierda.
; NOTAS: Comprueba si la posición más a la izquierda del tablero está ocupada.
VALIDLEFT:
    PUSH HL
    LD HL, $00
    CALL LC_SLOT_POINTER
    LD A, (HL)
    POP HL
    CP BLINK ; si el atributo de color en HL es menor que blink (que lo será si no está sobre la posición más izquierda del tablero)
    JR C, VALID ; se hará una activación del flag C, por lo que será válida la pulsación
    ; Marco en rojo si la jugada no es válida
    PUSH AF
    LD A, COLOR_ROJO
    OUT ($FE), A
    CALL U_ESPERAR
    LD A, 0
    OUT ($FE), A
    POP AF
    JR NONVALID

; Comprueba si fue una pulsación válida para mover la ficha a la derecha
; VALIDRIGHT (subrutina de LC_VALIDPLAY)
; RECIBE:
;   HL: Fila y columna actual de la ficha.
; DEVUELVE:
;   Carry Flag (C): Set si la jugada a la derecha es válida, Reset si no.
; USO: Verifica si la ficha puede moverse una posición a la derecha.
; NOTAS: Comprueba si la posición más a la derecha del tablero está ocupada.
VALIDRIGHT:
    PUSH HL
    LD HL, $06 ; mismo concepto que validleft, pero la comparación se hace con el contenido de la fila 0, columna 6 en vez de la 0,0
    CALL LC_SLOT_POINTER
    LD A, (HL)
    POP HL
    CP BLINK
    JR C, VALID
    ; Marco en rojo si la jugada no es válida
    PUSH AF
    LD A, COLOR_ROJO
    OUT ($FE), A
    CALL U_ESPERAR
    LD A, 0
    OUT ($FE), A
    POP AF
    JR NONVALID
; VALIDENTER (subrutina de LC_VALIDPLAY)
; RECIBE:
;   DE: Registros guardados en el stack.
;   HL: Fila y columna actual de la ficha.
; DEVUELVE:
;   A = 1 si la columna está llena (no válida).
;   A = 2 si la columna tiene espacio (válida).
; USO: Verifica si hay espacio en la columna actual para soltar una ficha.
; NOTAS: Utiliza U_CALC_TABLERO_POS para comprobar el estado de la celda.
;        Parpadea el marco en rojo si la columna está llena.
VALIDENTER: ; mismo concepto que validleft y right, pero la comparación se hace con la ficha inmediatamente inferior
    PUSH DE: PUSH HL
    CALL U_CALC_TABLERO_POS
    LD A, (IX)
    POP HL: POP DE
    CP 0: JR Z, VALID ; si aquí no saltó a valid, lee directamente la siguiente instrucción,
                      ; que serán las correspondientes a NONVALID
    ; Marco en rojo si la columna esta llena 
    PUSH AF
    LD A, COLOR_ROJO
    OUT ($FE), A
    CALL U_ESPERAR
    LD A, 0
    OUT ($FE), A
    POP AF

; NONVALID (subrutina de LC_VALIDPLAY)
; RECIBE: Nada
; DEVUELVE:
;   A = 1
; USO: Establece el valor de retorno para indicar que una jugada no es válida.
NONVALID:
    LD A, 1
    RET
; VALID (subrutina de LC_VALIDPLAY)
; RECIBE: Nada
; DEVUELVE:
;   A = 2
; USO: Establece el valor de retorno para indicar que una jugada es válida.
VALID:
    LD A, 2
    RET


