; STRINGS PARA IMPRESION

STRING_FILA_VACIA_B: DB "                        ", 0    ; fila vacía (ancho para portada)
STRING_BIENVENIDA: DB " Bienvenido a Conecta 4 ", 0    ; texto principal de bienvenida
STRING_JUGAR: DB " Quieres jugar? S/N:   ", 0          ; pregunta para iniciar partida
STRING_FILA_VACIA_J: DB "                       ", 0   ; otra fila vacía para espaciado
STRING_FILA_VACIA_A: DB "            ", 0           ; fila vacía (alineación en pantalla)
STRING_ADIOS: DB "  ADIOS!!!! ", 0                 ; mensaje de despedida
STRING_EMPATE: DB " HAN EMPATADO ", 0     ; mensaje cuando termina la partida
STRING_FILA_VACIA_E: DB "              ", 0
STRING_OTRA: DB " QUIEREN JUGAR OTRA VEZ? S/N:   ", 0 ; preguntar por otra partida
STRING_CONTROLES_J1: DB "Q=IZQ, W=DER", 0 ; controles del jugador izquierdo (j1)
STRING_CONTROLES_J2: DB "I=IZQ, O=DER", 0 ; controles del jugador derecho (j2)
STRING_BAJAR: DB "BAJAR= / ", 0 ; string para indicar la tecla que usará cada jugador para bajar su ficha
STRING_BJ1: DB "E", 0 ; tecla utilizada para que j1 baje su ficha
STRING_BJ2: DB "P", 0 ; tecla utilizada para que j2 baje su ficha
MENSAJE_VICTORIA: DB " HA GANADO EL JUGADOR ", 0 ; parte genérica del mensaje de victoria
NOMBRE_GANADOR: DB "           ", 0 ; 11 caracteres + 1 byte para el 0 = 12 bytes
                DB "   ROJO    ", 0
                DB "  MAGENTA  ", 0
                DB "   VERDE   ", 0
                DB "  CELESTE  ", 0
                DB " AMARILLO  ", 0
                DB "  BLANCO   ", 0
CHAR_CARACTER: DB 0, 0                               ; buffer de 1 byte para el caracter pulsado

; PANTALLA DE INICIO
PANTALLA_BIENVENIDA: INCBIN "connect4screen.SCR" ; Pantalla inicial (portada) del juego
PANTALLA_JUEGO: INCBIN "connect4gameScreen.scr" ; Pantalla del tablero en la partida

; GB_BIENVENIDA
; RECIBE: Nada
; DEVUELVE: Nada
; USO: Carga y muestra la pantalla de bienvenida del juego. Inicializa la pantalla gráfica y
;      prepara para la interacción inicial (pregunta de jugar S/N).
; NOTAS: Guarda y restaura los registros DE, HL, BC, AF.

GB_BIENVENIDA:
    ; Guardamos registros usados antes de manipular la pantalla
    PUSH DE: PUSH HL: PUSH BC: PUSH AF

    ; Copia la imagen BIN a la VRAM/direccion de pantalla
    LD DE, $4000                 ; dirección destino en memoria de pantalla (ejemplo)
    LD HL, PANTALLA_BIENVENIDA  ; dirección fuente (bin incluido)
    LD BC, $5B00 - $4000        ; longitud en bytes a copiar
BIENVENIDA_BUCLE:
    LDIR ; copia BC bytes desde (HL) a (DE) incrementando HL/DE

; ; PRINT_BIENVENIDA (subrutina de GB_BIENVENIDA)
; RECIBE: Nada (utiliza los registros como se describe en PRINTAT)
; DEVUELVE: Nada
; USO: Imprime los mensajes de bienvenida y la pregunta de inicio de juego sobre
;      la pantalla de bienvenida ya cargada.
; NOTAS: Utiliza la rutina PRINTAT para imprimir texto. Prepara el atributo BLINK
;        para el cursor de respuesta.
PRINT_BIENVENIDA: ; IMPRIME EL MENSAJE DE BIENVENIDA
    LD B, 1
    LD C, 4
    LD IX, STRING_FILA_VACIA_B
    CALL PRINTAT
    LD B, 3
    LD IX, STRING_FILA_VACIA_B
    CALL PRINTAT
    LD B, 2
    LD A, COLOR_TEXTO_ROJO         ; atributo de color para la línea central
    LD IX, STRING_BIENVENIDA
    CALL PRINTAT

    ; Espaciado y pregunta para jugar
    LD B, 20
    LD C, 9
    LD IX, STRING_FILA_VACIA_J
    CALL PRINTAT
    LD B, 22
    LD IX, STRING_FILA_VACIA_J
    CALL PRINTAT
    LD B, 21
    LD A, COLOR_TEXTO_AMARILLO     ; color para la pregunta
    LD IX, STRING_JUGAR ; IMPRIME EL MENSAJE PREGUNTANDO SI SE QUIERE JUGAR
    CALL PRINTAT
    ; Preparamos el atributo para el blinker (parpadeo)
    LD A, BLINK + 8*COLOR_TEXTO_AMARILLO ; BLINK combinado con un valor de color

; GB_PRUEBA
; RECIBE: A = Atributo de color (con posible BLINK)
; DEVUELVE: Nada
; USO: Pinta un atributo de color específico en una posición fija de la pantalla (fila 21, columna 30).
; NOTAS: Probablemente una rutina de prueba o depuración, no parte del flujo de juego principal.
;        Guarda y restaura los registros DE, HL, BC, AF.
GB_PRUEBA: ; Pinta en pantalla el atributo de parpadeo en la posición indicada
    LD B, 21
    LD C, 30
    LD HL, $5800 + 21*NUM_COLS + 30  ; dirección de la celda (fila*NUM_COLS + col) en buffer de pantalla
    LD (HL), A                        ; escribe el atributo (parpadeo) directamente en VRAM
    POP AF: POP BC: POP HL: POP DE    ; restaura registros y sale

    RET

    
; GB_BLINKER_JUGAR
; RECIBE: A = Atributo de color (con posible BLINK)
; DEVUELVE: Nada
; USO: Pinta el atributo de parpadeo en la posición donde el usuario debe introducir 'S' o 'N'.
; NOTAS: Se utiliza para mostrar visualmente el punto de entrada de la respuesta del usuario.
GB_BLINKER_JUGAR:
    LD B, 21
    LD C, 30
    LD HL, $5800 + 21*NUM_COLS + 30  ; dirección de la celda (fila*NUM_COLS + col) en buffer de pantalla
    LD (HL), A 
    RET

; GB_PRINT_CHAR_SON
; RECIBE:
;   CHAR_CARACTER: Dirección de memoria que contiene el carácter a imprimir.
;   A: Atributo de color para el carácter.
; DEVUELVE: Nada
; USO: Imprime un carácter (normalmente 'S' o 'N') en la posición del blinker en la pantalla
;      de bienvenida/despedida.
; NOTAS: Utiliza PRINTAT y espera que CHAR_CARACTER contenga el byte del carácter.
GB_PRINT_CHAR_SON:
    LD B, 21
    LD C, 30
    LD IX, CHAR_CARACTER
    CALL PRINTAT

    RET

; GB_ADIOS
; RECIBE: Nada
; DEVUELVE: Nada
; USO: Muestra la pantalla de despedida del juego. Limpia la pantalla y
;      muestra un mensaje de "ADIOS".
; NOTAS: Internamente llama a PTLLA_NEGRA y PRINT_ADIOS.
GB_ADIOS:
    CALL PTLLA_NEGRA    ; limpia la pantalla antes de escribir
; PRINT_ADIOS (subrutina de GB_ADIOS)
; RECIBE: Nada
; DEVUELVE: Nada
; USO: Imprime el mensaje de despedida "ADIOS!!!!" en el centro de la pantalla.
; NOTAS: Utiliza la rutina PRINTAT para imprimir texto.
PRINT_ADIOS:
    LD B, 10
    LD C, 10
    LD A, 8*COLOR_TEXTO_ROJO    ; atributo/color para el texto de adiós
    LD IX, STRING_FILA_VACIA_A
    CALL PRINTAT
    LD B, 12
    LD A, 8*COLOR_TEXTO_ROJO
    LD IX, STRING_FILA_VACIA_A
    CALL PRINTAT
    LD B, 11
    LD A, 8*COLOR_TEXTO_ROJO
    LD IX, STRING_ADIOS
    CALL PRINTAT

    RET

; GB_FIN_NEXT
; RECIBE: Nada
; DEVUELVE: Nada
; USO: Gestiona la pantalla de fin de partida, mostrando el ganador y preguntando
;      al usuario si desea jugar otra vez.
; NOTAS: Guarda y restaura los registros DE, HL, BC, AF. Internamente llama a PRINT_GANADOR.
GB_FIN_NEXT:
    PUSH DE: PUSH HL: PUSH BC: PUSH AF
    CALL PRINT_GANADOR
    POP AF: POP BC: POP HL: POP DE
    RET 

; GB_EMPATE
; RECIBE: Nada
; DEVUELVE: Nada
; USO: Muestra el mensaje de que la partida ha terminado en empate.
; NOTAS: Guarda y restaura los registros DE, HL, BC, AF. Limpia la pantalla (PTLLA_NEGRA)
;        e imprime el mensaje de empate, luego pregunta por otra partida (PRINT_OTRA).
GB_EMPATE:
    PUSH DE: PUSH HL: PUSH BC: PUSH AF
    CALL PTLLA_NEGRA
    LD B, 11
    LD C, 8
    LD A, 8*COLOR_TEXTO_ROJO
    LD IX, STRING_FILA_VACIA_E
    CALL PRINTAT 
    LD B, 13
    LD C, 8
    LD A, 8*COLOR_TEXTO_ROJO
    LD IX, STRING_FILA_VACIA_E
    CALL PRINTAT 
    LD B, 12
    LD C, 8
    LD A, 8*COLOR_TEXTO_ROJO
    LD IX, STRING_EMPATE
    CALL PRINTAT 
    POP AF: POP BC: POP HL: POP DE
    CALL PRINT_OTRA
    RET

; PRINT_FIN (no utilizada directamente en el flujo actual)
; RECIBE: Nada
; DEVUELVE: Nada
; USO: Imprime un mensaje de "HAN EMPATADO" en una posición fija.
; NOTAS: Parece ser una rutina remanente o de prueba que no se llama directamente
;        en el flujo actual del juego.
PRINT_FIN:
    LD B, 15
    LD C, 3
    LD A, 8*COLOR_TEXTO_ROJO
    LD IX, STRING_EMPATE
    CALL PRINTAT

; Impresion del mensaje ofreciendo jugar otra partida
; PRINT_OTRA
; RECIBE: Nada
; DEVUELVE: Nada
; USO: Imprime la pregunta "QUIEREN JUGAR OTRA VEZ? S/N:" en la parte inferior de la pantalla
;      y activa un blinker para la respuesta.
; NOTAS: Llama a GB_BLINKER_JUGAR para mostrar el cursor parpadeante.
PRINT_OTRA:
    LD B, 21
    LD C, 0
    LD A, 8*COLOR_TEXTO_ROJO
    LD IX, STRING_OTRA
    CALL PRINTAT
    LD A, BLINK + 8*COLOR_TEXTO_ROJO
    CALL GB_BLINKER_JUGAR
    RET

; GB_PTLLA_INICIO_DE_JUEGO
; RECIBE: Nada
; DEVUELVE: Nada
; USO: Carga y muestra la pantalla inicial del tablero de juego (cuadrícula 6x7).
; NOTAS: Limpia la pantalla (PTLLA_NEGRA) y copia la imagen PANTALLA_JUEGO a la VRAM.
;        Guarda y restaura los registros DE, HL, BC, AF.
GB_PTLLA_INICIO_DE_JUEGO:
    ; Inicializa la pantalla del juego (limpia y carga la plantilla de juego)
    CALL PTLLA_NEGRA
    ; Guardamos registros usados antes de manipular la pantalla
    PUSH DE: PUSH HL: PUSH BC: PUSH AF

    ; Copia la imagen BIN a la VRAM/direccion de pantalla
    LD DE, $4000                 ; dirección destino en memoria de pantalla (ejemplo)
    LD HL, PANTALLA_JUEGO  ; dirección fuente (bin incluido)
    LD BC, $5B00 - $4000        ; longitud en bytes a copiar
PTLLA_JUEGO_BUCLE:
    LDIR ; copia BC bytes desde (HL) a (DE) incrementando HL/DE

    POP AF: POP BC: POP HL: POP DE

; Rutina que imprime los controles para cada jugador, en su respectivo color
; PRINT_CONTROLES
; RECIBE: Nada
; DEVUELVE: Nada
; USO: Imprime los controles de movimiento y acción para ambos jugadores en sus
;      respectivos colores en la pantalla de juego.
; NOTAS: Utiliza PRINTAT para posicionar y colorear el texto.
PRINT_CONTROLES:
    LD B, 0
    LD C, 1
    LD A, COLOR_JUGADOR1    ; atributo/color para el texto de adiós
    LD IX, STRING_CONTROLES_J1
    CALL PRINTAT
    LD C, 20
    LD A, COLOR_JUGADOR2
    LD IX, STRING_CONTROLES_J2
    CALL PRINTAT
    LD B, 23
    LD C, 10
    LD A, COLOR_BLANCO
    LD IX, STRING_BAJAR
    CALL PRINTAT
    LD B, 23
    LD C, 16
    LD A, COLOR_JUGADOR1
    LD IX, STRING_BJ1
    CALL PRINTAT
    LD B, 23
    LD C, 18
    LD A, COLOR_JUGADOR2
    LD IX, STRING_BJ2
    CALL PRINTAT
    RET

; Impresion del ganador, incluye mensaje general de victoria + el nombre del jugador ganador en su color.
; PRINT_GANADOR
; RECIBE:
;   GANADOR: Contiene el color del jugador que ha ganado (para imprimir su nombre y color).
; DEVUELVE: Nada
; USO: Imprime un mensaje de victoria junto con el nombre y color del jugador ganador.
; NOTAS: Llama a GB_PRINT_FONDO_GANADOR para el fondo y PRINT_OTRA para preguntar
;        si se desea jugar de nuevo.
PRINT_GANADOR:
    CALL GB_PRINT_FONDO_GANADOR
    LD B, 11
    LD C, 4
    LD A, COLOR_BLANCO    ; atributo/color para el texto de adiós
    LD IX, MENSAJE_VICTORIA
    CALL PRINTAT
    LD B, 12    ; Fila donde saldra el nombre
    LD C, 10    ; Columna 
    PUSH BC ; Guardamos coordenadas
    LD IX, NOMBRE_GANADOR
    LD A, (GANADOR): PUSH AF    ; Guardamos color
    LD B, A: DEC B
    JR Z, IMPRIMIR_GANADOR
    LD DE, 12   ; Longitud 11 letras + 1 cero
CONSEGUIR_GANADOR:
    ADD IX, DE 
    DJNZ CONSEGUIR_GANADOR
IMPRIMIR_GANADOR:
    POP AF: POP BC  ; Recuperamos color y coordenadas
    CALL PRINTAT
    CALL PRINT_OTRA ; Imprime el mensaje ofreciendo jugar otra partida
    RET

; PTLLA_NEGRA
; RECIBE: Nada
; DEVUELVE: Nada
; USO: Limpia completamente la pantalla gráfica y la pantalla de atributos, dejándolas en negro.
; NOTAS: Copia ceros a toda la región de memoria de pantalla ($4000-$5AFF) y atributos ($5800-$5BFF).
;        Guarda y restaura los registros BC, DE, HL, AF.
PTLLA_NEGRA:
    ; Llena la pantalla con ceros (pantalla en negro)
    PUSH BC: PUSH DE: PUSH HL: PUSH AF

    LD   HL,$5800
    LD   DE,$5801
    LD   (HL),0
    LD   BC,768-1
    LDIR    ; copia 768 bytes-1 para limpiar buffer de pantalla

    POP AF: POP HL: POP DE: POP BC
    RET

; GB_PRINT_FONDO_GANADOR
; RECIBE:
;   COLOR_NEGRO_FONDO_GANADOR: Color de fondo a utilizar para la pantalla del ganador.
; DEVUELVE: Nada
; USO: Rellena la pantalla de atributos con el color de fondo especificado para la pantalla del ganador.
; NOTAS: Utilizado como parte de la presentación del resultado de la partida.
;        Guarda y restaura los registros HL, BC, AF.
GB_PRINT_FONDO_GANADOR:
    PUSH HL : PUSH BC : PUSH AF
    LD HL, $5800
    LD B, COLOR_NEGRO_FONDO_GANADOR
BUCLE_PTLLA:
    LD (HL), B
    INC HL
    LD A, H
    CP $5B
    JR NZ, BUCLE_PTLLA
    POP AF : POP BC : POP HL
    RET