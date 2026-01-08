VARIABLES: JR VARIABLES
; variables.asm - Definición de constantes globales para el juego
JUGADOR1 EQU 1
JUGADOR2 EQU 2
; TOCA AQUI PARA MODIFICAR EL COLOR DE CUALQUIERA DE LOS DOS JUGADORES
; NOTA, UTILIZAR EL COLOR AZUL O EL NEGRO RESULTARÁ EN QUE NO SE NOTEN 
; DIFERENCIAS ENTRE LAS FICHAS Y EL FONDO O LOS BORDES DEL TABLERO
COLOR_JUGADOR1 EQU COLOR_CELESTE
COLOR_JUGADOR2 EQU COLOR_MAGENTA
; DEFINICION DEL JUGADOR ACTUAL Y SU COLOR
JUGADOR_ACTUAL: DB JUGADOR2
COLOR_JUGADOR_ACTUAL: DB COLOR_JUGADOR2
GANADOR: DB 0 ; Almacena el color del jugador ganador. 0 si no hay ganador.
; CONTADOR: valor usado para temporización en rutinas de espera (delay)
CONTADOR EQU $0625
; NUM_FILAS: número total de filas en la pantalla (útil para posicionamiento y bucles)
NUM_FILAS EQU 24
; NUM_COLS: número total de columnas en la pantalla (útil para posicionamiento y bucles)
NUM_COLS EQU 32
; DIMENSIONES DEL TABLERO
FILAS_TABLERO EQU 6
COLUMNAS_TABLERO EQU 7
; Constantes para el cálculo de desplazamiento en la memoria del tablero (TABLERO_ACTUAL).
COLUMN_BOARD_SIZE EQU 7 ; Desplazamiento para moverse entre columnas en la memoria del tablero.
ROW_BOARD_SIZE    EQU 1 ; Desplazamiento para moverse entre filas en la memoria del tablero.
; CONTADORES DE CONSECUTIVOS
LEFT_COUNTER: DB 0
RIGHT_COUNTER: DB 0
; TABLERO EN DB
TOP_BORDER:     DB $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
TABLERO_ACTUAL: DB 0,0,0,0,0,0, $FF ; 00 10 20 30 40 50 (TOP LEFT CORNER TO BOTTOM LEFT CORNER)
                DB 0,0,0,0,0,0, $FF ; 01 11 21 31 41 51 
                DB 0,0,0,0,0,0, $FF ; 02 12 22 32 42 52
                DB 0,0,0,0,0,0, $FF ; 03 13 23 33 43 53
                DB 0,0,0,0,0,0, $FF ; 04 14 24 34 44 54
                DB 0,0,0,0,0,0, $FF ; 05 15 25 35 45 55
                DB 0,0,0,0,0,0, $FF ; 06 16 26 36 46 56 (TOP RIGHT CORNER TO BOTTOM RIGHT CORNER)
                DB $FF, $FF, $FF, $FF, $FF, $FF, $FF

