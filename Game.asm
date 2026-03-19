
; You may customize this and other start-up templates; 
; The location of this template is c:\emu8086\inc\0_com_template.txt

org 100h          

;QUIEN ESTA JUGANDO
MOV 900H,1 ; 1 JUGADOR, 2 IA

; TABLERO
MOV 901H,0 ; 1 JUGADO, 2 IA
MOV 902H,0
MOV 903H,0
MOV 904H,0
MOV 905H,0
MOV 906H,0
MOV 907H,0
MOV 908H,0
MOV 909H,0

MOV 911H,0  ; PRIMER MOVIMIENTO IA?


MOV 990H,0  ; MAXIMO SCORE
MOV 991H,0  ; Posicion asignada del mejor score

MOV 910H,0  ; Posicion para que el contrincante no gane

MOV 950H,0  ; 0 no se ha preguntado al usuario quien empieza, 1 empieza IA, 2 todo continua normal (se ignora)

MOV 999H,0  ; Numero a imprimir
         
PRINCIPAL:
    ; BUCLE PRINCIPAL
    CALL ELEGIR_TURNO
    
    CMP [950H],1                ; Si es 1, se pasa el control a la IA, si no, seguir con el flujo
    JE PASAR_CONTROL_IA
    
    CALL SALTO_LINEA
    
    CALL IMPRIME_GATO
    CALL SALTO_LINEA
    
    CALL VERIFICAR_GANA_IA
    CALL VERIFICAR_GANA_JUGADOR
    
    CALL VERIFICAR_FIN
    
    ; BUCLE  PRINCIPAL
    
    JMP PRINCIPAL
    
    INT 20H
    
PASAR_CONTROL_IA:
    CALL SALTO_LINEA
    MOV [950H],2        ; Se pone la bandera en 2 para que se ignore en futuras iteraciones y se da el control a la IA
    JMP PRINCIPAL         

IMPRIME_GATO:
    MOV CL,1
    JMP CICLO_GATO
    
CICLO_GATO:
    CALL DECIDIR_SIMBOLO_IMPRIMIR 
    
    CALL REVISAR_SALTO
    
    INC CL
    CMP CL,10D
    JB CICLO_GATO
    RET

    
DECIDIR_SIMBOLO_IMPRIMIR:       ; Imprime O para jugador y X para IA
    XOR BX,BX
    XOR SI,SI
    XOR DX,DX
    MOV BX,900H
    MOV CH,0
    MOV SI,CX
    
    MOV DL,[BX+SI]
    
    CMP DL,1D                   ; Si la posicion es un 1 se imprime el simbolo del jugador
    JE IMPRIME_TOMADO_JUGADOR
    CMP DL,2D                   ; Si es 2 se imprime el simbolo de la IA
    JE IMPRIME_TOMADO_IA
    JMP IMPRIME_NO_TOMADO
    RET
    

IMPRIME_TOMADO_JUGADOR:
    MOV DL, 'O'
    MOV AH, 2
    INT 21H
    
    RET
    
IMPRIME_TOMADO_IA:
    MOV DL, 'X'
    MOV AH, 2
    INT 21H
    
    RET
    
IMPRIME_NO_TOMADO:
    MOV DL, '-'
    MOV AH, 2
    INT 21H
    
    RET
 
REVISAR_SALTO:  ; Imprime un salto de linea cada 3 iteraciones para que se vea el tablero del gato
    XOR AX,AX   ; Limpiar variables
    XOR DX,DX
    XOR BX,BX
    
    MOV AL,CL
    MOV BL,3D
    DIV BL      ; Obtener el el MOD 3 de la posicion actual para imprimir un salto de linea cada 3 caracteres
    
    CMP AH,0
    JE SALTO_LINEA
    RET
    
SALTO_LINEA:     ; Imprime un salto de linea
    MOV DL, 0Dh
    MOV AH, 2
    INT 21H 
    
    MOV DL, 0AH
    INT 21H
    
    RET

              
LEER_CARACTER:      ; Lee un caracter en ASCII y le resta 30H para obtener el numero leido. Lo guarda en AL
    MOV AH, 1
    INT 21H
    MOV AH,0
    RET
    
ELEGIR_TURNO:           ; Decidir si es turno del jugador o de la IA
    CMP [900H],1        ; El jugador es el turno 1
    JE TURNO_JUGADOR
    CMP [900H],2
    JE TURNO_IA         ; La IA es el turno 2
    
    RET
    
TURNO_JUGADOR:
    LEER:
        CALL SALTO_LINEA
        CALL MANEJAR_MENSAJE_JUGADOR
        CALL LEER_CARACTER              ; Leer el caracter de la posicion tomada por el jugador
        
        CMP AL,30H                      ; Volver a pedir el caracter si este no es un numero (ASCII 30H A 39H)
        JB LEER
        CMP AL,39H
        JG LEER
        
        SUB AL,30H
        
        CMP [950H],0        ; Si no se ha preguntado, verificar si el usuario quiere que empiece la IA
        JE PREGUNTA_CONTROL_IA
    
    CONTINUAR_ANALIZANDO:
        MOV [950H],2H       ; Ya se le pregunto al usuario y no empieza la IA, asi que el 2 indica que se ignorara esta bandera
        
        XOR BX,BX
        XOR SI,SI
        MOV BX,900H
        MOV SI,AX
        
        CMP [BX+SI],0D                  ; Verificar si la posicion tomada por el jugador es valida (no ha sido tomada por el o por la IA)
        JE POSICION_VALIDA              ; Si es valida guardamos la eleccion
        JMP LEER                        ; Si no lo es, volvemos a solicitar al jugador otra posicion
    
    POSICION_VALIDA:    
        MOV [BX+SI],1D      ; Coloca la posicion seleccionada por el jugador
        
        MOV [900H],2D       ; Sigue IA
    
        RET
        
    PREGUNTA_CONTROL_IA:
        CMP AL,0            ; Si es la primera jugada y el usuario pone 0, sigue la IA
        JE DAR_CONTROL_IA
        JMP CONTINUAR_ANALIZANDO             ; Si el usuario no puso 0 y puso otra cosas continuar analizando
        
    DAR_CONTROL_IA:
        MOV [950H],1        ; Marcamos con 1 (Ya se pregunto y debe seguir la IA)
        MOV [900H],2D       ; Sigue IA
        RET
        
MANEJAR_MENSAJE_JUGADOR:
    CMP [950H],0
    JE MENSAJE_INICIAL
    JMP MENSAJE_NORMAL
    
    MENSAJE_INICIAL:
        CALL MOSTRAR_CADENA_JUGADOR_INICIAL
        RET
    
    MENSAJE_NORMAL:
        CALL MOSTRAR_CADENA_JUGADOR
        RET
    
TURNO_IA:
    CALL MOSTRAR_CADENA_IA
    
    MOV [900H],1D               ; jugador es siguiente
    
    CMP [911H],0D               ; Si esta varable es 0, la IA toma el primer movimiento (toma el centro o la posicion 1)
    JE PRIMER_MOVIMIENTO_IA
    CMP [911H],1D               ; Si la variable es 1 (ya se tomo el primer movimiento), llamamos la subrutina que maneja la "inteligencia" de la maquina
    JE RAZONA_IA
    
    RET
    
RAZONA_IA:
    CALL PROCESA_MOVIMIENTO_ENEMIGO     ; Busca si el enemigo (jugador) tiene un proximo movimiento ganador
    
    CALL PROCESA_IA                     ; Busca el mejor proximo movimiento de la IA
    
    CMP [990H],2D                       ; Si tenemos un maxscore de 2 es que solo nos falta 1 para ganar, tomamos la victoria
    JE GANAR
    CMP [910H],0                        ; Si el contrincante va a ganar, tomamos la posicion con la que gana para que no gane
    JNE DEFENDER
    
    CALL TOMA_POSICION                  ; De cualquier otra manera tomamos la posicion computada por la IA
    
    RET

GANAR:
    CALL TOMA_POSICION
    RET

DEFENDER:
    MOV DL,[910H]
    MOV [991H],DL           ; Movemos a 991H la posicion con la que defendemos la jugada
    CALL TOMA_POSICION
    RET
    
    
PRIMER_MOVIMIENTO_IA:
    MOV [911H],1D  ; Ya hubo primera jugada
    
    CMP [905H],0D       ; Si el centro esta desocupado, ocuparlo
    JE TOMA_CENTRO
    CMP [901H], 0D      ; Si la esquina superior izquierda esta desocupada, ocuparla
    JE TOMA_PRIMERA
    
    RET
    
TOMA_CENTRO:
    MOV [905H], 2D ; IA toma centro
    
    MOV [999H],5
    CALL IMPRIME_NUMERO
    
    RET
    
TOMA_PRIMERA:
    MOV [901H], 2D ; IA toma primera
    
    MOV [999H],1
    CALL IMPRIME_NUMERO
    
    RET
                              
PROCESA_IA:
    MOV [990H],0 ;Limpiar contador maximo
    
    ; Limpiar posiciones de mejor jugada
    MOV [991H],0                        
    
    ; Analizamos para cada posible jugada ganadora
       
    MOV [951H],1H
    MOV [952H],2H
    MOV [953H],3H
    
    CALL OBTENER_SCORE_MOV          ; Obtenermos el score de las posiciones indicadas
    CALL ACTUALIZAR_MAX_SCORE       ; Vemos si la jugada actual es la mejor de todas
    
    MOV [951H],4H
    MOV [952H],5H
    MOV [953H],6H
    
    CALL OBTENER_SCORE_MOV
    CALL ACTUALIZAR_MAX_SCORE
    
    MOV [951H],7H
    MOV [952H],8H
    MOV [953H],9H
    
    CALL OBTENER_SCORE_MOV
    CALL ACTUALIZAR_MAX_SCORE
    
    MOV [951H],1H
    MOV [952H],4H
    MOV [953H],7H
    
    CALL OBTENER_SCORE_MOV
    CALL ACTUALIZAR_MAX_SCORE
    
    MOV [951H],2H
    MOV [952H],5H
    MOV [953H],8H
    
    CALL OBTENER_SCORE_MOV
    CALL ACTUALIZAR_MAX_SCORE
    
    MOV [951H],3H
    MOV [952H],6H
    MOV [953H],9H
    
    CALL OBTENER_SCORE_MOV
    CALL ACTUALIZAR_MAX_SCORE
    
    MOV [951H],1H
    MOV [952H],5H
    MOV [953H],9H
    
    CALL OBTENER_SCORE_MOV
    CALL ACTUALIZAR_MAX_SCORE
    
    MOV [951H],3H
    MOV [952H],5H
    MOV [953H],7H
    
    CALL OBTENER_SCORE_MOV
    CALL ACTUALIZAR_MAX_SCORE
    
    RET
    
OBTENER_SCORE_MOV:
    XOR AX,AX
    MOV BX,900H ; El registro base del tablero es 900H
    
    SIGUE1:
        XOR DX,DX
        MOV DL,[951H]
        MOV SI,DX
        CMP [BX+SI],1D         ; Si alguna casilla esta ocupada por el jugador (1), se ANULA la jugada, pues la posibilidad se agota
        JE ANULAR_JUGADA    
        CMP [BX+SI],2D         ; Si la casilla ya fue tomada por a IA (2), se incrementa el acumulador de score
        JE INCREMENTA1
        JMP SIGUE2
    
    INCREMENTA1:
        INC AX
        JMP SIGUE2
    
    SIGUE2:
        XOR DX,DX
        MOV DL,[952H]
        MOV SI,DX
        CMP [BX+SI],1D
        JE ANULAR_JUGADA    
        CMP [BX+SI],2D
        JE INCREMENTA2
        JMP SIGUE3
    
    INCREMENTA2:
        INC AX
        JMP SIGUE3
        
    SIGUE3:
        XOR DX,DX
        MOV DL,[953H]
        MOV SI,DX
        CMP [BX+SI],1D
        JE ANULAR_JUGADA    
        CMP [BX+SI],2D
        JE INCREMENTA3
        JMP TERMINA_SCORE
        
    INCREMENTA3:
        INC AX    
        
    TERMINA_SCORE:    
        RET
        
    ANULAR_JUGADA:  ; Si el contrincante tiene su pieza en esta jugada, se descarta
        XOR AX,AX   ; El contador sera cero
        RET
        
ACTUALIZAR_MAX_SCORE:
    CMP AL,[990H]
    JA ACTUALIZAR        ; Si el score de la jugada actual es mayor al maximo guardado, se toma la jugada actual como la mejor
    JMP NO_ACTUALIZAR
    
    ACTUALIZAR:
        XOR DX,DX
        
        MOV [990H],AL   ; Guardamos el mejor score actual
        MOV BX,900H
        
        ; Checamos una casilla disponible dentro de esta jugada y escogemos la primera que veamos
        CHECA1: 
            MOV DL,[951H]       ; Tomar la posicion 1 de la jugada actual
            MOV SI,DX
            
            CMP [BX+SI],0       ; Tomar la posicion del tablero guardada en la posicion de la jugada actual y verificar si es 0
            JE TOMA             ; Si la posicion tomada es 0, toma la posicion
      
        CHECA2:
            MOV DL,[952H]
            MOV SI,DX
            
            CMP [BX+SI],0
            JE TOMA
            
        CHECA3:
            MOV DL,[953H]
            MOV SI,DX
            
            CMP [BX+SI],0
            JE TOMA
            RET
        TOMA:
            MOV [991H],DL
            RET
        
    NO_ACTUALIZAR:
        RET    
        

TOMA_POSICION:
    XOR DX,DX
    MOV BX,900H             
    MOV DL,[991H]               ; Tomar la posicion guardada en 991H y calcular la direccion del tablero a la que apunta
    MOV SI,DX
    
    CMP SI,0                    ; Si la posicion en 991H es 0, no hay MEJOR POSICION que tomar, entonces se elige una ALTERNATIVA
    JA DEBE_TOMAR
    JE ELIGE_ALTERNATIVA
    
    RET
    
    DEBE_TOMAR:
        MOV AX,SI
        MOV [999H],AL
        CALL IMPRIME_NUMERO
        
        MOV [BX+SI],2
        RET
        
    ELIGE_ALTERNATIVA:
        XOR SI,SI
        
        MOV SI,5H
        CMP [BX+SI],0
        JE TOMA_ALTERNATIVA
        
        MOV SI,2H        
        CMP [BX+SI],0
        JE TOMA_ALTERNATIVA
        
        MOV SI,3H        
        CMP [BX+SI],0
        JE TOMA_ALTERNATIVA
        
        MOV SI,7H        
        CMP [BX+SI],0
        JE TOMA_ALTERNATIVA
        
        MOV SI,9H        
        CMP [BX+SI],0
        JE TOMA_ALTERNATIVA      
        
        CALL MOSTRAR_CADENA_FIN
        CALL SALTO_LINEA
        INT 20H
        
        RET                
     TOMA_ALTERNATIVA:
        MOV AX,SI
        MOV [999H],AL
        CALL IMPRIME_NUMERO
     
        MOV [BX+SI],2
        RET

IMPRIME_NUMERO:
    MOV AH,[999H]
    ADD AH,30H
    MOV DL,AH 
    MOV AH, 2
    INT 21H
    RET
        
        
; Computa las posiciones del enemigo y analiza si en alguna de ellas va a ganar

PROCESA_MOVIMIENTO_ENEMIGO:
    MOV [910H],0 ; La posicion en la que el enemigo gana
    
    ; Para cada jugada evaluar si con alguna jugada gana el contrincante, si es asi, tomar esa posicion
    
    MOV [951H],1H
    MOV [952H],2H
    MOV [953H],3H
    
    CALL VERIFICAR_RIESGO
    
    MOV [951H],4H
    MOV [952H],5H
    MOV [953H],6H
    
    CALL VERIFICAR_RIESGO
    
    MOV [951H],7H
    MOV [952H],8H
    MOV [953H],9H
    
    CALL VERIFICAR_RIESGO
    
    MOV [951H],1H
    MOV [952H],4H
    MOV [953H],7H
    
    CALL VERIFICAR_RIESGO
    
    MOV [951H],2H
    MOV [952H],5H
    MOV [953H],8H
    
    CALL VERIFICAR_RIESGO
    
    MOV [951H],3H
    MOV [952H],6H
    MOV [953H],9H
    
    CALL VERIFICAR_RIESGO
    
    MOV [951H],1H
    MOV [952H],5H
    MOV [953H],9H
    
    CALL VERIFICAR_RIESGO
    
    MOV [951H],3H
    MOV [952H],5H
    MOV [953H],7H
    
    CALL VERIFICAR_RIESGO
    
    RET
    
VERIFICAR_RIESGO:
    XOR AX,AX
    MOV BX,900H
    
    CMP [910H],0
    JNE OMITIR
    
    VERIFICA1:
        XOR DX,DX
        MOV DL,[951H]       ; Este es un parametro que es la posicion a evaluar
        MOV SI,DX
        CMP [BX+SI],2D
        JE ABORTA_VERIF     ; Abortamos si la posicion esta ocupada por la IA
        CMP [BX+SI],1D      ; Evaluamos las posiciones del enemigo. Si la posicion la ocupa un enemigo, se acumula AX
        JE INC1
        CMP [BX+SI],0D      ; Si la posicion no esta ocupada la guardamos como posible casilla a ocupar
        JE DISPONIBLE1
        
    INC1:
        INC AX
        JMP VERIFICA2
    
    DISPONIBLE1:
        MOV DL,[951H]       ; Guardamos la posicion disponible en DL para despues guardarla en 910H
        MOV [910H],DL
        JMP VERIFICA2
        
    VERIFICA2:
        XOR DX,DX
        MOV DL,[952H]
        MOV SI,DX
        CMP [BX+SI],2D
        JE ABORTA_VERIF
        CMP [BX+SI],1D      ; Evaluamos las posiciones del enemigo
        JE INC2
        CMP [BX+SI],0D
        JE DISPONIBLE2
        
    INC2:
        INC AX
        JMP VERIFICA3
        
    DISPONIBLE2:
        MOV DL,[952H]
        MOV [910H],DL
        JMP VERIFICA3
    
    VERIFICA3:
        XOR DX,DX
        MOV DL,[953H]
        MOV SI,DX
        CMP [BX+SI],2D
        JE ABORTA_VERIF
        CMP [BX+SI],1D      ; Evaluamos las posiciones del enemigo
        JE INC3
        CMP [BX+SI],0D
        JE DISPONIBLE3
    
    INC3:
        INC AX
        JMP EVALUAR_VERIF
        
    DISPONIBLE3:
        MOV DL,[953H]
        MOV [910H],DL
        JMP EVALUAR_VERIF
        
    EVALUAR_VERIF:
        CMP AL,2D           ; Si en la jugada del enemigo hay 2 piezas DEL ENEMIGO, se toma como amenaza    
        JE ES_AMENAZA
        MOV [910H],0        ; Si no hay amenaza ponemos en 0 para indicar que no es necesario tomar esta jugada
        RET          
    
    ES_AMENAZA:
        RET
        
    ABORTA_VERIF:           ; Si en esa fila hay alguna ficha propia (de la IA), se descarta movimiento porque no hay posibilidad que el contrincante gane con esa jugada
        XOR AX,AX
        MOV [910H],0
        RET
    OMITIR:
        RET
        
VERIFICAR_GANA_IA:
    ;Verificamos para cada posible jugada ganadora si la IA gano en alguna de ellas
    XOR AX,AX       ; Limpiar AX
    
    MOV AL,2D
    AND AL,[901H]       ; Para ver si todas las posiciones son de la IA (2), hacemos AND, si el resultado es 2, entonces todas son iguales
    AND AL,[902H]
    AND AL,[903H]
    
    CMP AL,2D           ; Si al aplicar AND en alguna jugada, el resultado es 2, entonces esa jugada (fila, columna, diagonal) es tomada por la IA y gana
    JE GANA_IA
    
    MOV AL,2D
    AND AL,[904H]    
    AND AL,[905H]
    AND AL,[906H]
    
    CMP AL,2D
    JE GANA_IA
    
    MOV AL,2D
    AND AL,[907H]    
    AND AL,[908H]
    AND AL,[909H]
    
    CMP AL,2D
    JE GANA_IA
    
    MOV AL,2D
    AND AL,[901H]    
    AND AL,[904H]
    AND AL,[907H]
    
    CMP AL,2D
    JE GANA_IA
    
    MOV AL,2D
    AND AL,[902H]    
    AND AL,[905H]
    AND AL,[908H]
    
    CMP AL,2D
    JE GANA_IA
    
    MOV AL,2D
    AND AL,[903H]    
    AND AL,[906H]
    AND AL,[909H]
    
    CMP AL,2D
    JE GANA_IA
       
    MOV AL,2D
    AND AL,[901H]    
    AND AL,[905H]
    AND AL,[909H]
    
    CMP AL,2D
    JE GANA_IA
    
    MOV AL,2D
    AND AL,[903H]    
    AND AL,[905H]
    AND AL,[907H]
    
    CMP AL,2D
    JE GANA_IA
    
    RET
    
    GANA_IA:
        CALL SALTO_LINEA
        CALL MOSTRAR_CADENA_GANA_IA
        
        INT 20H         ; Terminar la ejecucion porque la IA gana
        RET     
        
VERIFICAR_GANA_JUGADOR:
    ;Verificamos para cada posible jugada ganadora si la IA gano en alguna de ellas
    XOR AX,AX       ; Limpiar AX
    
    MOV AL,1D
    AND AL,[901H]       ; Para ver si todas las posiciones son del jugador (1), hacemos AND, si el resultado es 1, entonces todas son iguales y por lo tanto gana
    AND AL,[902H]
    AND AL,[903H]
    
    CMP AL,1D           ; Si el AND de las tres casillas de la jugada es 1, entonces, las tres casillas fueron tomadas por el jugador, por ende gana el jugador
    JE GANA_JUGADOR
    
    MOV AL,1D
    AND AL,[904H]    
    AND AL,[905H]
    AND AL,[906H]
    
    CMP AL,1D
    JE GANA_JUGADOR
    
    MOV AL,1D
    AND AL,[907H]    
    AND AL,[908H]
    AND AL,[909H]
    
    CMP AL,1D
    JE GANA_JUGADOR
    
    MOV AL,1D
    AND AL,[901H]    
    AND AL,[904H]
    AND AL,[907H]
    
    CMP AL,1D
    JE GANA_JUGADOR
    
    MOV AL,1D
    AND AL,[902H]    
    AND AL,[905H]
    AND AL,[908H]
    
    CMP AL,1D
    JE GANA_JUGADOR
    
    MOV AL,1D
    AND AL,[903H]    
    AND AL,[906H]
    AND AL,[909H]
    
    CMP AL,1D
    JE GANA_JUGADOR
       
    MOV AL,1D
    AND AL,[901H]    
    AND AL,[905H]
    AND AL,[909H]
    
    CMP AL,1D
    JE GANA_JUGADOR
    
    MOV AL,1D
    AND AL,[903H]    
    AND AL,[905H]
    AND AL,[907H]
    
    CMP AL,1D
    JE GANA_JUGADOR
    
    RET
    
    GANA_JUGADOR:
        CALL SALTO_LINEA
        CALL MOSTRAR_CADENA_GANA_JUGADOR
        
        INT 20H
        RET
        
VERIFICAR_FIN:
    CMP [901H],0        ; Si hay un valor en el tablero que este vacio continua el juego
    JE SIGUE_PARTIDA
    
    CMP [902H],0
    JE SIGUE_PARTIDA
    
    CMP [903H],0
    JE SIGUE_PARTIDA
    
    CMP [904H],0
    JE SIGUE_PARTIDA
    
    CMP [905H],0
    JE SIGUE_PARTIDA
    
    CMP [906H],0
    JE SIGUE_PARTIDA
    
    CMP [907H],0
    JE SIGUE_PARTIDA
    
    CMP [908H],0
    JE SIGUE_PARTIDA
    
    CMP [909H],0
    JE SIGUE_PARTIDA
    
    CALL MOSTRAR_CADENA_FIN     ; si llegamos aqui es que todas las posiciones estan tomadas, terminamos el juego
     
    INT 20H
    
SIGUE_PARTIDA:
    RET                   

MOSTRAR_CADENA_JUGADOR:
    MOV DX, CADENA_JUGADOR
    MOV AH, 9
    INT 21H
    RET
    
MOSTRAR_CADENA_JUGADOR_INICIAL:
    MOV DX, CADENA_JUGADOR_INICIAL
    MOV AH, 9
    INT 21H
    RET
    
MOSTRAR_CADENA_IA:
    MOV DX, CADENA_IA
    MOV AH, 9
    INT 21H
    RET

MOSTRAR_CADENA_FIN:
    MOV DX, CADENA_FIN
    MOV AH, 9
    INT 21H
    RET
    
MOSTRAR_CADENA_GANA_IA:
    MOV DX, CADENA_GANA_IA
    MOV AH, 9
    INT 21H
    RET
    
MOSTRAR_CADENA_GANA_JUGADOR:
    MOV DX, CADENA_GANA_JUGADOR
    MOV AH, 9
    INT 21H
    RET
    

CADENA_JUGADOR_INICIAL: db 'JUGADOR (Elige posicion 1-9 para jugar o 0 para que empiece la IA) > $'
CADENA_JUGADOR: db 'JUGADOR (Elige posicion 1-9) > $'
CADENA_IA: db 'MAQUINA (Pensando) > $'
CADENA_FIN: db 'Fin del juego$'
CADENA_GANA_IA: db 'Gana la IA$'
CADENA_GANA_JUGADOR: db 'Gana jugador$'