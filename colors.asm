; CONSTANTES DE COLORES
; Valores de atributos de color para texto y gráficos en ZX Spectrum.
COLOR_TEXTO_AZUL     EQU 1    ; Color azul (atributo de color 1)
COLOR_TEXTO_ROJO     EQU 2    ; Color rojo  (atributo de color 2)
COLOR_TEXTO_AMARILLO EQU 6   ; Color amarillo (atributo de color 6)
BLINK                EQU 128  ; Bit de parpadeo (MSB del atributo). Combinar con OR: BLINK | color

; DEFINICIÓN DE COLORES
; Algunos colores (AZUL, NEGRO) están reservados para el tablero y el fondo.
NEGRO               EQU 0    ; Color negro (valor 0) - Usado para fondo y elementos neutros.
AZUL                EQU 1    ; Color azul (valor 1) - Usado para el tablero.

; COLORES DISPONIBLES PARA FICHAS DE JUGADORES
COLOR_ROJO                EQU 2
COLOR_MAGENTA             EQU 3
COLOR_VERDE               EQU 4
COLOR_CELESTE             EQU 5
COLOR_AMARILLO            EQU 6
COLOR_BLANCO              EQU 7

; Color específico para el fondo de la pantalla del ganador.
COLOR_NEGRO_FONDO_GANADOR EQU NEGRO