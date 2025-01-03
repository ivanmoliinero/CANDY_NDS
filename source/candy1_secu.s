@;=                                                               		=
@;=== candy1_secu.s: rutinas para detectar y elimnar secuencias 	    ===
@;=                                                             	  	=
@;=== Programador tarea 1C: eric.garcia@estudiants.urv.cat			    ===
@;=== Programador tarea 1D: eric.garcia@estudiants.urv.cat				===
@;=        

HORIZONTAL_ZONE = ROWS - 2
VERTICAL_ZONE = COLUMNS - 2

GEL_DOBLE_MASK = 0x10
GEL_SIMPLE_MASK = 0x08
GEL_GENERAL_MASK = 0x18

SECUENCIA_MIN = 3   

MAIN_BG = 0x06000000                                                		   	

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
		
	mov r3, #0 																	@; R3 -> índice
	mov r1, #0 																	@; R1 -> i
	.Lfor1:
		mov r2, #0 																@; R2 -> j
		.Lfor2:
			ldrb r5, [r0, r3]													@; R5 -> matriz_juego[i][j]
			tst r5, #GEL_MASK													@; BLOQUE VACÍO?
			beq .Lendif1
						
			mvn r6, r5															@; R6 -> ~R5
			tst r6, #GEL_MASK													@; BLOQUE SÓLIDO O HUECO?
			beq .Lendif1
			.Lif1:
				cmp r1, #HORIZONTAL_ZONE										@; i < ZONA HORIZONTAL ???
				blo .Lelse1
			.Lthen1:
				.Lif2:
					cmp r2, #VERTICAL_ZONE										@; j < ZONA VERTICAL ???
					bhs .Lendif1 												@; NO HAY MOVIMIENTO
				.Lthen2:
				
					@; MOVIMIENTO HORIZONTAL
					mov r4, r0													@; R4 -> [matriz_juego]
					mov r6, r3													@; R6 -> índice
					mov r3, #ESTE												@; R3 -> dirección
					bl cuenta_repeticiones
					cmp r0, #SECUENCIA_MIN										@; HAY SECUENCIA ???
					movhs r0, #1												@; RESULTADO = 1 -> FIN PROGRAMA
					bhs .Lend
					mov r0, r4													@; R0 -> [matriz_juego]
					mov r3, r6													@; R3 -> índice
					b .Lendif1
				.Lelse2:
				
					@; MOVIMIENTO VERTICAL
					mov r4, r0													@; R4 -> [matriz_juego]
					mov r6, r3													@; R6 -> índice
					mov r3, #SUR												@; R3 -> dirección
					bl cuenta_repeticiones
					cmp r0, #SECUENCIA_MIN										@; HAY SECUENCIA ???
					movhs r0, #1												@; RESULTADO = 1 -> FIN PROGRAMA
					bhs .Lend
					mov r0, r4													@; R0 -> [matriz_juego]
					mov r3, r6													@; R3 -> índice
					b .Lendif1
				.Lendif2:
			.Lelse1:
				cmp r2, #VERTICAL_ZONE											@; j ≥ ZONA VERTICAL ???
				bhs .Lelse2
				
				@; MOVIMIENTO VERTICAL Y HORIZONTAL
				mov r4, r0														@; R4 -> [matriz_juego]
				mov r6, r3														@; R6 -> índice
				mov r3, #ESTE													@; R3 -> dirección
				bl cuenta_repeticiones
				cmp r0, #SECUENCIA_MIN											@; HAY SECUENCIA?
				movhs r0, #1													@; RESULTADO = 1 -> FIN PROGRAMA
				bhs .Lend
				mov r0, r4														@; R0 -> [matriz_juego]
				mov r3, #SUR													@; R3 -> dirección
				bl cuenta_repeticiones
				cmp r0, #SECUENCIA_MIN											@; HAY SECUENCIA ???
				movhs r0, #1													@; RESULTADO = 1 -> FIN PROGRAMA
				bhs .Lend
				mov r0, r4														@; R0 -> [matriz_juego]
				mov r3, r6														@; R3 -> índice
			.Lendif1:
			add r3, #1															@; índice++
			add r2, #1															@; j++
			cmp r2, #COLUMNS													@; j < COLUMNS ???
			blo .Lfor2
		.Lendfor2:
			add r1, #1															@; i++
			cmp r1, #ROWS														@; i < ROWS ???
			blo .Lfor1
	.Lendfor1:
	mov r0, #0																	@; FIN DEL RECORRIDO -> RESULTADO = 0 -> FIN PROGRAMA
	.Lend:
		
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
		push {r0 - r10, lr}
		
		@;BUCLE PARA INICIALIZAR MATRIZ DE MARCAS
		mov r2, #0																@; R2 -> valor inicial
		mov r4, #0																@; R4 -> índice
		.Linicializa_marcas:	
		strb r2, [r1, r4]														@; matriz_juego[i][j] -> R2
		add r4, #1																@; index++
		cmp r4, #ELEMENTOS_MATRIZ												@; índice < índice_max ???														
		cmp r4, #ELEMENTOS_MATRIZ												@; índice < índice_max ???														
		blo .Linicializa_marcas
		
		@; LLAMADA A LAS RUTINAS DE SOPORTE
		bl marca_horizontales
		bl marca_verticales
		
		mov r4, #0 																@; R4 -> index
		mov r2, #0 																@; R2 -> i
		mov r2, #0 																@; R2 -> i
		.Lfor11:
			mov r3, #0 															@; R3 -> j
			.Lfor12:
				ldrb r5, [r1, r4]												@; R5 -> matriz_marcas[i][j]
				cmp r5, #0														@; matriz_marcas[i][j] != 0 ???
				beq .Lzero
				
				ldrb r6, [r0, r4]												@; R6 -> matriz_juego[i][j]
				
				tst r6, #GEL_GENERAL_MASK										@; GELATINA ???
				moveq r10, #0													@; R10 -> 0(POSICIÓN VACÍA)
				beq .Lelemento
				ldr r10, =update_gel
				mov r9, #1
				strb r9, [r10]													@; update_gel -> true
				
				tst r6, #GEL_SIMPLE_MASK										@; GELATINA_SIMPLE ? 0 : 8
				movne r10, #0
				moveq r10, #GEL_SIMPLE_MASK
				
				mov r9, r0	
				mov r7, r1
				mov r8, r2														@; GUARDAMOS VALORES EN REGISTROS AUXILIARES
				mov r0, #MAIN_BG												@; R0 -> [mapa_gelatinas]
				mov r1, r2
				mov r2, r3
				bl elimina_gelatina
				mov r0, r9
				mov r1, r7
				mov r2, r8														@; RECUPERAMOS VALORES ANTERIORES CON LOS REGISTROS AUXILIARES
				tst r9, #GEL_SIMPLE_MASK										@; GELATINA_SIMPLE ? 0 : 8
				ldr r6, =update_gel
				mov r9, #1
				strb r9, [r6]													@; update_gel -> true
				movne r6, #0
				moveq r6, #GEL_SIMPLE_MASK
				b .Lstore
				
				.Lelemento:
				mov r6, r0
				mov r7, r1
				mov r0, r2
				mov r1, r3
				bl elimina_elemento
				mov r0, r6
				mov r1, r7
				ldr r6, =update_spr
				mov r9, #1
				strb r9, [r6]													@; update_spr -> true
				ldr r6, =n_sprites
				ldrb r9, [r6]
				sub r9, #1
				strb r9, [r6]													@; n_sprites--
				mov r6, #0														@; R6 -> 0(POSICIÓN VACÍA)
				
				.Lstore:
				strb r10, [r0, r4]												@; matriz_juego[i][j] -> R10
				
				.Lzero:
				add r4, #1														@; índice++
				add r3, #1														@; j++
				cmp r3, #COLUMNS												@; j < COLUMNS ???
				blo .Lfor12
			.Lendfor12:
			add r2, #1															@; i++
			cmp r2, #ROWS														@; i < ROWS ???
			blo .Lfor11
		.Lendfor11:
		
		pop {r0 - r10, pc}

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
		
		mov r8, #1																@; R8 -> id
		mov r4, #0 																@; R4 -> índice
		mov r2, #0 																@; R2 -> i
		.Lfor3:
			mov r3, #0 															@; R3 -> j
			.Lfor4:
				ldrb r5, [r0, r4]												@; R5 -> matriz_juego[i][j]
				
				tst r5, #GEL_MASK												@; BLOQUE VACÍO?
				beq .Lendif3
				
				mvn r6, r5														@; R6 -> ~R5
				tst r6, #GEL_MASK												@; BLOQUE SÓLIDO O HUECO?
				beq .Lendif3
				
				.Lif3:
					cmp r3, #VERTICAL_ZONE										@; j ≥ ZONA VERTICAL ???
					bhs .Lendif3
					.Lthen3:
					mov r6, r0													@; R6 -> [matriz_juego]
					mov r7, r1													@; R7 -> [matriz_marcas]
					mov r1, r2													@; R1 -> i
					mov r2, r3													@; R2 -> j
					mov r3, #ESTE												@; R3 -> dirección
					bl cuenta_repeticiones
					
					@; EVALUAR CONDICIONALES PARA GUARDAR VALORES EN LA MATRIZ DE MARCAS
					cmp r0, #SECUENCIA_MIN										@; R0 ≥ 3 ???
					movhs r5, r0												@; R5 -> secuencia
					mov r0, r6													@; R0 -> [matriz_juego]
					mov r3, r2													@; R3 -> j
					mov r2, r1													@; R2 -> i
					mov r1, r7													@; R1 -> [matriz_marcas]
					blo .Lendif3
					
					@; BUCLE PARA IMPRIMIR EN LA MATRIZ TEMPORAL LA SECUENCIA
					mov r6, #0													@;  R6 -> índice_temporal
					.Lfor5:
						strb r8, [r1, r4]										@; matriz_marcas[i][j] -> id
						add r4, #1												@; índice++
						
						add r3, #1												@; j++
						cmp r3, #COLUMNS										@; j < COLUMNS ???
						blo .Lcontinue												
						
						add r2, #1												@; i++		
						cmp r2, #ROWS											@; i < ROWS ???
						movlo r3, #0 
						bhs .Lendfor3
						
						.Lcontinue:
						add r6, #1												@; índice_temporal++
						cmp r6, r5												@; índice_temporal < secuencia ???
						blo .Lfor5
					.Lendfor5:
					add r8, #1													@; id++
					b .Lfor4
				.Lendif3:
				add r4, #1														@; índice++
				add r3, #1														@; j++
				cmp r3, #COLUMNS												@; j < COLUMNS ???
				blo .Lfor4
			.Lendfor4:
			add r2, #1															@; i++
			cmp r2, #ROWS														@; i < ROWS ???
			blo .Lfor3
		.Lendfor3:
		ldrb r0, =num_sec														@; R0 -> [num_sec]
		strb r8, [r0]															@; num_sec -> id
		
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
		
		ldrb r8, =num_sec														@; R8 -> [num_sec]
		ldrb r8, [r8]															@; R8 -> num_sec
		mov r4, #0 																@; R4 -> index
		mov r3, #0 																@; R3 -> j
		.Lfor7:
			mov r2, #0 															@; R2 -> i
			mov r4, r3															@; R4 -> j
			.Lfor6:
				ldrb r5, [r0, r4]												@; R5 -> matriz_juego[i][j]
				
				tst r5, #GEL_MASK												@; BLOQUE VACÍO?
				beq .Lendif4
				
				mvn r6, r5														@; R6 -> ~R5
				tst r6, #GEL_MASK												@; BLOQUE SÓLIDO O HUECO?
				beq .Lendif4
				
				.Lif4:
					cmp r2, #HORIZONTAL_ZONE									@; i ≥ ZONA HORIZONTAL ???
					bhs .Lendif4
					.Lthen4:
					mov r6, r0													@; R6 -> [matriz_juego]
					mov r7, r1													@; R7 -> [matriz_marcas]
					mov r1, r2													@; R1 -> i
					mov r2, r3													@; R2 -> j
					mov r3, #SUR												@; R3 -> dirección
					bl cuenta_repeticiones
					
					@; EVALUAR CONDICIONES PARA GUARDAR VALORES EN LA MATRIZ DE MARCAS
					cmp r0, #SECUENCIA_MIN										@; R0 ≥ 3 ???
					movhs r5, r0												@; R5 -> secuencia
					mov r0, r6													@; R0 -> [matriz_juego]
					mov r3, r2													@; R3 -> j
					mov r2, r1													@; R2 -> i
					mov r1, r7													@; R1 -> [matriz_marcas]
					blo .Lendif4
					
					@;BUCLE DE COMPROBACION DE CRUCES
					mov r6, #0													@; R6 -> índice_temporal
					mov r7, r4													@; R7 -> índice
					.Lfor9:
						ldrb r9, [r1, r7]										@; R9 -> matriz_marcas[i][j]
						add r7, #COLUMNS										@; índice++ (debido al recorrido vertical aumentamos con COLUMNS)
						cmp r9, #0												@; matriz_marcas[i][j] != 0 ???
						bne .Lnext
						
						add r6, #1												@; índice_temporal++
						cmp r6, r5												@; índice_temporal < secuencia ???
						blo .Lfor9
					.Lendfor9:
					
					@; BUCLE PARA IMPRIMIR EN LA MATRIZ TEMPORAL LA SECUENCIA EN CASO DE QUE NO HAYA CRUCE
					mov r6, #0													@; R6 -> índice_temporal
					.Lfor8:
						strb r8, [r1, r4]										@; matriz_marcas[i][j] -> id
						
						add r4, #COLUMNS										@; índice++ (debido al recorrido vertical aumentamos con COLUMNS)
						add r2, #1												@; i++						
						cmp r2, #ROWS											@; i < ROWS ???
						blo .Lcontinue1
						
						add r3, #1												@; j++
						cmp r3, #COLUMNS										@; j < COLUMNS ???
						movlo r2, #0 											@; SALTO DE FILA
						movlo r4, r3											@; R4 -> j
						bhs .Lendfor7
						
						.Lcontinue1:
						add r6, #1												@; índice_temporal++
						cmp r6, r5												@; índice_temporal < secuencia ???
						blo .Lfor8
					.Lendfor8:
					add r8, #1													@; id++
					b .Lfor6
					
					@; BUCLE PARA IMPRIMIR EN LA MATRIZ TEMPORAL LA SECUENCIA EN CASO DE QUE HAYA CRUCE
					.Lnext:
					mov r6, #0													@; R6 -> índice_temporal
					.Lfor10:
						strb r9, [r1, r4]										@; matriz_marcas[i][j] -> id(guardado del cruce)
						
						add r4, #COLUMNS										@; índice++ (debido al recorrido vertical aumentamos con COLUMNS)
						add r2, #1												@; i++		
						cmp r2, #ROWS											@; i < ROWS ???
						blo .Lcontinue2
						
						add r3, #1												@; j++							
						cmp r3, #COLUMNS										@; j < COLUMNS ???
						movlo r2, #0											@; SALTO DE FILA
						movlo r4, r3 											@; R4 -> j
						bhs .Lendfor7
						
						.Lcontinue2:
						add r6, #1												@; índice_temporal++
						cmp r6, r5												@; índice_temporal < secuencia ???
						blo .Lfor10
					.Lendfor10:
					b .Lfor6
				.Lendif4:
				add r4, #COLUMNS												@; índice++ (debido al recorrido vertical aumentamos con COLUMNS)
				add r2, #1														@; i++
				cmp r2, #ROWS													@; i < ROWS ???
				blo .Lfor6
			.Lendfor6:
			add r3, #1															@; j++
			cmp r3, #COLUMNS													@; j < COLUMNS ???
			blo .Lfor7
		.Lendfor7:
		
		pop {r0 - r9, pc}
	
.end
