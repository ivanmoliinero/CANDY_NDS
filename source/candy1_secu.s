@;=                                                               		=
@;=== candy1_secu.s: rutinas para detectar y elimnar secuencias 	    ===
@;=                                                             	  	=
@;=== Programador tarea 1C: eric.garcia@estudiants.urv.cat			    ===
@;=== Programador tarea 1D: eric.garcia@estudiants.urv.cat				===
@;=                                                           		   	=

MAX_ELEM = COLUMNS * ROWS
HORIZONTAL_ZONE = ROWS - 2
VERTICAL_ZONE = COLUMNS - 2

.include "candy1_incl.i"

@;-- .bss. variables (globales) no inicializadas ---
.bss
@; número de secuencia: se utiliza para generar números de secuencia únicos,
@;	(ver rutinas marcar_horizontales() y marcar_verticales()) 
	num_sec:	.space 1

@;-- .text. código de las rutinas ---
.text	
		.align 2
		.arm

@;TAREA 1C;
@; hay_secuencia(*matriz): rutina para detectar si existe, por lo menos, una
@;	secuencia de tres elementos iguales consecutivos, en horizontal o en
@;	vertical, incluyendo elementos en gelatinas simples y dobles.
@;	Restricciones:
@;		* para detectar secuencias se invocará la rutina cuenta_repeticiones()
@;			(ver fichero 'candy1_move.s')
@;	Parámetros:
@;		R0 = dirección base de la matriz de juego
@;	Resultado:
@;		R0 = 1 si hay una secuencia, 0 en otro caso
	.global hay_secuencia
hay_secuencia:
	push {r1 - r6, lr}
		
	mov r3, #0 																@; Inicializamos el indice
	.Lwhile:
		cmp r3, #MAX_ELEM														@; En caso de hacer totalmente el recorrido, acabamos programa
		movhs r0, #0
		bhs .Lendwhile
		mov r1, #0 																@; Inicializamos valor de i a 0
		.Lfor1:
			mov r2, #0 															@; Inicializamos valor de j a 0
			.Lfor2:
				ldrb r5, [r0, r3]
				.Lifblocs:
					tst r5, #BLOCK_MASK													@; Comprovamos si es un bloque de tipo vacio mediante la máscara
					beq .Lendifblocs
						
					mvn r6, r5														@; Negamos el valor para poder hacer uso de la misma máscara
					tst r6, #BLOCK_MASK													@; Comprovamos si es un bloque sólido o un hueco
					beq .Lendifblocs
					.Lif1:
						cmp r1, #HORIZONTAL_ZONE														@; Comprovamos el primer sector en el que nos encontramos
						blo .Lelse1
					.Lthen1:
						.Lif2:
							cmp r2, #VERTICAL_ZONE
							bhs .Lendifblocs @; NO MOVIMIENTO
						.Lthen2:
							@; MOVIMIENTO HORIZONTAL
							mov r4, r0													@; Guardamos la direccion de la matriz
							mov r6, r3													@; Guardamos el indice
							mov r3, #ESTE												@; Assignamos la dirección
							bl cuenta_repeticiones
							cmp r0, #SECUENCIA_MIN
							movhs r0, #1
							bhs .Lendwhile
							mov r0, r4													@; Guardamos en otra vez la direccion de la matriz en el registro original
							mov r3, r6													@; Recuperamos el valor del indice
							b .Lendifblocs
						.Lelse2:
							@; MOVIMIENTO VERTICAL
							mov r4, r0													@; Guardamos la direccion de la matriz
							mov r6, r3													@; Guardamos el indice
							mov r3, #SUR												@; Assignamos la dirección
							bl cuenta_repeticiones
							cmp r0, #SECUENCIA_MIN
							movhs r0, #1
							bhs .Lendwhile
							mov r0, r4													@; Guardamos en otra vez la direccion de la matriz en el registro original
							mov r3, r6													@; Recuperamos el valor del indice
							b .Lendifblocs
						.Lendif2:
					.Lelse1:
						cmp r2, #VERTICAL_ZONE
						bhs .Lelse2
						@; MOVIMIENTO VERTICAL Y HORIZONTAL
						mov r4, r0														@; Guardamos la direccion de la matriz
						mov r6, r3														@; Guardamos el indice
						mov r3, #ESTE													@; Assignamos la dirección
						bl cuenta_repeticiones
						cmp r0, #SECUENCIA_MIN
						movhs r0, #1
						bhs .Lendwhile
						mov r0, r4
						mov r3, #SUR
						bl cuenta_repeticiones
						cmp r0, #SECUENCIA_MIN
						movhs r0, #1
						bhs .Lendwhile
						mov r0, r4														@; Guardamos en otra vez la direccion de la matriz en el registro original
						mov r3, r6														@; Recuperamos el valor del indice
					.Lendif1:
				.Lendifblocs:
					add r3, #1
					add r2, #1
					cmp r2, #COLUMNS
					blo .Lfor2
			.Lendfor2:
				add r1, #1
				cmp r1, #ROWS
				blo .Lfor1
		.Lendfor1:
		b .Lwhile
	.Lendwhile:
		
	pop {r1 - r6, pc}

@;TAREA 1D;
@; elimina_secuencias(*matriz, *marcas): rutina para eliminar todas las
@;	secuencias de 3 o más elementos repetidos consecutivamente en horizontal,
@;	vertical o cruzados, así como para reducir el nivel de gelatina en caso
@;	de que alguna casilla se encuentre en dicho modo; 
@;	además, la rutina marca todos los conjuntos de secuencias sobre una matriz
@;	de marcas que se pasa por referencia, utilizando un identificador único para
@;	cada conjunto de secuencias (el resto de las posiciones se inicializan a 0). 
@;	Parámetros:
@;		R0 = dirección base de la matriz de juego
@;		R1 = dirección de la matriz de marcas
	.global elimina_secuencias
elimina_secuencias:
		push {r0 - r6, lr}
		
		@; LLAMADA A LAS RUTINAS DE SOPORTE
		bl marca_horizontales
		bl marca_verticales
		
		mov r4, #0 																@; index -> 0
		mov r2, #0 																@; i -> 0
		.Lfor11:
			mov r3, #0 															@; j -> 0
			.Lfor12:
			@; CUERPO DEL  BUCLE
			ldrb r5, [r1, r4]													@; R5 -> matriz_marcas[i][j]
			cmp r5, #0
			beq .Lzero
			
			ldrb r6, [r0, r4]													@; Guardamos el valor de la matriz de juego en la posición actual
			
			tst r6, #GEL_MASK													@; Comprobamos si es gelatina doble
			movne r6, #GELATINA													@; Si lo es movemos el valor 8(gelatina simple vacía)
			bne .Lgelatina
			
			mov r6, #0															@; En caso de elemento básico o gelatina simple ponemos el valor 0
			
			.Lgelatina:
			strb r6, [r0, r4]													@; Cargamos el valor en la matriz de juego
			
			@; INCREMENTOS Y CONTROL DE POSICIÓN
			.Lzero:
			add r4, #1															@; index++
			add r3, #1															@; j++
			cmp r3, #COLUMNS
			blo .Lfor12
			.Lendfor12:
			add r2, #1															@; i++
			cmp r2, #ROWS
			blo .Lfor11
		.Lendfor11:
		
		pop {r0 - r6, pc}

@;:::RUTINAS DE SOPORTE:::


@; marca_horizontales(mat): rutina para marcar todas las secuencias de 3 o más
@;	elementos repetidos consecutivamente en horizontal, con un número identifi-
@;	cativo diferente para cada secuencia, que empezará siempre por 1 y se irá
@;	incrementando para cada nueva secuencia, y cuyo último valor se guardará en
@;	la variable global num_sec; las marcas se guardarán en la matriz que se
@;	pasa por parámetro mat[][] (por referencia).
@;	Restricciones:
@;		* se supone que la matriz mat[][] está toda a ceros
@;		* para detectar secuencias se invocará la rutina cuenta_repeticiones()
@;			(ver fichero 'candy1_move.s')
@;	Parámetros:
@;		R0 = dirección base de la matriz de juego
@;		R1 = dirección de la matriz de marcas

marca_horizontales:
		push {r0 - r8, lr}
		
		mov r8, #1																@; id -> 1
		mov r4, #0 																@; index -> 0
		mov r2, #0 																@; i -> 0
		.Lfor3:
			mov r3, #0 															@; j -> 0
			.Lfor4:
				ldrb r5, [r0, r4]												@; R5 -> mat[i][j]
				
				tst r5, #BLOCK_MASK												@; Comprovamos si es un bloque de tipo vacio mediante la máscara
				beq .Lendif3
				
				mvn r6, r5														@; Negamos el valor para poder hacer uso de la misma máscara
				tst r6, #BLOCK_MASK												@; Comprovamos si es un bloque sólido o un hueco
				beq .Lendif3
				
				.Lif3:
				cmp r3, #VERTICAL_ZONE											@; Comprovamos la posicion para evitar la zona vertical
				bhs .Lendif3
				.Lthen3:
				mov r6, r0														@; Guardamos las direcciones de las matrices
				mov r7, r1
				mov r1, r2														@; Preparamos los parámetros para la llamada a la función
				mov r2, r3
				mov r3, #ESTE
				bl cuenta_repeticiones
				@; EVALUAR CONDICIONALES PARA GUARDAR VALORES EN LA MATRIZ DE MARCAS
				cmp r0, #SECUENCIA_MIN
				movhs r5, r0													@; Recuperamos los parámetros en sus posiciones originales
				mov r0, r6
				mov r3, r2
				mov r2, r1
				mov r1, r7
				blo .Lendif3
				@; BUCLE PARA IMPRIMIR EN LA MATRIZ TEMPORAL LA SECUENCIA
				mov r6, #0
				.Lfor5:
					strb r8, [r1, r4]											@; Actualizamos recorrido de la matriz (filas y columnas) a medida que se guarda la información
					add r4, #1
					
					add r3, #1													
					cmp r3, #COLUMNS
					blo .Lcontinue												@; En caso de no tener que incrementar el número de fila continuamos
					
					add r2, #1													
					cmp r2, #ROWS
					movlo r3, #0 
					bhs .Lendfor3
					
					.Lcontinue:
					add r6, #1
					cmp r6, r5
					blo .Lfor5
				.Lendfor5:
				add r8, #1
				b .Lfor4
				.Lendif3:
				add r4, #1														@; index++
				add r3, #1														@; j++
				cmp r3, #COLUMNS
				blo .Lfor4
			.Lendfor4:
			add r2, #1															@; i++
			cmp r2, #ROWS
			blo .Lfor3
		.Lendfor3:
		ldrb r0, =num_sec														@; Guardamos en la direccion de memória indicada el valor actual del id
		strb r8, [r0]
		
		pop {r0 - r8, pc}

@; marca_verticales(mat): rutina para marcar todas las secuencias de 3 o más
@;	elementos repetidos consecutivamente en vertical, con un número identifi-
@;	cativo diferente para cada secuencia, que seguirá al último valor almacenado
@;	en la variable global num_sec; las marcas se guardarán en la matriz que se
@;	pasa por parámetro mat[][] (por referencia);
@;	sin embargo, habrá que preservar los identificadores de las secuencias
@;	horizontales que intersecten con las secuencias verticales, que se habrán
@;	almacenado en la matriz de referencia con la rutina anterior.
@;	Restricciones:
@;		* se supone que la matriz mat[][] está marcada con los identificadores
@;			de las secuencias horizontales
@;		* la variable num_sec contendrá el siguiente identificador (>=1)
@;		* para detectar secuencias se invocará la rutina cuenta_repeticiones()
@;			(ver fichero 'candy1_move.s')
@;	Parámetros:
@;		R0 = dirección base de la matriz de juego
@;		R1 = dirección de la matriz de marcas

marca_verticales:
		push {r0 - r9, lr}
		
		ldrb r8, =num_sec														@; id -> último id guardado en horizontales
		ldrb r8, [r8]
		mov r4, #0 																@; index -> 0
		mov r3, #0 																@; j -> 0
		.Lfor7:
			mov r2, #0 															@; i -> 0
			mov r4, r3															@; index -> j
			.Lfor6:
				ldrb r5, [r0, r4]												@; R5 -> mat[i][j]
				
				tst r5, #BLOCK_MASK												@; Comprovamos si es un bloque de tipo vacio mediante la máscara
				beq .Lendif4
				
				mvn r6, r5														@; Negamos el valor para poder hacer uso de la misma máscara
				tst r6, #BLOCK_MASK												@; Comprovamos si es un bloque sólido o un hueco
				beq .Lendif4
				
				.Lif4:
				cmp r2, #HORIZONTAL_ZONE										@; Comprovamos la posicion para evitar la zona vertical
				bhs .Lendif4
				.Lthen4:
				mov r6, r0														@; Guardamos las direcciones de las matrices
				mov r7, r1
				mov r1, r2														@; Preparamos los parámetros para la llamada a la función
				mov r2, r3
				mov r3, #SUR
				bl cuenta_repeticiones
				@; EVALUAR CONDICIONES PARA GUARDAR VALORES EN LA MATRIZ DE MARCAS
				cmp r0, #SECUENCIA_MIN
				movhs r5, r0													@; Recuperamos los parámetros en sus posiciones originales
				mov r0, r6
				mov r3, r2
				mov r2, r1
				mov r1, r7
				blo .Lendif4
				@;BUCLE DE COMPROBACION DE CRUCES
				mov r6, #0
				mov r7, r4
				.Lfor9:
				ldrb r9, [r1, r7]
				add r7, #COLUMNS
				cmp r9, #0														@; Comprobamos si en la matriz de marcas tenemos algún cruce de secuencias
				bne .Lnext
				
				add r6, #1
				cmp r6, r5
				blo .Lfor9
				
				.Lendfor9:
				@; BUCLE PARA IMPRIMIR EN LA MATRIZ TEMPORAL LA SECUENCIA EN CASO DE QUE NO HAYA CRUCE
				mov r6, #0
				.Lfor8:
					strb r8, [r1, r4]
					
					add r4, #COLUMNS											@; Actualizamos el índice para saltar a la siguiente fila
					add r2, #1													@; Actualizamos recorrido de la matriz (filas y columnas) a medida que se guarda la información						
					cmp r2, #ROWS
					blo .Lcontinue1
					
					add r3, #1													
					cmp r3, #COLUMNS
					movlo r2, #0 
					movlo r4, r3
					bhs .Lendfor7
					
					.Lcontinue1:
					add r6, #1
					cmp r6, r5
					blo .Lfor8
				.Lendfor8:
				add r8, #1
				b .Lfor6
				@; BUCLE PARA IMPRIMIR EN LA MATRIZ TEMPORAL LA SECUENCIA EN CASO DE QUE HAYA CRUCE
				.Lnext:
				mov r6, #0
				.Lfor10:
				strb r9, [r1, r4]
					
					add r4, #COLUMNS											@; Actualizamos el índice para saltar a la siguiente fila
					add r2, #1													@; Actualizamos recorrido de la matriz (filas y columnas) a medida que se guarda la información
					cmp r2, #ROWS	
					blo .Lcontinue2
					
					add r3, #1													
					cmp r3, #COLUMNS
					movlo r2, #0
					movlo r4, r3 
					bhs .Lendfor7
					
					.Lcontinue2:
					add r6, #1
					cmp r6, r5
					blo .Lfor10
				.Lendfor10:
				b .Lfor6
				.Lendif4:
				add r4, #COLUMNS												@; index++
				add r2, #1														@; i++
				cmp r2, #ROWS
				blo .Lfor6
			.Lendfor6:
			add r3, #1															@; j++
			cmp r3, #COLUMNS
			blo .Lfor7
		.Lendfor7:
		
		pop {r0 - r9, pc}
		
.end