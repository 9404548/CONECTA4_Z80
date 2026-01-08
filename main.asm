; main.asm - Programa principal Conecta 4 (ZX Spectrum)
; Inicialización, bucle principal, gestión de jugadas y subrutinas auxiliares

    DEVICE ZXSPECTRUM48
    ORG $8000
    LD SP, 0
    LD A, 0 ; Valor inicial de A
    OUT ($FE), A ; Colorea el marco de la pantalla en negro
    JP INICIO

; INCLUDES - módulos y rutinas auxiliares
    INCLUDE "colors.asm"         ; Definiciones de colores y jugadores
    INCLUDE "variables.asm"      ; Variables globales y estado del juego
    INCLUDE "keyboard.asm"       ; Rutinas de lectura de teclado
    INCLUDE "printat.asm"        ; Rutina de impresión en pantalla
    INCLUDE "graphics_basic.asm" ; Rutinas gráficas básicas
    INCLUDE "graphics_core.asm"  ; Rutinas gráficas avanzadas
    INCLUDE "logic_flow.asm"     ; Flujo principal del juego
    INCLUDE "logic_checks.asm"   ; Comprobaciones de victoria y jugadas
    INCLUDE "utilities.asm"      ; Rutinas que no son características de ninguna función particular

; INICIO: Punto de entrada principal del programa.
; Muestra la pantalla de bienvenida y espera la entrada del usuario para iniciar el juego o salir.
INICIO:
    CALL GB_BIENVENIDA           ; Dibuja pantalla de bienvenida
    CALL K_SON                   ; Lee teclado (S/N)
    LD A, D
    LD (CHAR_CARACTER), A        ; Guarda la tecla pulsada
    LD A, COLOR_TEXTO_AMARILLO
    CALL GB_PRINT_CHAR_SON       ; Imprime la tecla pulsada
    LD A, (CHAR_CARACTER)
    CP 'S'
    CALL Z, LOGICA_JUEGO         ; Si se pulsó 'S', comienza la lógica del juego
    CP 'N'
    CALL Z, ADIOS                ; Si se pulsó 'N', muestra pantalla de despedida

; ADIOS: Muestra la pantalla de despedida y termina el programa.
ADIOS:
    CALL GB_ADIOS                ; Dibuja pantalla de adiós
; FINAL: Bucle de espera antes de detener la ejecución (HALT).
FINAL: ; Bucle final (espera y halt)
    LD B, 10
    CALL U_ESPERAR
    DJNZ FINAL
    HALT

; FIN_NEXT: Gestiona la pantalla de fin de partida (victoria).
; Pregunta al usuario si desea jugar de nuevo o salir.
FIN_NEXT:
    CALL GB_FIN_NEXT             ; Dibuja pantalla de fin y pregunta S/N
    CALL K_SON                   ; Lee teclado (S/N)
    LD A, D
    CP 'S'
    CALL Z, LOGICA_JUEGO         ; Si se pulsó 'S', inicia nuevo juego
    CP 'N'
    CALL Z, ADIOS                ; Si se pulsó 'N', muestra pantalla de despedida

; EMPATE: Gestiona la pantalla de empate.
; Pregunta al usuario si desea jugar de nuevo o salir.
EMPATE:
    CALL GB_EMPATE
    CALL K_SON                   ; Lee teclado (S/N)
    LD A, D
    CP 'S'
    CALL Z, LOGICA_JUEGO         ; Si se pulsó 'S', inicia nuevo juego
    CP 'N'
    CALL Z, ADIOS                ; Si se pulsó 'N', muestra pantalla de despedida

; LOGICA_JUEGO: Prepara el entorno para una nueva partida.
; Dibuja el tablero e inicializa las variables del juego.
LOGICA_JUEGO:
    CALL GB_PTLLA_INICIO_DE_JUEGO ; Dibuja pantalla de inicio de juego
    CALL LF_INICIALIZACION        ; Inicializa condiciones del juego
; BUCLE_JUEGO: Bucle principal del juego, se repite en cada turno.
; Cambia de jugador y gestiona la siguiente jugada.
BUCLE_JUEGO:
    CALL LF_SWITCH_JUGADOR        ; Cambia de jugador
; GESTIONAR_JUGADA: Muestra la ficha del jugador actual en la parte superior del tablero.
GESTIONAR_JUGADA:
    CALL GC_COLOR_JUGADOR_ACTUAL  ; Muestra el jugador actual en pantalla (HL = $5845)
; JUGADA: Bucle de gestión de la entrada del jugador.
; Espera una tecla válida (movimiento o soltar ficha), la valida y actúa en consecuencia.
JUGADA:
    CALL K_LR_E             ; Lee entrada (Q/W/O/P/ENTER)
    LD A, D
    PUSH AF
    CALL LC_VALIDPLAY             ; Comprueba si la jugada es válida
    CP 1
    JR Z, JUGADA                  ; Si no fue válida, espera nueva jugada
    POP AF
    CP 'Q': CALL Z, LF_JUGADA_DESPLAZAMIENTO ; Desplaza ficha a la derecha
    CP 'W':CALL Z, LF_JUGADA_DESPLAZAMIENTO ; Desplaza ficha a la izquierda
    CP 'I': CALL Z, LF_JUGADA_DESPLAZAMIENTO ; Desplaza ficha a la derecha
    CP 'O':CALL Z, LF_JUGADA_DESPLAZAMIENTO ; Desplaza ficha a la izquierda
    CP $FF: JR Z, JUGADA
    CP 'E': CALL Z, PROCESAR_JUGADA_FINAL
    CP 'P': CALL Z, PROCESAR_JUGADA_FINAL             ; Ejecuta acción de soltar ficha

    JR JUGADA
; PROCESAR_JUGADA_FINAL: Procesa la acción de soltar una ficha.
; Realiza la animación de caída, comprueba el resultado de la jugada (victoria, empate o continuar)
; y salta a la sección correspondiente.
PROCESAR_JUGADA_FINAL:
    CALL GC_ENTER             ; La ficha cae 
    
    ; Comprueba el resultado de la jugada.
    CALL LC_COMPROBAR_RESULTADO
    CP 0
    JR Z, FIN_NEXT      ; Si A=0, hay un ganador.

    ; Si no hay ganador, comprueba si es empate o si el juego continúa.
    ; LC_COMPROBAR_RESULTADO devuelve A=32 para empate, A=128 para continuar.
    CP 64               ; Comparación para diferenciar entre empate y continuar.
    JR C, EMPATE        ; Si A < 64 (es 32), es un empate.
    JR BUCLE_JUEGO      ; Si no, el juego continúa.