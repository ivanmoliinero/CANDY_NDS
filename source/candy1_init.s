@;=                                                          	     	=
@;=== candy1_init.s: rutinas para inicializar la matriz de juego	  ===
@;=                                                           	    	=

@;=== Programador tarea 1A: javimejias.mejias@estudiants.urv.cat		===
@;=== Programador tarea 1B: javimejias.mejias@estudiants.urv.cat		===
@;=                                                       	        	=



.include "candy1_incl.i"

@;-- .bss. variables (globales) no inicializadas ---
.bss
		.align 2
@; matrices de recombinación: matrices de soporte para generar una nueva matriz
@;	de juego recombinando los elementos de la matriz original.
	mat_recomb1:	.space ROWS*COLUMNS
	mat_recomb2:	.space ROWS*COLUMNS



@;-- .text. código de las rutinas ---
.text	
		.align 2
		.arm



@;TAREA 1A;
@; inicializa_matriz(*matriz, num_mapa): rutina para inicializar la matriz de
@;	juego, primero cargando el mapa de configuración indicado por parámetro (a
@;	obtener de la variable global mapas[][][]) y después cargando las posiciones
@;	libres (valor 0) o las posiciones de gelatina (valores 8 o 16) con valores
@;	aleatorios entre 1 y 6 (+8 o +16, para gelatinas)
@;	Restricciones:
@;		* para obtener elementos de forma aleatoria se invocará la rutina
@;			mod_random()
@;		* para evitar generar secuencias se invocará la rutina
@;			cuenta_repeticiones() (ver fichero 'candy1_move.s')
@;	Parámetros:
@;		R0 = dirección base de la matriz de juego
@;		R1 = número de mapa de configuración
	.global inicializa_matriz
inicializa_matriz:
		push {r0-r7, lr}			@;guardar registros utilizados + link register

		@; registers (start) ++++
		@;
		@; r0 -> game_matrix
		@; r1 -> n_map_config
		@;
		@; registers (end)   ----

		mov r2, #ELEMENTOS_MATRIZ
		mul r3, r2, r1 @; r3 = matrix size (bytes) * index

		ldr r2, =mapas @; direccion de mapas

		add r4, r2, r3 @; r2 = mapas + matrix size (bytes) * index

		mov r5, r0 @; r5 = matriz de juego

		@; registers (start) ++++
		@;
		@; r1 -> rows
		@; r2 -> cols
		@; r3 -> orientation
		@; r4 -> config_matrix
		@; r5 -> game_matrix
		@; r6 -> offset_bytes
		@; r7 -> actual cell value
		@;
		@; registers (end)   ----

		mov r6, #0

		@; for (r1 = 0; r1 < ROWS; r1++) (start) ++++
		mov r1, #0
		.L_for_rows:
		@;
			@; for (r2 = 0; r2 < COLUMNS; r2++) (start) ++++
			mov r2, #0
			.L_for_cols:
			@;
			
			@; valor de la casella config_matrix[r1][r2]
			ldrb r7, [r4, r6]

			@; si (r7 no esta en {0, 8, 16}, es un objecto fijo, entonces se copia de forma literal)
			@; 10000 | 01000 | 00000 -> si incluimos el caso 11000 (fuera del rango de valores de los bloques)
			@; entonces con karnaugth obtenemos que si xx000 -> L_if_repetitions_hs_3
			@; cmp r7, #0
			@; beq .L_if_repetitions_hs_3
			@; cmp r7, #8
			@; beq .L_if_repetitions_hs_3
			@; cmp r7, #16
			@; bne .L_else_object_type

			tst r7, #0b00111 @; r7 =? xx000
			bne .L_else_object_type @; si r7 & 00111 != 00000 no esta en el conjunto {0, 8, 16}
			@; if (r7 en {0, 8, 16})
			@; {
				.L_if_repetitions_hs_3:

				@; call mod_random(n = r0)
				mov r0, #6
				bl mod_random @; -> r0 [0 - 5]

				add r0, #1 @; entonces el rango es [1 - 6]
				add r0, r7 @; r0 = [1 - 6] + r7

				strb r0, [r5, r6] @; matriz_de_juego[r1][r2] = r0

				@; if (r1 >= 2)
				cmp r1, #2
				blo .L_if_rows_2_end
				@; {
					@; call cuenta_repeticiones(game_matrix, r1, r2, 3))
					mov r0, r5
					mov r3, #NORTE @; orientation = North
					
					bl cuenta_repeticiones

					@; if (cuenta_repeticiones(game_matrix, r1, r2, 3) >= 3) {
					cmp r0, #3
					blo .L_if_rows_2_end
					@; {
						b .L_if_repetitions_hs_3
					@; }

				.L_if_rows_2_end:
				@; }

				@; if (r2 >= 2)
				cmp r2, #2
				blo .L_if_cols_2_end
				@; {
					@; call cuenta_repeticiones(game_matrix, r1, r2, 2))
					mov r0, r5
					mov r3, #OESTE @; orientation = West
					
					bl cuenta_repeticiones

					@; if (cuenta_repeticiones(game_matrix, r1, r2, 2) >= 3) {
					cmp r0, #3
					blo .L_if_cols_2_end
					@; {
						b .L_if_repetitions_hs_3
					@; }
				.L_if_cols_2_end:
				@; }

			b .L_endif_object_type @; bloque "else" tiene que omitirse si el bloque "if" se ha ejecutado
			@; }

			.L_else_object_type:
			@; else {
				@; objecto fijo
				strb r7, [r5, r6] @; game_matrix[r1][r2] = config_matrix[r1][r2] = r7
			@; }

			.L_endif_object_type:

			add r6, #1 @; actual address + 1 byte
			@;
			add r2, #1
			cmp r2, #COLUMNS
			blo .L_for_cols
			@; for (r2 = 0; r2 < COLUMNS; r2++) (end)   ----
		@;
		add r1, #1
		cmp r1, #ROWS
		blo .L_for_rows
		@; for (r1 = 0; r1 < ROWS; r1++) (end)   ----

		pop {r0-r7, pc}			@;recuperar registros y retornar al invocador


@;TAREA 1B;
@; recombina_elementos(*matriz): rutina para generar una nueva matriz de juego
@;	mediante la reubicación de los elementos de la matriz original, para crear
@;	nuevas jugadas.
@;	Inicialmente se copiará la matriz original en mat_recomb1[][], para luego ir
@;	escogiendo elementos de forma aleatoria y colocándolos en mat_recomb2[][],
@;	conservando las marcas de gelatina.
@;	Restricciones:
@;		* para obtener elementos de forma aleatoria se invocará la rutina
@;			mod_random()
@;		* para evitar generar secuencias se invocará la rutina
@;			cuenta_repeticiones() (ver fichero 'candy1_move.s')
@;		* para determinar si existen combinaciones en la nueva matriz, se
@;			invocará la rutina hay_combinacion() (ver fichero 'candy1_comb.s')
@;		* se puede asumir que siempre existirá una recombinación sin secuencias
@;			y con posibles combinaciones
@;	Parámetros:
@;		R0 = dirección base de la matriz de juego
	.global recombina_elementos	@; TOTEST
recombina_elementos:
		push {r0-r12, lr}

		mov r4, r0 @; r4 = matriz de juego
		ldr r5, =mat_recomb1
		ldr r6, =mat_recomb2

		@; registers (start) ++++
		@;
		@; r1 -> fila
		@; r2 -> columna
		@; r4 -> matriz de juego
		@; r5 -> mat_recomb1
		@; r6 -> mat_recomb2
		@; r7 -> offset index (bytes)
		@;
		@; registers (end)   ----

		@; copiar la matriz de juego en mat_recomb1 (modificando ciertos bloques) i en mat_recomb2(de forma literal)
		@; no se utilitzara la funcion de soporte (candy1_sopo.c) para la mat_recomb2, ya que de esta forma aprovechamos
		@; un solo recorrido de la matriz de juego para copiar el contenido en las dos matrices a la vez (mat_recomb 1 i 2)

		.L_reinicio_de_recombinacion:

		mov r7, #0
		
		@; for (r1 = 0; r1 < ROWS; r1++) (start) ++++
		mov r1, #0
		.L_for_rows2:
		@;
			@; for (r2 = 0; r2 < COLUMNS; r2++) (start) ++++
			mov r2, #0
			.L_for_cols2:
			@;

				ldrb r8, [r4, r7] @; r8 = *(matriz_de_juego + r7) = matriz_de_juego[r1][r2]
				strb r8, [r6, r7] @; mat_recomb2[r1][r2] = matriz_de_juego[r1][r2]

				@; si (BLOQUE_SOLIDO || HUECO || GELATINA_SIMPLE || GELATINA_DOBLE)
				@; mat_recomb1[r1][r2] = 0
				@; intento de optimizacion (start) ++++
				@;
				@; 00111 | 01111 | 01000 | 10000 
				@; podemos combinar la comparacion de 00111 | 01111, en una sola instruccion,
				@; si incluimos los valores 11111 y 10111 que son casos imposibles,
				@; entonces nos quedaria (r8 =? xx111)
				@; mvn r8, r8
				@; @; (r8 =? xx000)
				@; tst r8, #0b00111
				@; beq .L_if_to_0
				@; mvn r8, r8
				@;
				@; como resulta en el mismo numero de operaciones que las instrucciones actuales del código
				@; 	no se ha implementado
				@; intento de optimizacion (end)   ----
				cmp r8, #BLOQUE_SOLIDO
				beq .L_if_to_0
				cmp r8, #HUECO
				beq .L_if_to_0
				cmp r8, #GELATINA_SIMPLE
				beq .L_if_to_0
				cmp r8, #GELATINA_DOBLE
				bne .L_else_to_0

				.L_if_to_0:
					@; elemento actual = 0
					mov r8, #0
					b .L_endif_to_0

				.L_else_to_0:
					@; transformar a código básico (quitar gelatina)
					and r8, #GEL_MASK

				.L_endif_to_0:

				strb r8, [r5, r7] @; mat_recomb1[r1][r2] = elemento_actual & GEL_MASK

				add r7, #1
			@;
			add r2, #1
			cmp r2, #COLUMNS
			blo .L_for_cols2
			@; for (r2 = 0; r2 < COLUMNS; r2++) (end)   ----
		@;
		add r1, #1
		cmp r1, #ROWS
		blo .L_for_rows2
		@; for (r1 = 0; r1 < ROWS; r1++) (end)   ----

		@; en este punto tenemos preparadas mat_recomb (1 i 2)

		mov r7, #0

		@; for (r1 = 0; r1 < ROWS; r1++) (start) ++++
		mov r1, #0
		.L_for_rows3:
		@;
			@; for (r2 = 0; r2 < COLUMNS; r2++) (start) ++++
			mov r2, #0
			.L_for_cols3:
			@;
				ldrb r8, [r4, r7] @; elemento actual matriz de juego

				@; si (BLOQUE_SOLIDO || HUECO || VACIO)
				@; ignorar posicion
				cmp r8, #BLOQUE_SOLIDO
				beq .L_endif_ignorar_posicion
				cmp r8, #HUECO
				beq .L_endif_ignorar_posicion
				tst r8, #GEL_MASK
				beq .L_endif_ignorar_posicion

				@; si no
				@; obtener un elemento != 0 de la mat_recomb1
				@; esto se conseguira haciendo una busqueda de un elemento que cumpla esta condicion
				@; pero empezando desde un indice aleatorio, todo ello para evitar entrar en un bucle (poco probable)
				@; en el que se tarde demasiado en encontrar dicha posicion

				@; En el manual de la practica, se especifica que se debe adaptar el algoritmo,
				@; para que en caso de que los ultimos elementos no sean insertables
				@; en mat_recomb2 (debido a que generen una secuencia (norte || oeste)),
				@; se reinicie el proceso de recombinacion desde el primer paso
				@; Para la deteccion de estos casos se propone añadir un contador, que contabiliza
				@; el número de intentos realizados para la inserción en la posición actual
				@; 1. El contador se configura con un número razonable
				@; 2. Por cada vez que se entra en el bucle de la etiqueta .L_buscar_elemento_no_0,
				@; 	se decrementa en 1 el contador
				@; 3. El proceso de seleccion del elemento de la mat_recomb1 és por defecto aleaorio,
				@; 	en caso de que el contador sea 0, no será este el proceso de seleccion.
				@; 4. Proceso de selección determinista. Este tiene como objetivo determinar si es posible
				@; 	la inserción de algún elemento de mat_recomb1, en la posició actual para mat_recomb2.
				@; 	Para ello se detecta que direcciones (norte, oeste), pueden provocar una secuencia con la inserción
				@; 	del nuevo elemento.
				@; 5. Se escribe un 0 en mat_recomb2[r1][r2]
				@; 6. Se detecta una posible secuencia en direccion norte (cuenta_repeticiones(mat_recomb2, r1, r2, NORTE) == 2)
				@; 	Se añade un 0b1 a un registro
				@; 7. Se detecta una posible secuencia en direccion oeste (cuenta_repeticiones(mat_recomb2, r1, r2, OESTE) == 2)
				@; 	Se añade un 0b01 a un registro
				@; 8. registro == 0b1 (secuencia hacia el norte)
				@;	Se hace una búsqueda sobre mat_recomb1, para encontrar un elemento que cumpla 
				@; 	(elemento != 0) && (elemento != mat_recomb2[r1 - 1][r2])
				@; 9. Contador == 0b01 (secuencia hacia el oeste)
				@;	Se hace una búsqueda sobre mat_recomb1, para encontrar un elemento que cumpla 
				@; 	(elemento != 0) && (elemento != mat_recomb2[r1][r2 - 1])
				@; 10. Contador == 0b11 (secuencia hacia el norte i el oeste)
				@;	Se hace una búsqueda sobre mat_recomb1, para encontrar un elemento que cumpla 
				@; 	(elemento != 0) && (elemento != mat_recomb2[r1 - 1][r2]) && (elemento != mat_recomb2[r1][r2 - 1])
				@; 11. Si el elemento se encuentra, se guarda el elemento en mat_recomb2[r1][r2] i se pone a 0 en mat_recomb1.
				@; 	Después de este proceso, ya no hace falta comprovar de nuevo si genera secuencias, dado que el algoritmo
				@; 	asegura esta condición
				@; 12. Si el elemento no se encuentra, quiere decir que no existe un elemento disponible de mat_recomb1, que pueda
				@; 	insertarse en mat_recomb2 sin generar secuencias, en este punto se debe realizar la recombinacion de nuevo desde
				@; 	el principio

				mov r11, #6 @; se aceptan (r11 - 1) intentos fallidos de insercion con secuencia generada

				.L_buscar_elemento_no_0:
					sub r11, #1 @; queda un intento menos

					cmp r11, #0
					@; si (r11 == 0) Se realiza el proceso de busqueda determinista
					beq .L_proceso_determinista

					@; registers (start) ++++
					@;
					@; r1 -> fila
					@; r2 -> columna
					@; r3 -> parametro 3 (orientacion), para la funcion cuenta_repeticiones
					@; r4 -> matriz de juego
					@; r5 -> mat_recomb1
					@; r6 -> mat_recomb2
					@; r7 -> offset index (bytes)
					@; r8 -> elemento actual matriz de juego
					@; r9 -> valor != 0 de mat_recomb1
					@; r10 -> indice del cual se ha obtenido r9 en mat_recomb1
					@; r11 -> contador de inserciones fallidas (con secuencia generada)
					@;
					@; registers (end)   ----

					@; call mod_random(ELEMENTOS_MATRIZ)
					mov r0, #ELEMENTOS_MATRIZ

					bl mod_random @; r0 -> [0,..., ELEMENTOS_MATRIZ - 1]

					@; while (*(mat_recomb1 + r0) == 0)
					@;	r0++

					.L_while_not_0_next:
						ldrb r9, [r5, r0]
						cmp r9, #0
						bne .L_endwhile_not_0_next

						add r0, #1
						cmp r0, #ELEMENTOS_MATRIZ
						movhs r0, #0
						b .L_while_not_0_next

					.L_endwhile_not_0_next:


					strb r9, [r6, r7] 	@; mat_recomb2[r1][r2] = *(mat_recomb1 + r0)
					mov r10, r0 		@; guardar el indice del que se ha obtenido la posicion valida

					@; si este cambio ha generado una secuencia (Norte || Oeste), buscar otro elemento != 0 en mat_recomb1
					@; if (r1 >= 2)
					cmp r1, #2
					blo .L_if_rows_2_end2
					@; {
						@; call cuenta_repeticiones(mat_recomb2, r1, r2, 3) >= 3)
						mov r0, r6
						mov r3, #NORTE @; orientation = North
						
						bl cuenta_repeticiones

						@; if (cuenta_repeticiones(mat_recomb2, r1, r2, 3) >= 3) {
						cmp r0, #3
						blo .L_if_rows_2_end2
						@; {
							b .L_buscar_elemento_no_0
						@; }

					.L_if_rows_2_end2:
					@; }

					@; if (r2 >= 2)
					cmp r2, #2
					blo .L_if_cols_2_end2
					@; {
						@; call cuenta_repeticiones(mat_recomb2, r1, r2, 2) >= 3)
						mov r0, r6
						mov r3, #OESTE @; orientation = West
						
						bl cuenta_repeticiones

						@; if (cuenta_repeticiones(mat_recomb2, r1, r2, 2) >= 3) {
						cmp r0, #3
						blo .L_if_cols_2_end2
						@; {
							b .L_buscar_elemento_no_0
						@; }
					.L_if_cols_2_end2:
					@; }

					mov r0, #0
					strb r0, [r5, r10]

					mov r0, r10			@; r0 = indice en la mat_recomb1 del elemento a mover
					mov r12, r1			@; r12 = actual row
										@; numerador = indice del elemento valido
					mov r1, #COLUMNS	@; divisor = COLUMNS
					swi 9*0x10000		@; (num -> r0, div -> r1 |||| r0 -> quo, r1 -> mod, r3 -> abs(quo))
										@; r0 = source row
										@; r1 = source column
					mov r3, r2			@; r3 = r2 	= actual column = destination column
					mov r2, r12			@; r2 = r12 = actual row    = destination row
					bl activa_elemento	@; activa_elemento(source row, source column, destination row, destination column)

					mov r1, r2			@; r1 = fila actual
					mov r2, r3			@; r2 = columna actual

					and r0, r8, #ELEM_MASK
					orr r9, r0 						@; r9 | posible_gelatina
					strb r9, [r6, r7] 				@; mat_recomb2[r1][r2] = mat_recomb2[r1][r2] + posible_gelatina

					b .L_fin_proceso_determinista @; no se debe ejecutar el proceso determinista si se ejecuta el aleatorio

					.L_proceso_determinista:
						@; registers (start) ++++
						@;
						@; r1 -> fila
						@; r2 -> columna
						@; r3 -> parametro 3 (orientacion), para la funcion cuenta_repeticiones
						@; r4 -> matriz de juego
						@; r5 -> mat_recomb1
						@; r6 -> mat_recomb2
						@; r7 -> offset index (bytes)
						@; r8 -> elemento actual matriz de juego
						@; r9 -> registro que almacena el valor para mat_recomb2, que generaria una secuencia (norte)
						@; r10 -> registro que almacena el valor para mat_recomb2, que generaria una secuencia (oeste)
						@;
						@; registers (end)   ----
						mov r9, #0
						mov r10, #0
						strb r9, [r6, r7]

						@; if (r1 >= 2)
						cmp r1, #2
						blo .L_if_rows_2_end3
						@; {
							@; call cuenta_repeticiones(mat_recomb2, r1 - 1, r2, 3) >= 2)
							mov r0, r6
							sub r1, #1
							mov r3, #NORTE @; orientation = North
							
							bl cuenta_repeticiones

							add r1, #1 @; recuperamos la fila original

							@; if (cuenta_repeticiones(mat_recomb2, r1 - 1, r2, 3) >= 2) {
							cmp r0, #2
							blo .L_if_rows_2_end3
							@; {
								@; obtener mat_recomb2[r1 - 1][r2]
								add r9, r6, r7
								sub r9, #COLUMNS
								ldrb r9, [r9] @; r9 = mat_recomb2[r1 - 1][r2]
								and r9, #GEL_MASK
							@; }

						.L_if_rows_2_end3:
						@; }

						@; if (r2 >= 2)
						cmp r2, #2
						blo .L_if_cols_2_end3
						@; {
							@; call cuenta_repeticiones(mat_recomb2, r1, r2 - 1, 2) >= 2)
							mov r0, r6
							sub r2, #1
							mov r3, #OESTE @; orientation = West
							
							bl cuenta_repeticiones

							add r2, #1

							@; if (cuenta_repeticiones(mat_recomb2, r1, r2 - 1, 2) >= 2) {
							cmp r0, #2
							blo .L_if_cols_2_end3
							@; {
								@; obtener mat_recomb2[r1][r2 - 1]
								add r10, r6, r7
								sub r10, #1
								ldrb r10, [r10] @; r10 = mat_recomb2[r1][r2 - 1]
								and r10, #GEL_MASK
							@; }
						.L_if_cols_2_end3:
						@; }

						mov r0, #0 @; offset acceso a mat_recomb1
						.L_while_elemento_r9_o_r10:
							ldrb r11, [r5, r0] @; r11 = *(mat_recomb1 + r0)

							cmp r11, #0
							beq .L_if_elemento_invalido
							cmp r11, r9 						@; elemento invalido hacia el norte
							beq .L_if_elemento_invalido
							cmp r11, r10 						@; elemento invalido hacia el oeste
							bne .L_if_elemento_valido
							
							.L_if_elemento_invalido:
							add r0, #1
							cmp r0, #ELEMENTOS_MATRIZ
							blo .L_while_elemento_r9_o_r10

						@; si la ejecucion llega a esta linea de código, quiere decir que no existe
						@; elemento de mat_recomb1 que no genere una secuencia al ser colocado en mat_recomb2[r1][r2]
						@; Por lo tanto se debe reiniciar la funcion

						b .L_reinicio_de_recombinacion
						
						.L_if_elemento_valido:
						mov r10, #0
						strb r10, [r5, r0] @; *(mat_recomb1 + indice del elemento valido) = 0

						mov r12, r1			@; r12 = actual row
											@; numerador = indice del elemento valido
						mov r1, #COLUMNS	@; divisor = COLUMNS
						swi 9*0x10000		@; (num -> r0, div -> r1 |||| r0 -> quo, r1 -> mod, r3 -> abs(quo))
											@; r0 = source row
											@; r1 = source column
						mov r3, r2			@; r3 = r2 	= actual column = destination column
						mov r2, r12			@; r2 = r12 = actual row    = destination row
						bl activa_elemento	@; activa_elemento(source row, source column, destination row, destination column)

						mov r1, r2			@; r1 = fila actual
						mov r2, r3			@; r2 = columna actual

						and r0, r8, #ELEM_MASK
						add r11, r0 						@; r11 + posible_gelatina
						strb r11, [r6, r7] 					@; mat_recomb2[r1][r2] = elemento_valido_de_mat_recomb1 + posible_gelatina
						mov r11, #6							@; reinicio de contador de inserciones fallidas

					.L_fin_proceso_determinista:

				.L_endif_ignorar_posicion:

				add r7, #1
			@;
			add r2, #1
			cmp r2, #COLUMNS
			blo .L_for_cols3
			@; for (r2 = 0; r2 < COLUMNS; r2++) (end)   ----

		@;
		add r1, #1
		cmp r1, #ROWS
		blo .L_for_rows3
		@; for (r1 = 0; r1 < ROWS; r1++) (end)   ----

		@; matriz_de_juego = mat_recomb2
		@; call copia_matriz(dest, src) = copia_matriz(matriz_de_juego, mat_recomb2)
		mov r0, r4
		mov r1, r6

		bl copia_matriz

		mov r0, #1
		bl activa_timer0	@; activa timer0 reseteando la velocidad
		
		pop {r0-r12, pc}



@;:::RUTINAS DE SOPORTE:::



@; mod_random(n): rutina para obtener un número aleatorio entre 0 y n-1,
@;	utilizando la rutina random()
@;	Restricciones:
@;		* el parámetro n tiene que ser un natural entre 2 y 255, de otro modo,
@;		  la rutina lo ajustará automáticamente a estos valores mínimo y máximo
@;	Parámetros:
@;		R0 = el rango del número aleatorio (n)
@;	Resultado:
@;		R0 = el número aleatorio dentro del rango especificado (0..n-1)
	.global mod_random
mod_random:
		push {r1, r3, lr}		@; R3 se modifica por la rutina de la BIOS swi 9.

		@; adjust min and max values [2, 255]
		
		cmp r0, #2
		movlo r0, #2	
		
		cmp r0, #255
		movhi r0, #255

		mov r1, r0 @; r1 = n

		@; call random()
		bl random @; -> r0

		@; r0 = random value

		@; OPTIMIZACIÓN CON USO DE SWI
		swi 0x090000			@; División con el uso de swi, el módulo guardado en r1 contiene el resultado deseado.
		mov r0, r1				@; R0 = módulo.
		
		pop {r1, r3, pc}



@; random(): rutina para obtener un número aleatorio de 32 bits, a partir de
@;	otro valor aleatorio almacenado en la variable global seed32 (declarada
@;	externamente)
@;	Restricciones:
@;		* el valor anterior de seed32 no puede ser 0
@;	Resultado:
@;		R0 = el nuevo valor aleatorio (también se almacena en seed32)
random:
	push {r1-r5, lr}
		
	ldr r0, =seed32				@;R0 = dirección de la variable seed32
	ldr r1, [r0]				@;R1 = valor actual de seed32
	ldr r2, =0x0019660D
	ldr r3, =0x3C6EF35F
	umull r4, r5, r1, r2
	add r4, r3					@;R5:R4 = nuevo valor aleatorio (64 bits)
	str r4, [r0]				@;guarda los 32 bits bajos en seed32
	mov r0, r5					@;devuelve los 32 bits altos como resultado
		
	pop {r1-r5, pc}	



.end
