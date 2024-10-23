@;=                                                               		=
@;=== candy1_comb.s: rutinas para detectar y sugerir combinaciones    ===
@;=                                                               								  =
@;=== Programador tarea 1G: javimejias.mejias@estudiants.urv.cat | eric.garcia@estudiants.urv.cat ===
@;=== Programador tarea 1H: ivan.molinero@estudiants.urv.cat								      ===
@;=                                                             	 							  =

GEL_MASK = 0x07																	@; Filtra los bits que no indican el tipo de gelatina al aplicar una AND.
ELEM_MASK = 0x18																@; Filtra los bits que indican el tipo de gelatina al aplicar una AND.

ELEMENTOS_MATRIZ = ROWS*COLUMNS

BLOQUE_SOLIDO = 7
HUECO = 15
GELATINA_SIMPLE = 8
GELATINA_DOBLE = 16

INI_HORIZ_IZQ = 0
INI_HORIZ_DER = 1
INI_VERT_ARRIBA = 2
INI_VERT_ABAJO = 3																@; Códigos de orientación de las posibles posiciones iniciales de una posible combinación.
.include "candy1_incl.i"



@;-- .text. código de las rutinas ---
.text	
		.align 2
		.arm

@;TAREA 1G;
@; hay_combinacion(*matriz): rutina para detectar si existe, por lo menos, una
@;	combinación entre dos elementos (diferentes) consecutivos que provoquen
@;	una secuencia válida, incluyendo elementos con gelatinas simples y dobles.
@;	Parámetros:
@;		R0 = dirección base de la matriz de juego
@;	Resultado:
@;		R0 = 1 si hay una secuencia, 0 en otro caso
	.global hay_combinacion
hay_combinacion:
		push {r1-r6, lr}

		@; registros (start) ++++
		@;
		@; r1 = fila
		@; r2 = columna
		@; r3 = offset respecto matriz actual del elemento actual
		@; r4 = matriz
		@;
		@; registros (end)   ----

		mov r4, r0 @; r4 = matriz
		mov r3, r0

		@; bucle para recorrer la matriz
		mov r1, #0
		.L_for_fila:
		
			mov r2, #0
			.L_for_columna:

			@; 0b00000 || 0b01000 || 0b10000 = 0bxx000
			@; 0b00111 || 0b01111 = 0bxx111
			@; si ESPACIO_VACIO, BLOQUE_SOLIDO O HUECO -> ignorar posicion
			ldrb r5, [r3]	@; r5 = elemento[fila][columna]

			tst r5, #GEL_MASK	@; (0, 8, 16)
			beq .L_ignorar_element
			cmp r5, #BLOQUE_SOLIDO
			beq .L_ignorar_element
			cmp r5, #HUECO
			beq .L_ignorar_element

			@; comprovaciones horizontales +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++

			add r2, #1
			cmp r2, #COLUMNS
			sub r2, #1
			bhs .L_ignorar_horizontal

			@; si elemento[fila][columna] == elemento[fila][columna + 1] -> ignorar posicion
			ldrb r6, [r3, #1]	@; elemento[fila][columna + 1]
			// comparación sin tener encuenta la gelatina
			eor r0, r5, r6
			tst r0, #GEL_MASK
			// != 0 -> no son iguales
			// 0 	-> son iguales
			beq .L_ignorar_horizontal
			
			@; si elemento[fila][columna + 1] ESPACIO_VACIO, BLOQUE_SOLIDO O HUECO -> ignorar_horizontal
			tst r6, #GEL_MASK	@; (0, 8, 16)
			beq .L_ignorar_horizontal
			cmp r6, #BLOQUE_SOLIDO
			beq .L_ignorar_horizontal
			cmp r6, #HUECO
			beq .L_ignorar_horizontal

			@; swap element[fila][columna], element[fila][columna + 1]
			strb r5, [r3, #1]	@; matriz[fila][columna + 1] = elemento[fila][columna]
			strb r6, [r3]		@; matriz[fila][columna] = elemento[fila][columna + 1]

			bl detecta_orientacion

			@; swap element[fila][columna], element[fila][columna + 1] si != 6
			cmp r0, #6
			addeq r2, #1
			bleq detecta_orientacion
			subeq r2, #1

			strb r6, [r3, #1]	@; matriz[fila][columna + 1] = elemento[fila][columna]
			strb r5, [r3]		@; matriz[fila][columna] = elemento[fila][columna + 1]

			cmp r0, #6
			movne r0, #1	@; si detecta_orientacion != 6 se ha detectado secuencia i se retorna un 1
			bne .L_return_cmb

			.L_ignorar_horizontal:

			@; comprovaciones verticales +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++

			add r1, #1
			cmp r1, #ROWS
			sub r1, #1
			bhs .L_ignorar_element

			@; si elemento[fila][columna] == elemento[fila + 1][columna] -> ignorar posicion
			ldrb r6, [r3, #COLUMNS]	@; elemento[fila + 1][columna]
			eor r0, r5, r6
			tst r0, #GEL_MASK
			// != 0 -> no son iguals
			// 0 	-> son iguals
			beq .L_ignorar_element
			
			@; si elemento[fila + 1][columna] ESPACIO_VACIO, BLOQUE_SOLIDO O HUECO -> ignorar_horizontal
			tst r6, #GEL_MASK	@; (0, 8, 16)
			beq .L_ignorar_element
			cmp r6, #BLOQUE_SOLIDO
			beq .L_ignorar_element
			cmp r6, #HUECO
			beq .L_ignorar_element

			@; swap element[fila][columna], element[fila + 1][columna]
			strb r5, [r3, #COLUMNS]	@; matriz[fila + 1][columna] = elemento[fila][columna]
			strb r6, [r3]	@; matriz[fila][columna] = elemento[fila + 1][columna]

			bl detecta_orientacion

			@; swap element[fila][columna], element[fila + 1][columna] si != 6
			cmp r0, #6
			addeq r1, #1
			bleq detecta_orientacion
			subeq r1, #1

			strb r6, [r3, #COLUMNS]	@; matriz[fila + 1][columna] = elemento[fila][columna]
			strb r5, [r3]			@; matriz[fila][columna] = elemento[fila + 1][columna]

			cmp r0, #6
			movne r0, #1	@; si detecta_orientacion != 6 se ha detectado secuencia i se retorna un 1
			bne .L_return_cmb


			.L_ignorar_element:
			add r2, #1 	@; indice de columna
			add r3, #1	@; offset
			cmp r2, #COLUMNS
			blo .L_for_columna

		add r1, #1		@; indice de fila
		cmp r1, #ROWS
		blo .L_for_fila

		@; si no se ha retornado en ningun momento un 1, se retorna un 0
		mov r0, #0
		
		.L_return_cmb:

		pop {r1-r6, pc}



@;TAREA 1H;
@; sugiere_combinacion(*matriz, *psug): rutina para detectar una combinación
@;	entre dos elementos (diferentes) consecutivos que provoquen una secuencia
@;	válida, incluyendo elementos con gelatinas simples y dobles, y devolver
@;	las coordenadas de las tres posiciones de la combinación (por referencia).
@;	Restricciones:
@;		* se asume que existe por lo menos una combinación en la matriz
@;			 (se debe verificar antes con la rutina hay_combinacion())
@;		* la combinación sugerida tiene que ser escogida aleatoriamente de
@;			 entre todas las posibles, es decir, no tiene que ser siempre
@;			 la primera empezando por el principio de la matriz (o por el final)
@;		* para obtener posiciones aleatorias, se invocará la rutina mod_random()
@;			 (ver fichero 'candy1_init.s')
@;	Parámetros:
@;		R0 = dirección base de la matriz de juego
@;		R1 = dirección del vector de posiciones (unsigned char *), donde se
@;				guardarán las coordenadas (x1,y1,x2,y2,x3,y3), consecutivamente.

@; !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
@; ANOTACIÓN DEL PROGRAMADOR: A la hora de hacer el swap, también se intercambian 
@; los tipos de gelatina de posición. Esto es debido a tres razones:
@;		1.-Los algoritmos que se llaman para comprobar si hay secuencia después
@;		   del intercambio no tienen en cuenta el tipo de gelatina, solo el tipo
@;		   de elemento, por lo tanto seria un trabajo innecesario no intercambiar
@;		   los bits de gelatina.
@;		2.-Tal y como está implementado, el swap se realiza con dos operaciones.
@;		   El filtro de los bits de gelatina supondría realizar operaciones 
@;		   innecesarias que, como ya se ha comentado, no harían que el programa
@;		   funcionarà mejor de lo que ya lo hace (de hecho sería menos eficiente).
@;		3.-La operación realizada es un swap TEMPORAL, es decir, los elementos con
@;		   sus respectivas máscaras son recolocados en sus posiciones iniciales
@;		   una vez realizadas las comprobaciones necesarias. Por tanto, el estado
@;		   de la matriz NO SE VERÁ ERRONIAMENTE ALTERADO.
@; !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!

	.global sugiere_combinacion
sugiere_combinacion:
		push {r0, r2 - r8, lr}																	@; Por R1 se devuelve el vector modificado (por referencia), no hay que hacer push a la pila.
		mov r4, r0																				@; r4 = dirección base de la matriz de juego
		mov r5, r1																				@; r5 = dirección del vector de posiciones															
		mov r0, #ROWS - 1
		bl mod_random																			@; Generación de una fila aleatoria en el rango [0, ROWS).
		mov r1, r0																				@; Se guarda esta fila en R1 (i).
		mov r0, #COLUMNS - 1
		bl mod_random																			@; Mismo procedimiento para la generación de la columna aleatoria ...
		mov r2, r0																				@; ... que se guarda en R2 (j).
		mov r6, #COLUMNS																		@; En R6 se debe cargar COLUMNS para poderlo utilizar en la siguiente instrucción.
		mla r6, r1, r6, r2																		@; Cálculo del índice de recorrido de la matriz. Como la posición inicial es aleatorio, es forzado
																								@; el cálculo de dicho índice con un mla. A partir de aquí se evita el uso de dicha operación
																								@; debido a su coste algorítmico (varios ciclos de ejecución).
		@; Se podrían guardar estas posiciones iniciales y ejecutar la búsqueda de una combinación hasta encontrar una o bien llegar a estas posiciones de nuevo (como
		@; control de la búsqueda). Sin embargo, el enunciado permite presuponer que debe haber una combinación al menos, por lo tanto no es necesario implementar
		@; dicho final alternativo de la búsqueda.

.Lwhile:
		@; Por cada posición de la matriz, se detecta si se puede ejecutar el caso de columnas o filas, y se ejecutan las comprobaciones necesarias.
		@; Primero se descarta que sea un bloque hueco, vacío o sólido (no se puede generar una combinación con dichos elementos).
		ldrb r3, [r4, r6]
		tst r3, #GEL_MASK																		@; Si el elemento es un bloque vacío (0, 8, 16) ...
		beq .LfinCasos																			@; ... no se comprueba si hay posible combinación con dicho elemento.
		mvn r7, r3				
		tst r7, #GEL_MASK																		@; Si !r3 == 0 (sin los bits de gelatina) ...
		beq .LfinCasos																			@; ... quiere decir que en la posición hay un hueco o un bloque sólido, y tampoco se comprueba la posible
																								@; combinación.
@; CASO FILAS
		cmp r1, #ROWS - 1
		bhs .LcasoColumnas
		add r9, r6, #COLUMNS																	
		ldrb r7, [r4, r9]																		@; Carga del elemento inferior (i + 1).
		eor r8, r3, r7																			@; Se ponen los bits iguales a 0.
		tst r8, #GEL_MASK																		@; Si los bits de elemento son 0 ...
		beq .LcasoColumnas																		@; ... son iguales: saltar a la comprobación por columnas.
		tst r7, #GEL_MASK																		@; Si el elemento es un bloque vacío (0, 8, 16) ...
		beq .LcasoColumnas																		@; ... no se comprueba si hay posible combinación con dicho elemento.
		mvn r8, r7				
		tst r8, #GEL_MASK																		@; Si !r7 == 0 (sin los bits de gelatina) ...
		beq .LcasoColumnas																		@; ... quiere decir que en la posición hay un hueco o un bloque sólido, y tampoco se comprueba la posible
																								@; combinación.
		@; ELEMENTOS VÁLIDOS, INTERCAMBIO DE POSICIÓN POSIBLE.
		strb r3, [r4, r9]																		@; Guardado de R3 en la dirección de memoria de R7.
		strb r7, [r4, r6]																		@; Guardado de R7 en la dirección de memoria de R3 (SWAP).
		bl detecta_orientacion																	@; Todos los paràmetros están correctamente cargados, se puede llamar a la rutina.
		cmp r0, #6																				@; Si el código es diferente a 6 ...
		movne r8, #INI_VERT_ABAJO																@; ... el elemento inicialmente está verticalmente abajo del intercambio: ...
		bne .LsecEncontrada																		@; ... se ha encontrado una orientación válida.
		add r1, #1
		bl detecta_orientacion																	@; Mismo proceso para el elemento de la posición inferior.
		cmp r0, #6																				@; Si el código es diferente a 6 ...
		movne r8, #INI_VERT_ARRIBA																@; ... el elemento inicialmente está verticalmente arriba del intercambio: ...
		bne .LsecEncontrada																		@; ... se ha encontrado una orientación válida.
		sub r1, #1																				@; Si la secuencia no se ha encontrado, se revierte el valor de i para continuar con la búsqueda.
		strb r7, [r4, r9]																		
		strb r3, [r4, r6]																		@; Reversión del swap
		
.LcasoColumnas:
		cmp r2, #COLUMNS - 1
		bhs .LfinCasos
		add r9, r6, #1
		ldrb r7, [r4, r9]																		@; Carga del elemento de la derecha (j + 1).
		eor r8, r3, r7																			@; Se ponen los bits iguales a 0.
		tst r8, #GEL_MASK																		@; Si la parte de elemento es igual a 0 ...
		beq .LfinCasos																			@; ... son elementos iguales: saltar a la comprobación del siguiente elemento.
		tst r7, #GEL_MASK																		@; Si el elemento es un bloque vacío (0, 8, 16) ...
		beq .LfinCasos																			@; ... no se comprueba si hay posible combinación con dicho elemento.
		mvn r8, r7				
		tst r8, #GEL_MASK																		@; Si !r7 == 0 (sin los bits de gelatina) ...
		beq .LfinCasos																			@; ... quiere decir que en la posición hay un hueco o un bloque sólido, y tampoco se comprueba la posible
																								@; combinación.
		@; ELEMENTOS VÁLIDOS, INTERCAMBIO DE POSICIÓN POSIBLE.
		strb r3, [r4, r9]																		@; Guardado de R3 en la dirección de memoria de R7.
		strb r7, [r4, r6]																		@; Guardado de R7 en la dirección de memoria de R3 (SWAP).
		bl detecta_orientacion																	@; Todos los paràmetros están correctamente cargados, se puede llamar a la rutina.
		cmp r0, #6																				@; Si el código es diferente a 6 ...
		movne r8, #INI_HORIZ_DER																@; ... el elemento inicialmente está horizontalmente a la derecha del intercambio: ...
		bne .LsecEncontrada																		@; ... se ha encontrado una orientación válida.
		add r2, #1
		bl detecta_orientacion																	@; Mismo proceso para el elemento de la posición derecha.
		cmp r0, #6																				@; Si el código es diferente a 6 ...
		movne r8, #INI_HORIZ_IZQ																@; ... el elemento inicialmente está horizontalmente a la izquierda del intercambio: ...
		bne .LsecEncontrada																		@; ... se ha encontrado una orientación válida.
		sub r2, #1																				@; Si la secuencia no se ha encontrado, se revierte el valor de j para continuar con la búsqueda.																		
		strb r7, [r4, r9]																		
		strb r3, [r4, r6]																		@; Reversión del swap
		b .LfinCasos																			@; No se ha encontrado ninguna secuencia, se salta a la siguiente posición.
		
.LsecEncontrada:
		strb r7, [r4, r9]																		
		strb r3, [r4, r6]																		@; Reversión del swap
		mov r4, r8																				@; Una vez hecho el swap, se puede mover a R4 el código de la orientación encontrada.
		mov r3, r0																				@; Código de secuencia encontrado en la llamada a detecta_orientaciones en R3 para la llamada a
																								@; la rutina de soporte de generación de posiciones.
		mov r0, r5																				@; Recuperación del vector de posiciones pasado por parámetro (R1).
		@; En todas las casuísticas, r1 y r2 y están cargados con los valores que les corresponden. Se puede realizar la llamada.
		bl genera_posiciones
		b .LfinFunc																				@; El valor de retorno ya queda cargado en R1 (dirección del vector de posiciones). Fin del algoritmo.
		
.LfinCasos:
		add r6, #1																				@; El índice siempre se debe incrementar en 1.
		add r2, #1																				@; j++;
		cmp r2, #COLUMNS																		@; Si j < COLUMNS ...
		blo .Lwhile																				@; ... vuelta a empezar el bucle de columna. Si no ...
@;.LfinFila:
		mov r2, #0																				@; ... nueva fila, de nuevo empiezan las columnas.
		cmp r1, #ROWS - 1																		@; Si i == ROWS - 1 ...
		moveq r1, #0																			@; ... i = 0 ...
		moveq r6, #0																			@; El índice de acceso también debe cambiar.
		addne r1, #1																			@; ... en caso contrario, i++. Hay que hacer esta comprobación dado que la fila inicial es aleatoria 
																								@; y a priori se desconoce si se llegará o no al final de la matriz (en este caso, se debe reposicionar
																								@; la fila al principio de la matriz).
		b .Lwhile																				@; Nunca se sale del while por recorrido, siempre por encuentro de una combinación válida.
@;.LfinWhileFilas: De este bucle SOLO SE SALDRÁ AL HABER ENCONTRADO UNA COMBINACIÓN VÁLIDA.

.LfinFunc:
		pop {r0, r2 - r8, pc}




@;:::RUTINAS DE SOPORTE:::

@; genera_posiciones(vect_pos, f, c, ori, cpi): genera las posiciones de 
@;	sugerencia de combinación, a partir de la posición inicial (f,c), el código
@;	de orientación ori y el código de posición inicial cpi, dejando las
@;	coordenadas en el vector vect_pos[].
@;	Restricciones:
@;		* se asume que la posición y orientación pasadas por parámetro se
@;			corresponden con una disposición de posiciones dentro de los
@;			límites de la matriz de juego
@;	Parámetros:
@;		R0 = dirección del vector de posiciones vect_pos[]
@;		R1 = fila inicial f
@;		R2 = columna inicial c
@;		R3 = código de orientación ori:
@;				inicio de secuencia: 0 -> Este, 1 -> Sur, 2 -> Oeste, 3 -> Norte
@;				en medio de secuencia: 4 -> horizontal, 5 -> vertical
@;		R4 = código de posición inicial cpi:
@;				0 -> izquierda, 1 -> derecha, 2 -> arriba, 3 -> abajo
@;	Resultado:
@;		vector de posiciones (x1,y1,x2,y2,x3,y3), devuelto por referencia
genera_posiciones:
		push {r1, r2, r5, lr}
		
		@; PRIMER PASO: Generar las coordenadas de la posición inicial x1, y1 (columna, fila).
		mov r6, r1
		mov r7, r2																				@; Guardado de la posición incial pasada por parámetro. El resto de posiciones se calculan en base a estas coordenadas.
		tst r4, #0b01																			@; Comprobar sentido de intercambio (izquierda/arriba, derecha/abajo).
		moveq r5, #-1																			@; Si el tst evalua a 1 (Z = 0), el sentido es a la izquierda o arriba, en ambos casos debemos restar 1 al registro de soporte.
		movne r5, #1																			@; En caso contario, el sentido es a la derecha o hacia abajo, y en ambos casos se debe incrementar dicho registro.
		tst r4, #0b10																			@; Comprobación de posición (vertical o horizontal).
		addeq r2, r5																			@; En caso de evaluarse el tst a 1 (Z = 0), las orientaciones son horizontales, el índice sobre el que hay que operar es el 
																								@; de columnas.
		addne r1, r5																			@; En caso contrario, la dirección es vertical, y se procederá a modificar el índice de filas.
		@; En caso de que r5 sea -1 debido a la orientación, se restará automáticamente de la fila o columna proporcionada.
		strb r2, [r0]
		strb r1, [r0, #1]																		@; Almacenamiento de ambas posiciones en el vector de posiciones proporcionado (primero columnas, luego filas).				
		
		@; SEGUNDO PASO: Generar las coordenadas de las posiciones que completan la secuencia (x2, y2 / x3, y3).
		mov r1, r6
		mov r2, r7																				@; Restauración de los índices de columna i fila originales.
		tst r3, #0b100																			@; Comprobar posición relativa de la fila inicial respecto al resto de elementos. 
		bne .Lmiddle																			@; La posición inicial está en el centro de las otras dos que completan la secuencia, se realiza un tratamiento 
																								@; especial.
		tst r3, #0b10																			@; Comprobar sentido de la secuencia (este/sur, oeste/norte).
		moveq r5, #1																			@; Si el movimiento es horizontal, el índice de desplazamiento se verá modificado en una unidad positiva.
		movne r5, #-1																			@; Si el movimiento es vertical, el índice de desplazamiento se verá modificado en una unidad negativa.
		tst r3, #0b01																			@; Comprobar la dirección de secuencia (horizontal, vertical).
		addeq r2, r5																			@; Si la orientación es horizontal, modificar índice de columna
		addne r1, r5																			@; En caso contrario, modificar el de fila.
		strb r2, [r0, #2]
		strb r1, [r0, #3]																		@; Cargar nueva posición.
		addeq r2, r5	
		addne r1, r5
		strb r2, [r0, #4]
		strb r1, [r0, #5]																		@; Repetir el proceso para la segunda posición.
		@; Se ha evitado hacer un bucle puesto que no se requiere realizar más de dos iteraciones, y comportaría ir incrementando un índice e ir realizando comparaciones y saltos innecesarios para el poco número
		@; de iteraciones que se deben realizar.
		b .Lend
.Lmiddle:	
		tst r3, #0b01																			@; Comprobar dirección de la secuencia.
		subeq r2, #1																			@; Si el tst evalúa a 1 (Z = 0), significa que la orientación es horizontal, se modifican las columnas.
		subne r1, #1																			@; En caso contrario, la orientación es horizontal, y se decrementa el índice de filas.
		strb r2, [r0, #2]
		strb r1, [r0, #3]																		@; Cargar nueva posición.
		addeq r2, #2
		addne r1, #2																			@; Se reajusta el índice de filas o columnas según la orientación ya determinada en el anterior tst para saltar 2
																								@; posiciones hacia adelante para leer el último elemento de la secuencia (el del medio, p.i., se salta).
		strb r2, [r0, #4]
		strb r1, [r0, #5]																		@; Cargar nueva posición.
.Lend:
		pop {r1, r2, r5, pc}



@; detecta_orientacion(f, c, mat): devuelve el código de la primera orientación
@;	en la que detecta una secuencia de 3 o más repeticiones del elemento de la
@;	matriz situado en la posición (f,c).
@;	Restricciones:
@;		* para proporcionar aleatoriedad a la detección de orientaciones en las
@;			que se detectan secuencias, se invocará la rutina mod_random()
@;			(ver fichero 'candy1_init.s')
@;		* para detectar secuencias se invocará la rutina cuenta_repeticiones()
@;			(ver fichero 'candy1_move.s')
@;		* solo se tendrán en cuenta los 3 bits de menor peso de los códigos
@;			almacenados en las posiciones de la matriz, de modo que se ignorarán
@;			las marcas de gelatina (+8, +16)
@;	Parámetros:
@;		R1 = fila f
@;		R2 = columna c
@;		R4 = dirección base de la matriz
@;	Resultado:
@;		R0 = código de orientación;
@;				inicio de secuencia: 0 -> Este, 1 -> Sur, 2 -> Oeste, 3 -> Norte
@;				en medio de secuencia: 4 -> horizontal, 5 -> vertical
@;				sin secuencia: 6 
detecta_orientacion:
		push {r3, r5, lr}
		
		mov r5, #0				@;R5 = índice bucle de orientaciones
		mov r0, #4
		bl mod_random
		mov r3, r0				@;R3 = orientación aleatoria (0..3)
	.Ldetori_for:
		mov r0, r4
		bl cuenta_repeticiones
		cmp r0, #1
		beq .Ldetori_cont		@;no hay inicio de secuencia
		cmp r0, #3
		bhs .Ldetori_fin		@;hay inicio de secuencia
		add r3, #2
		and r3, #3				@;R3 = salta dos orientaciones (módulo 4)
		mov r0, r4
		bl cuenta_repeticiones
		add r3, #2
		and r3, #3				@;restituye orientación (módulo 4)
		cmp r0, #1
		beq .Ldetori_cont		@;no hay continuación de secuencia
		tst r3, #1
		moveq r3, #4			@;detección secuencia horizontal
		beq .Ldetori_fin
.Ldetori_vert:
		mov r3, #5				@;detección secuencia vertical
		b .Ldetori_fin
.Ldetori_cont:
		add r3, #1
		and r3, #3				@;R3 = siguiente orientación (módulo 4)
		add r5, #1
		cmp r5, #4
		blo .Ldetori_for		@;repetir 4 veces
		
		mov r3, #6				@;marca de no encontrada
		
.Ldetori_fin:
		mov r0, r3				@;devuelve orientación o marca de no encontrada
		
		pop {r3, r5, pc}
.end
