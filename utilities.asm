UTILITIES: JR UTILITIES
; #######################################################################
; PLANTILLA DOCUMENTACION DE RUTINAS
; #######################################################################
; TITULO_RUTINA
; RECIBE: [VALORES O REGISTROS QUE RECIBE PARA FUNCIONAR CORRECTAMENTE]
; DEVUELVE: [VALORES O REGISTROS QUE DEVUELVE AL TERMINAR EJECUCION]
; USO: [PARA QUE SE UTILIZA]
; NOTAS: [ASPECTOS A CONSIDERAR EN EL USO DE LA RUTINA] 


; U_CALC_TABLERO_POS
; RECIBE:
;   H: Número de fila (0-5)
;   L: Número de columna (0-6)
; DEVUELVE:
;   IX: Dirección de memoria de la posición calculada dentro de TABLERO_ACTUAL
; USO: Convierte las coordenadas de fila y columna del tablero en una dirección de memoria lineal
;      para acceder o modificar el estado de una celda en el array TABLERO_ACTUAL.
; NOTAS: El cálculo asume un tamaño de fila de 7 bytes para el TABLERO_ACTUAL (definido en variables.asm).
;        La rutina realiza la operación: IX = TABLERO_ACTUAL + (L * 7) + H.
U_CALC_TABLERO_POS:  
    LD A, L                    ; Guarda columna (L)
    LD B, A                    ; guarda L en B
    ADD A, A                   ; A = L * 2
    ADD A, A                   ; A = L * 4  
    ADD A, A                   ; A = L * 8
    SUB B                      ; A = L * 7 (ya que 8L - L = 7L)
    ADD A, H                   ; A = (L * 7) + H
    
    LD IX, TABLERO_ACTUAL      ; Dirección de (0,0)
    LD D, 0
    LD E, A                    ; DE = desplazamiento
    ADD IX, DE                 ; IX apunta a tablero actual (h,l)
    
    RET

; U_ESPERAR
; RECIBE:
;   - Nada
; DEVUELVE:
;   - Nada
; USO: Genera una pausa o retraso en la ejecución del programa.
; NOTAS: La duración del retraso es fija y está determinada por el valor inicial de BC
;        y la duración de las instrucciones dentro de ESPERAR_LOOP.
U_ESPERAR:
    PUSH BC
    LD BC, 11387               
    
; ESPERAR_LOOP (subrutina de U_ESPERAR)
; RECIBE:
;   BC: Contador para la duración del bucle.
; DEVUELVE:
;   - Nada
; USO: Bucle principal de la rutina de espera. Decrementa BC hasta llegar a cero.
; NOTAS: Es una subrutina interna de U_ESPERAR. No debe llamarse directamente.
ESPERAR_LOOP:
    DEC BC                     ; 6C
    LD A, B                    ; 4C
    OR C                       ; 4C
    NOP                        ; 4C
    NOP                        ; 4C  
    NOP                        ; 4C
    JR NZ, ESPERAR_LOOP        ; 12C
    
    POP BC
    RET