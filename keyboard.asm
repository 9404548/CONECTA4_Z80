; keyboard.asm - rutinas de lectura de teclado
; Convención general:
;  - El puerto de teclado se accede con IN A,(C) usando C=$FE (puerto 0xFE típico de ZX Spectrum)
;  - El código prueba bits concretos del registro A (BIT n, A). Si el bit es 0 => tecla pulsada
;  - Después de detectar una pulsación, las rutinas esperan a la liberación de la tecla
;    haciendo bucles que leen IN A,(C) y comparan (A AND $1F) con $1F (estado sin teclas).

; K_SON
; RECIBE: Nada
; DEVUELVE:
;   D: Contiene el carácter 'S' o 'N' pulsado.
; USO: Espera a que el usuario pulse la tecla 'S' o 'N' y devuelve el carácter correspondiente.
; NOTAS: Incluye un mecanismo anti-rebote simple (espera a la liberación de la tecla).
K_SON:
    LD C, $FE            ; puerto de lectura del teclado

; KSON_BUCLE
; - Bucle que escanea el teclado hasta detectar S o N
KSON_BUCLE: 
    LD B, $FD            ; (valor de fila / máscara usada en el esquema de teclado)
    IN A, (C)            ; leer estado de las líneas del teclado
    BIT 1, A             ; prueba el bit 1 -> si Z (bit=0) la tecla correspondiente está pulsada
    JR Z, KSON_S

    LD B, $7F            ; cambiar máscara/fila para comprobar la otra tecla
    IN A, (C)
    BIT 3, A             ; prueba el bit 3 -> si Z la tecla 'N' está pulsada
    JR Z, KSON_N

    JR NZ, KSON_BUCLE    ; si ninguna detectada, repetir

KSON_N:
    LD D, 'N'            ; devuelve en D el carácter 'N' si se detectó esa tecla
    JR KSON_RELEASE

KSON_S:
    LD D, 'S'            ; devuelve en D el carácter 'S' si se detectó esa tecla

; KSON_RELEASE
; - Espera a que la tecla no este pulsada antes de retornar (anti-rebotes/simple debounce)
KSON_RELEASE:
    IN A, (C)
    AND $1F
    CP $1F
    JR NZ, KSON_RELEASE

    RET ; FIN DE KSON (D contiene 'S' o 'N')

; K_LR_E
; RECIBE: Nada
; DEVUELVE:
;   D: Carácter de la tecla pulsada ('Q', 'W', 'E', 'I', 'O', 'P').
; USO: Lee la entrada del teclado para las acciones del juego (mover y soltar ficha)
;      para ambos jugadores.
; NOTAS: Guarda y restaura el registro AF. Llama a subrutinas para gestionar la
;        lectura específica de cada jugador y el anti-rebote.
K_LR_E:
    LD C, $FE            ; puerto de lectura
    PUSH AF

; Bucle de lectura de teclado para el Jugador 1 (Q, W, E).
KLRE_BUCLE:
    LD A, (JUGADOR_ACTUAL)
    CP 2
    JR Z, KLRE_BUCLE_J2
    LD B, $FB            ; seleccionar/activar fila de teclado
    IN A, (C)
    BIT 0, A             ; si bit0 = 0 -> tecla Q
    JR Z, KLRE_Q
    BIT 1, A             ; si bit1 = 0 -> tecla W
    JR Z, KLRE_W
    BIT 2, A 
    JR Z, KLRE_E

    JR KLRE_BUCLE       ; repetir hasta detectar una tecla

; Bucle de lectura de teclado para el Jugador 2 (I, O, P).
KLRE_BUCLE_J2:
    LD B, $DF            ; seleccionar/activar fila de teclado
    IN A, (C)
    BIT 0, A             ; si bit0 = 0 -> tecla P
    JR Z, KLRE_P
    BIT 1, A             ; si bit1 = 0 -> tecla O
    JR Z, KLRE_O
    BIT 2, A 
    JR Z, KLRE_I

    JR KLRE_BUCLE_J2       ; repetir hasta detectar una tecla

KLRE_P:
    LD D, 'P'   ; devuelve en D el carácter 'P' si se detectó esa tecla
    JR KLRE_RELEASE_IOP

KLRE_O:
    LD D, 'O'   ; devuelve en D el carácter 'O' si se detectó esa tecla
    JR KLRE_RELEASE_IOP

KLRE_I:
    LD D, 'I'   ; devuelve en D el carácter 'I' si se detectó esa tecla

; Espera la liberación de las teclas I, O, P.
KLRE_RELEASE_IOP:
    LD B, $DF
    IN A, (C)
    AND $1F
    CP $1F
    JR NZ, KLRE_RELEASE_IOP
    POP AF
    RET

KLRE_E:
    LD D, 'E'            ; devuelve 'E' en D
    JR KLRE_RELEASE_QWE

KLRE_W:
    LD D, 'W'            ; devuelve 'W' en D
    JR KLRE_RELEASE_QWE

KLRE_Q:
    LD D, 'Q'            ; devuelve 'Q' en D

; Espera la liberación de las teclas Q, W, E.
KLRE_RELEASE_QWE:
    LD B, $FB
    IN A, (C)
    AND $1F
    CP $1F
    JR NZ, KLRE_RELEASE_QWE
    POP AF
    RET