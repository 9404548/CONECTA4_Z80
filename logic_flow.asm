; logic_flow.asm - Rutinas de control de flujo principal del juego

; LF_INICIALIZACION
; RECIBE: Nada
; DEVUELVE: Nada
; USO: Inicializa el estado del juego para una nueva partida.
; NOTAS: Guarda y restaura el registro AF. Llama a LF_BOARD_RESET para limpiar el tablero.
LF_INICIALIZACION:
    PUSH AF
    LD A, (JUGADOR_ACTUAL)
    LD D, A
    POP AF
    CALL LF_BOARD_RESET
    RET

; LF_SWITCH_JUGADOR
; RECIBE: Nada (lee de JUGADOR_ACTUAL)
; DEVUELVE: Nada (actualiza JUGADOR_ACTUAL y COLOR_JUGADOR_ACTUAL)
; USO: Cambia el turno del jugador actual.
; NOTAS: Si el jugador actual es 1, cambia a 2, y viceversa.
LF_SWITCH_JUGADOR:
    LD A, (JUGADOR_ACTUAL)
    CP JUGADOR2
    JR Z, SET_P1         ; si era PLAYER2, pasa a PLAYER1
    CP JUGADOR1
    JR Z, SET_P2         ; si era PLAYER1, pasa a PLAYER2
SET_P1:
    PUSH AF
    LD A, JUGADOR1
    LD (JUGADOR_ACTUAL), A
    LD A, COLOR_JUGADOR1
    LD (COLOR_JUGADOR_ACTUAL), A
    POP AF
    JR SALIDA
SET_P2:
    PUSH AF
    LD A, JUGADOR2
    LD (JUGADOR_ACTUAL), A
    LD A, COLOR_JUGADOR2
    LD (COLOR_JUGADOR_ACTUAL), A
    POP AF
SALIDA:
    RET

; LF_BOARD_RESET
; RECIBE: Nada
; DEVUELVE: Nada
; USO: Resetea todas las variables de estado del tablero a sus valores iniciales.
; NOTAS: Pone a cero los contadores de victoria (LEFT_COUNTER, RIGHT_COUNTER),
;        la variable de ganador (GANADOR) y todo el array TABLERO_ACTUAL.
LF_BOARD_RESET:
    XOR A                   ; A = 0
    LD (LEFT_COUNTER), A    ; Reseteamos contador izquierdo
    LD (RIGHT_COUNTER), A   ; Reseteamos contador derecho
    LD (GANADOR), A         ; Borramos el ganador anterior
    
    LD B, 7
    LD IX, TABLERO_ACTUAL
    XOR A
BR_BUCLE_EXTERNO:
    PUSH BC
    LD B, 6
BR_BUCLE_INTERNO:
    LD (IX), A
    INC IX
    DJNZ BR_BUCLE_INTERNO
    POP BC
    INC IX
    DJNZ BR_BUCLE_EXTERNO
    RET

; LF_JUGADA_DESPLAZAMIENTO
; RECIBE:
;   A: Carácter de la tecla pulsada ('Q', 'W', 'I', 'O').
; DEVUELVE:
;   A = $FF
; USO: Llama a las rutinas de desplazamiento gráfico (GC_LEFT, GC_RIGHT) según la tecla pulsada.
; NOTAS: Se utiliza para mover la ficha del jugador en la fila superior del tablero.
LF_JUGADA_DESPLAZAMIENTO:
    CP 'W': CALL Z, GC_RIGHT              ; Desplaza ficha a la derecha
    CP 'O': CALL Z, GC_RIGHT              ; Desplaza ficha a la derecha
    CP 'Q': CALL Z, GC_LEFT               ; Desplaza ficha a la izquierda
    CP 'I': CALL Z, GC_LEFT               ; Desplaza ficha a la izquierda
    LD A, $FF
    RET