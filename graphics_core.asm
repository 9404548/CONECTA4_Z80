; GC_COLOR_JUGADOR_ACTUAL
; RECIBE:
;   JUGADOR_ACTUAL: Contiene el número del jugador actual (1 o 2).
;   COLOR_JUGADOR_ACTUAL: Contiene el color del jugador actual.
; DEVUELVE: Nada
; USO: Muestra la ficha del jugador actual en la parte superior del tablero.
;      La ficha parpadea para indicar que es el turno de ese jugador.
; NOTAS: Internamente llama a SET_HL_J2 para posicionar la ficha del jugador 2.
;        Llama a GC_COLOR_CIRCLE para dibujar la ficha.
GC_COLOR_JUGADOR_ACTUAL:
    LD A, (JUGADOR_ACTUAL)
    LD HL, $00
    CP 2: CALL Z, SET_HL_J2
    LD A, (COLOR_JUGADOR_ACTUAL)
    ADD BLINK
    CALL GC_COLOR_CIRCLE
    RET
; SET_HL_J2 (subrutina de GC_COLOR_JUGADOR_ACTUAL)
; RECIBE: Nada
; DEVUELVE:
;   HL: Contiene el valor $06.
; USO: Establece la columna inicial (6) para el jugador 2.
; NOTAS: Es una subrutina interna de GC_COLOR_JUGADOR_ACTUAL.
SET_HL_J2:
    LD HL, $06
    RET

; GC_COLOR_CIRCLE
; RECIBE:
;   H: Fila del tablero (0-5)
;   L: Columna del tablero (0-6)
;   A: Color de la ficha
; DEVUELVE: Nada
; USO: Dibuja un círculo del color especificado en la posición del tablero indicada por H y L.
; NOTAS: Guarda y restaura los registros HL, AF, BC, DE.
;        Llama a LC_SLOT_POINTER para convertir las coordenadas del tablero a una dirección de memoria.
GC_COLOR_CIRCLE:
    PUSH HL: PUSH AF: PUSH BC: PUSH DE
    CALL LC_SLOT_POINTER ; HL = DIRECCION DE VIDEORAM DEL PAR FILA COLUMNA
    LD BC, $1E
    LD D, A
    LD A, %01111000: AND (HL): ADD A, D
    LD (HL), A: INC HL: LD (HL), A: INC HL: LD (HL), A: ADD HL, BC
    LD (HL), A: INC HL: LD (HL), A: INC HL: LD (HL), A: ADD HL, BC
    LD (HL), A: INC HL: LD (HL), A: INC HL: LD (HL), A: ADD HL, BC ; EL CIRCULO HA SIDO COLOREADO POR COMPLETO
    POP DE: POP BC: POP AF: POP HL

    RET

; GC_LEFT
; RECIBE:
;   H: Fila actual de la ficha
;   L: Columna actual de la ficha
; DEVUELVE: Nada
; USO: Mueve la ficha del jugador actual una posición a la izquierda en la fila superior del tablero.
; NOTAS: Borra la ficha de la posición actual, decrementa la columna y la vuelve a dibujar.
;        Guarda y restaura el registro AF.
GC_LEFT:
    PUSH AF
    LD A, NEGRO
    CALL GC_COLOR_CIRCLE
    DEC L; HL VALE FILA,COLUMNA+1
    LD A, (COLOR_JUGADOR_ACTUAL)
    ADD BLINK
    CALL GC_COLOR_CIRCLE ; HL VALE FILA, COLUMNA + 1 AL FINALIZAR (RESPECTO A VALOR ORIGINAL)
    POP AF

    RET

; GC_RIGHT
; RECIBE:
;   H: Fila actual de la ficha
;   L: Columna actual de la ficha
; DEVUELVE: Nada
; USO: Mueve la ficha del jugador actual una posición a la derecha en la fila superior del tablero.
; NOTAS: Borra la ficha de la posición actual, incrementa la columna y la vuelve a dibujar.
;        Guarda y restaura el registro AF.
GC_RIGHT:
    PUSH AF
    LD A, NEGRO
    CALL GC_COLOR_CIRCLE
    INC L; HL VALE FILA,COLUMNA+1
    LD A, (COLOR_JUGADOR_ACTUAL)
    ADD BLINK
    CALL GC_COLOR_CIRCLE ; HL VALE FILA, COLUMNA + 1 AL FINALIZAR (RESPECTO A VALOR ORIGINAL)
    POP AF

    RET

; GC_ENTER
; RECIBE:
;   H: Fila inicial de la ficha
;   L: Columna actual de la ficha
; DEVUELVE: Nada
; USO: Simula la caída de una ficha en la columna seleccionada, actualizando la pantalla
;      y la memoria del tablero.
; NOTAS: Guarda y restaura los registros AF, BC, DE. Internamente llama a
;        SOLTAR_FICHA_BUCLE y FICHA_LANDED.
GC_ENTER:
    PUSH AF
    PUSH BC
    PUSH DE

; SOLTAR_FICHA_BUCLE (subrutina de GC_ENTER)
; RECIBE:
;   H: Fila actual de la ficha
;   L: Columna actual de la ficha
; DEVUELVE: Nada
; USO: Anima la caída de la ficha, borrando la ficha de su posición actual y
;      dibujándola en la fila inferior.
; NOTAS: Se repite hasta que la ficha encuentra una ficha existente o el fondo del tablero.
SOLTAR_FICHA_BUCLE:
    ; Borrar círculo actual
    LD A, NEGRO
    CALL GC_COLOR_CIRCLE
    ; Pintarlo una fila más abajo
    INC H
    LD A, (COLOR_JUGADOR_ACTUAL)
    CALL GC_COLOR_CIRCLE
    ; Esperar
    CALL U_ESPERAR

    ; Comprobar si se puede volver a pintar
    CALL U_CALC_TABLERO_POS      ; Devuelve IX en la posición (H,L) fila, columna actual.
    ; Comprobar si la posición de abajo está libre 
    LD A, (IX)
    OR A
    JR NZ, FICHA_LANDED ; Si no es cero, la posición está ocupada y se tiene que bajar la ficha
    JR SOLTAR_FICHA_BUCLE   ; Si es cero, se sigue bajando la ficha

; FICHA_LANDED (subrutina de GC_ENTER)
; RECIBE:
;   H: Fila final de la ficha
;   L: Columna final de la ficha
; DEVUELVE: Nada
; USO: Actualiza la memoria del tablero (TABLERO_ACTUAL) con la nueva posición de la ficha.
; NOTAS: Se llama cuando la ficha ha terminado de caer.
FICHA_LANDED:
    ; Calculate correct TABLERO_ACTUAL position and save piece
    DEC H
    CALL U_CALC_TABLERO_POS      ; IX apunta a la posición actual en memoria
    LD A, (JUGADOR_ACTUAL) ; 1 o 2, según el turno.
    LD (IX), A ; Guarda que ese espacio está ocupado por el jugador que ha tirado
    
    POP DE: POP BC :POP AF
    RET