@;=                                                         	      	=
@;=== candy1_move: rutinas para contar repeticiones y bajar elementos ===
@;=                                                          			=
@;=== Programador tarea 1E: ivan.molinero@estudiants.urv.cat		  ===
@;=== Programador tarea 1F: ivan.molinero@estudiants.urv.cat  		  ===
@;=                                                         	      	=



.include "candy1_incl.i"

GEL_MASK = 0x07																	@; Filtra los bits que no indican el tipo de gelatina al aplicar una AND.
ELEM_MASK = 0x18																@; Filtra los bits que indican el tipo de gelatina al aplicar una AND.

@;-- .text. código de las rutinas ---
.text	
		.align 2
		.arm



@;TAREA 1E;
@; cuenta_repeticiones(*matriz, f, c, ori): rutina para contar el número de
@;	repeticiones del elemento situado en la posición (f,c) de la matriz, 
@;	visitando las siguientes posiciones según indique el parámetro de
@;	orientación ori.
@;	Restricciones:
@;		* solo se tendrán en cuenta los 3 bits de menor peso de los códigos
@;			almacenados en las posiciones de la matriz, de modo que se ignorarán
@;			las marcas de gelatina (+8, +16)
@;		* la primera posición también se tiene en cuenta, de modo que el número
@;			mínimo de repeticiones será 1, es decir, el propio elemento de la
@;			posición inicial
@;	Parámetros:
@;		R0 = dirección base de la matriz
@;		R1 = fila f
@;		R2 = columna c
@;		R3 = orientación ori (0 -> Este, 1 -> Sur, 2 -> Oeste, 3 -> Norte)
@;	Resultado:
@;		R0 = número de repeticiones detectadas (mínimo 1)
	.global cuenta_repeticiones
cuenta_repeticiones:
		push {r1 - r7, lr}														@; R0 no debe ser apilado en la pila debido a que en este se cargará el valor de retorno de la rutina.
		mov r4, r0															  	@; Desplazamiento de la dirección de memoria de la matriz, puesto que se va a utilizar r0 para contabiliar elementos repetidos
		mov r0, #1																@; Inicialización del contador, 1 porque la rutina debe considerar el mismo elemento ubicao en (f, c) como un elemento contabilizado.
		mov r6, #COLUMNS														@; Para poder realizar el acceso a la posición demandada de la matriz, es necesario que todos los valores esten cargados en registros.
		mla r5, r1, r6, r2 														@; i * NC + j para la fórmula de acceso a la posición de la matriz deseada.		
		ldrb r7, [r4, r5]														@; r7 = matriz[f][c]
		and r7, #GEL_MASK														@; Filtro con máscara de los bits de la gelatina, puesto que no interesan para esta comparativa. Se debe aplicar esta máscara a todos
																				@; los elementos analizados en las iteraciones que correspondan.
@; switch(ori)
		cmp r3, #0
		beq .LwhileEste
		cmp r3, #1
		beq .LwhileSur
		cmp r3, #2 
		beq .LwhileOeste
		cmp r3, #3
		beq .LwhileNorte
		bne .LendSwitch															@; Comparaciones y saltos para definir la estructura condicional switch case para ejecutar los diferentes tipos de búsqueda. Aunque no se
																				@; especifique, se añade el caso default, que ejecutará el retorno del valor de la función con 1 (DEBATIR CON GRUPO).
.LwhileEste:
		add r5, #1																@; Actualizar índice de acceso a la matriz.
		add r2, #1																@; Actualizar número de columna en la que se encuentra la búsqueda para interrumpirla.
		cmp r2, r6																@; while (c < COLUMNS ...
		bge .LendSwitch		
		ldrb r3, [r4, r5]
		and r3, #GEL_MASK
		cmp r7, r3																@; ... && R7 (elemento original) == R2 (nuevo elemento cargado) )
		addeq r0, #1															@; Nuevo elemento igual encontrado.
		beq .LwhileEste															@; En caso de ser iguales, se salta a la 
		bne .LendSwitch

.LwhileSur:
		add r5, r6																@; Actualizar índice de acceso a la matriz.
		add r1, #1																@; Actualizar número de fila en la que se encuentra la búsqueda para interrumpirla.
		cmp r1, #ROWS															@; while (f < ROWS ...
		bge .LendSwitch		
		ldrb r3, [r4, r5]
		and r3, #GEL_MASK
		cmp r7, r3																@; ... && R7 (elemento original) == R2 (nuevo elemento cargado) )
		addeq r0, #1															@; Nuevo elemento igual encontrado.
		beq .LwhileSur															@; En caso de ser iguales, se salta a la 
		bne .LendSwitch

.LwhileOeste:
		sub r5, #1																@; Actualizar índice de acceso a la matriz.
		sub r2, #1																@; Actualizar número de columna en la que se encuentra la búsqueda para interrumpirla.
		cmp r2, #0																@; while (c >= 0 ...
		blt .LendSwitch		
		ldrb r3, [r4, r5]
		and r3, #GEL_MASK
		cmp r7, r3																@; ... && R7 (elemento original) == R2 (nuevo elemento cargado) )
		addeq r0, #1															@; Nuevo elemento igual encontrado.
		beq .LwhileOeste														@; En caso de ser iguales, se salta a la 
		bne .LendSwitch

.LwhileNorte:
		sub r5, r6																@; Actualizar índice de acceso a la matriz.
		sub r1, #1																@; Actualizar número de fila en la que se encuentra la búsqueda para interrumpirla.
		cmp r1, #0																@; while (f >= 0 ...
		blt .LendSwitch		
		ldrb r3, [r4, r5]
		and r3, #GEL_MASK
		cmp r7, r3																@; ... && R7 (elemento original) == R2 (nuevo elemento cargado) )
		addeq r0, #1															@; Nuevo elemento igual encontrado.
		beq .LwhileNorte														@; En caso de ser iguales, se salta a la 
		bne .LendSwitch
.LendSwitch:
		pop {r1 - r7, pc}														


@;TAREA 1F;
@; baja_elementos(*matriz): rutina para bajar elementos hacia las posiciones
@;	vacías, primero en vertical y después en diagonal; cada llamada a la función
@;	baja múltiples elementos una posición y devuelve cierto (1) si se ha
@;	realizado algún movimiento, o falso (0) si no se ha movido ningún elemento.
@;	Restricciones:
@;		* para las casillas vacías de la primera fila se generarán nuevos
@;			elementos, invocando la rutina mod_random() (ver fichero
@;			'candy1_init.s')
@;	Parámetros:
@;		R0 = dirección base de la matriz de juego
@;	Resultado:
@;		R0 = 1 indica se ha realizado algún movimiento, de modo que pueden
@;				quedar movimientos pendientes; 0 si no ha movido nada 
	.global baja_elementos
baja_elementos:
		push {r4, lr}
		mov r4, r0																@; Desplazamiento de la dirección de memoria de la matriz a R4 para poder comunicar dicha dirección
																				@; a las rutinas de soporte y utilizar R0 para el retorno final de la rutina.
		bl baja_verticales														@; Llamada a la función baja verticales.
		cmp r0, #0																@; Si R0 = 0 ...
		bleq baja_laterales														@; ... quiere decir que no se han conseguido realizar caídas verticales y hay que realizar diagonales.
			
		pop {r4, pc}															@; En R0 ya queda cargado si se ha realizado o no algún movimiento.



@;:::RUTINAS DE SOPORTE:::



@; baja_verticales(mat): rutina para bajar elementos hacia las posiciones vacías
@;	en vertical; cada llamada a la función baja múltiples elementos una posición
@;	y devuelve cierto (1) si se ha realizado algún movimiento.
@;	Parámetros:
@;		R4 = dirección base de la matriz de juego
@;	Resultado:
@;		R0 = 1 indica que se ha realizado algún movimiento; 0 si no ha movido nada  
baja_verticales:
		push {r1 - r3, r5 - r7, lr}
		mov r0, #0																@; Inicialmente se supone que no se ha movido ningún elemento.
		mov r1, #ROWS															
		mov r2, #COLUMNS														@; Es necesario cargar ROWS y COLUMNS en un registro para poder realizar la multiplicación
																				@; para acceder al último elemento de la matriz (último índice).
												
		mul r2, r1, r2															
		sub r2, #1																@; R2 = índice. Se podría realizar la multiplicación con la fórmula de acceso a la matriz, pero en 
																				@; este caso resulta más sencillo y eficiente calcular el área de dicha matriz y restar uno para 
																				@; acceder al último elemento.
.LforVert:																		@; Dado que en nuestro caso la matriz va a estar compuesta de una fila, podemos incrementar la 
																				@; eficiencia haciendo la primera vuelta del bucle for directamente. EN CASO DE QUE LA MATRIZ DE
																				@; JUEGO CAMBIARA Y PUDIERA NO TENER FILAS, DICHA ESTRATEGIA NO FUNCIONARÍA (no es algo esperado
																				@; en nuestro programa, a parte de ser algo ilógico).
		ldrb r1, [r4, r2]														@; R1 = matriz[i][j];
@;.Lif:		
		tst r1, #GEL_MASK														@; Comprovación de si se trata un espacio vacío (sin importar el tipo de gelatina, aplicando 
																				@; la misma máscara aplicada en la rutina 1E).
		bne .LfinifVert															@; Si en R1 no hay un espacio vacío, el resultado que evalúa tst es diferente de 0, poniendo el
																				@; flag de z en 0 (not equal). En cambio, si se trata de un espacio vacío, el resultado será 0,
																				@; y la instrucción tst pondrá el flag de z en 1 (equal).
		mov r3, r2																@; Se guarda en r3 el índice de recorrido actual para poder realizar el recorrido por toda la columna
																				@; sin perder el índice sobre el cual se está recorriendo actualmente la totalidad de la matriz (el 
																				@; bucle for principal).
		sub r3, #COLUMNS														@; Desplazamiento una posición hacia arriba (movimiento en columna).
.Lwhile:		
		ldrb r6, [r4, r3]														@; Carga del elemento superior.
		tst r6, #GEL_MASK														@; Filtro de la gelatina para comprobar tipo de bloque.
		beq .Lfinwhile															@; Bloque vacío, se acaba la búsqueda.
		mvn r5, r6
		tst r5, #0x0F															@; Comprobar si es un hueco.
		beq .Lcontinue															@; Nueva vuelta, se salta esta posición.
		tst r5, #GEL_MASK														@; Verificar si no es un bloque sólido.
		beq .Lfinwhile															@; Se acaba la búsqueda.
		@; Es un elemento válido, se procede a realizar el intercambio.
		and r7, r6, #GEL_MASK													@; Filtrar los bits del tipo de gelatina del elemento encontrado para obtener el tipo de elemento puro.
		and r1, #ELEM_MASK														@; Filtrar los bits del elemento original para obtener el tipo de gelatina.
		orr r7, r1																@; Con una or, combinar los bits de elemento del nuevo elemento a desplazar con los bits de la gelatina del 
																				@; primer hueco localizado antes de entrar en el bucle while.
		strb r7, [r4, r2]														@; Guardar elemento válido en la posición de la matriz en la cual se ubicaba la búsqueda antes de entrar 
																				@; al bucle while.
		and r6, #ELEM_MASK														@; En R1 se guarda un elemento vacío del tipo de gelatina que se ha leído primeramente.
		strb r6, [r4, r3]														@; Guardar en la nueva posición un 0.
		mov r0, #1																@; Se ha logrado desplazar un elemento verticalmente.
		b .Lfinwhile
.Lcontinue:
		sub r3, #COLUMNS														@; Desplazamiento una posición hacia arriba (movimiento en columna).
		cmp r3, #0
		bge .Lwhile																@; Sí (índice < 0), se ha acabado la búsqueda de este bucle while, y se finaliza el bucle, en caso contrario,
																				@; volver a repetir la iteración hasta encontrar el elemento deseado.
.Lfinwhile:		
.LfinifVert:																	@; finin y finwhile referencian el mismo punto de continuidad, se utilizan dos etiquetas distintas para
																				@; diferenciar claramente desde donde se puede llegar a este punto y mejorar legibilidad (evitando usar
																				@; etiquetas de finif dentro del bucle while, hecho que puede causar conclusion.
		sub r2, #1																@; índice--;
		cmp r2, #COLUMNS
		bhs .LforVert															@; índice < COLUMNS -> fin bucle for (se ha recorrido toda la matriz hasta la segunda fila correctamente).
@;.Lfinfor:
		bl genera_aleatorios													@; Se generan los elementos aleatorios para la primera fila (o inferiores) de la matriz.
		pop {r1 - r3, r5 - r7, pc}


@; baja_laterales(mat): rutina para bajar elementos hacia las posiciones vacías
@;	en diagonal; cada llamada a la función baja múltiples elementos una posición
@;	y devuelve cierto (1) si se ha realizado algún movimiento.
@;	Parámetros:
@;		R4 = dirección base de la matriz de juego
@;	Resultado:
@;		R0 = 1 indica que se ha realizado algún movimiento; 0 si no ha movido nada. 
baja_laterales:
		push {r1 - r3, r5 - r9, lr}												@; Como en la rutina 1E, R0 no se debe apilar debido a que es el valor a retornar.
		
		mov r0, #0																@; Inicialmente se supone que no se ha movido ningún elemento.
		mov r2, #ROWS															
		mov r5, #COLUMNS														@; Es necesario cargar ROWS y COLUMNS en un registro para poder realizar la multiplicación
																				@; para acceder al último elemento de la matriz (último índice). A diferencia de la rutina 
																				@; 1E, donde se podía hacer el acceso interpretando la matriz como un vector puesto que las
																				@; comprobaciones necesarias dentro de la rutina así lo permiten (comprobar si el índice es
																				@; menor a 0 para evitar salir de rango puesto que solo se recorre la matriz verticalmente, 
																				@; o comprobar que es menor al número de columnas para finalizar el recorrido), en este caso
																				@; es necesario tener constancia de la fila de la matriz como mínimo para poder determinar
																				@; si los elementos lateralmente superiores existen o no (solo con el índice no se puede 
																				@; determinar, puesto que se puede dar el caso de existir el índice de la matriz al analizar-
																				@; se como vector pero no ser el índice correcto en realidad).
		mul r2, r5, r2
		sub r2, #1																@; Índice de recorrido de la matriz.
		sub r5, #1																@; Reajuste del índice de la columna.
.LforLat:																		@; Dado que en nuestro caso la matriz va a estar compuesta de una fila, podemos incrementar la 
																				@; eficiencia haciendo la primera vuelta del bucle for directamente. EN CASO DE QUE LA MATRIZ DE
																				@; JUEGO CAMBIARA Y PUDIERA NO TENER FILAS, DICHA ESTRATEGIA NO FUNCIONARÍA (no es algo esperado
																				@; en nuestro programa, a parte de ser algo ilógico).
		ldrb r1, [r4, r2]														@; R1 = matriz[i][j];
@;.LifLat:		
		tst r1, #GEL_MASK														@; Comprovación de si se trata un espacio vacío (sin importar el tipo de gelatina, aplicando 
																				@; la misma máscara aplicada en la rutina 1E).
		bne .LfinifLat															@; Si en R1 no hay un espacio vacío, el resultado que evalúa tst es diferente de 0, poniendo el
																				@; flag de z en 0 (not equal). En cambio, si se trata de un espacio vacío, el resultado será 0,
																				@; y la instrucción tst pondrá el flag de z en 1 (equal).																
		sub r3, r2, #COLUMNS													@; Carga del índice de búsqueda del elemento superior.
		ldrb r6, [r4, r3]														@; Posición inmediatamente superior.
		tst r6, #GEL_MASK														
		beq .Lthen																@; Filtro de valor de elemento sin tener en cuenta las máscaras, si el resultado de dicho filtro
																				@; és igual a 0 (flag de z = 1, por eso la predicación eq), se trata de un elemento vacío, 
																				@; validando la posibilidad de intercambio lateral.
		mvn r6, r6
		tst r6, #GEL_MASK	
		beq .Lthen																@; Si se niega el elemento y se aplica de nuevo el filtro con la instrucción tst, el resultado
																				@; será 0 en caso de que originalmente los bits de elemento fueran originalmente todos 1, 
																				@; tratándose o de un hueco o un bloque sólido, casos en los que también se puede intentar
																				@; realizar el intercambio lateral.
		b .LfinifLat															@; El elemento inmediatamente superior es un elemento válido, se continua con el recorrido.
.Lthen:
		mov r7, r5																@; Guardado del índice de columna actual.
		sub r7, #1																
		cmp r7, #0																@; Si no existe la posición izquierda ...
		blt .LnoLeft															@; ... consultar posibilidad sin izq.
		add r7, #2																
		cmp r7, #COLUMNS														@; Si existe la posición derecha y la izquierda ...
		blo .LcalcPos															@; ... calcular posición con ayuda de mod_random.
		@; CASO 1: No existe la derecha pero si la izquierda, calcular posibilidad con izquierda.
		sub r3, #1															
		ldrb r6, [r4, r3]														
		tst r6, #GEL_MASK														@; Si el elemento está vacío ...
		beq .LfinifLat															@; ... finalizar intento de intercambio.								
		mvn r7, r6
		tst r7, #GEL_MASK														@; Si el elemento es un bloque sólido o un hueco ...
		beq .LfinifLat															@; ... finalizar intento de intercambio.
		b .Lmove																@; INTERCAMBIO VÁLIDO, REALIZARLO.
.LnoLeft:
		add r7, #2															
		cmp r7, #COLUMNS														@; Si no existe la posición derecha ni la izquierda ...
		bge .LfinifLat															@; ... final de condicional.
		@; CASO 2: No existe la izquierda pero si la derecha, calcular posibilidad con derecha.
		add r3, #1																
		ldrb r6, [r4, r3]														
		tst r6, #GEL_MASK														@; Si el elemento está vacío ...
		beq .LfinifLat															@; ... finalizar intento de intercambio.								
		mvn r7, r6
		tst r7, #GEL_MASK														@; Si el elemento es un bloque sólido o un hueco ...
		beq .LfinifLat															@; ... finalizar intento de intercambio.
		b .Lmove																@; INTERCAMBIO VÁLIDO, REALIZARLO.
.LcalcPos:	
		@; CASO 3: Existen las dos posibilidades, calcular ambas.
		@; Comprobación del elemento izquierdo.
		mov r7, #0b11															@; Inicialización para controlar la existencia de los elementos.
		sub r3, #1
		ldrb r6, [r4, r3]														
		tst r6, #GEL_MASK														@; Si el elemento está vacío ...
		andeq r7, #0b10															@; ... byte0 = 0, elemento no válido.
		beq .LtestTheOther														@; ... intentar la otra posición.								
		mvn r9, r6
		tst r9, #GEL_MASK														@; Si el elemento es un bloque sólido o un hueco ...
		andeq r7, #0b10															@; ... byte0 = 0, elemento no válido.
																				@; El elemento es válido, se salta a la posición para ejecutar el movimiento.
.LtestTheOther:
		@; Comprobación del elemento derecho.
		add r3, #2
		ldrb r8, [r4, r3]
		tst r8, #GEL_MASK														@; Si el elemento está vacío ...
		andeq r7, #0b01															@; byte1 = 0, elemento no válido.
		beq .Lconclusion														@; ... finalizar el intercambio como no válido.							
		mvn r9, r8
		tst r9, #GEL_MASK														@; Si el elemento es un bloque sólido o un hueco ...
		andeq r7, #0b01															@; byte1 = 0, elemento no válido.
		@; No hace falta poner instrucción de beq .Lconclusion, puesto que se ejecuta secuencialmente.
.Lconclusion:
		@; Una vez analizados los dos elementos, se escoge el correcto por random o por validez (o ninguno si no lo hay). Así se evita entrar en la rutina mod_random de coste lineal O(n) 
		@; con varias cargas sobre memoria.
		tst r7, #0b11
		beq .LfinifLat															@; Los dos bits a 0, ambos elementos inválidos, se salta a la siguiente.
		mvn r9, r7
		tst r9, #0b11
		beq .LselectRandom														@; Ambos son válidos, seleccionar con la rutina mod random.
		tst r7, #0b01															@; Si este tst evalúa a 0, byte0 = 0 (el otro es 1 porque se ha descartado el caso de que sean iguales con 
																				@; el tst anterior.
		moveq r6, r8															@; Se carga sobre el r6 el r8 para realizar el move.
		@; En caso contrario, el elemento válido es el izquierdo ya cargado sobre R6, no hace falta hacer otro condicional ni ningún movimiento adicional.
		subne r3, #2															@; Cargar sobre R3 la dirección del segundo elemento.
		b .Lmove																@; Sea cual sea el válido, se puede realizar el movimiento.

.LselectRandom:
		mov r9, r0																@; Se guarda el valor actual de R0.
		mov r0, #2																@; Se genera un aleatorio entre 2 números (0 o 1).
		bl mod_random
		cmp r0, #1																@; Si mod_random genera 1 ...
		moveq r6, r8															@; ... se escoge el elemento derecho. 
		@; En caso contrario, se escoge el izquierdo, que ya se mantiene en el registro R6, sin necesidad de realizar un move.	
		subne r3, #2															@; Volver a la dirección de memoria del izquierdo.
		mov r0, r9																@; Se recupera el valor perdido de R0 anteriormente.
		@; No hace falta ejecutar la instrucción de salto a .Lmove puesto que se ejecuta secuencialmente.

.Lmove:																			@; Antes de entrar a esta parte del código, el elemento debe estar cargado en R6 y en R3 debe encontrarse el 
																				@; índice de la posición para desplazar.
		and r7, r6, #GEL_MASK													@; Filtrar los bits del tipo de gelatina del elemento encontrado para obtener el tipo de elemento puro.
		and r1, #ELEM_MASK														@; Filtrar los bits del elemento original para obtener el tipo de gelatina.
		orr r7, r1																@; Con una or, combinar los bits de elemento del nuevo elemento a desplazar con los bits de la gelatina del 
																				@; primer hueco localizado antes de entrar en el bucle while.
		strb r7, [r4, r2]														@; Guardar elemento válido en la posición de la matriz en la cual se ubicaba la búsqueda antes de entrar 
																				@; al bucle while.
		and r6, #ELEM_MASK														@; En R1 se guarda un elemento vacío del tipo de gelatina que se ha leído primeramente.
		strb r6, [r4, r3]														@; Guardar en la nueva posición un 0.
		mov r0, #1																@; Se ha logrado desplazar un elemento verticalmente.
.LfinifLat:
		sub r2, #1																@; índice--;
		cmp r5, #0
		moveq r5, #COLUMNS - 1													@; Nueva fila accedida, nueva columna reiniciada.
		subne r5, #1															@; Si el índice está en la misma fila, decrementa la columna.
		cmp r2, #COLUMNS
		bhs .LforLat
@;.LfinforLat
		pop {r1 - r3, r5 - r9, pc}

@; genera_aleatorios(mat): rutina para generar nuevos elementos en la posición vacía más alta de cada columna
@; En caso de toparse con un hueco, genera a ser posible un nuevo elemento en la casilla vacía inferior.
@; En caso de toparse con un bloque sólido, ignora dicho comportamiento.
@; Se ha decidido encapsular este comportamiento en otro procedimiento para mantener una mínima legibilidad.
@; Parámetros:
@; 		r4 -> matriz de juego
genera_aleatorios:
		push {r1 - r3, r5, lr}
		mov r5, #0																@; Índice de desplazamiento por la matriz. Se podría utilizar R0, pero dado que dicho registro
																				@; se necesita para las posibles llamadas a mod_random, se ha decidido no utilizarlo
																				@; y aprovechar el catálogo de registros que ARM de 32 bits ofrece.
		mov r1, #ROWS															
		mov r2, #COLUMNS														@; Es necesario cargar ROWS y COLUMNS en un registro para poder realizar la multiplicación
																				@; para acceder al último elemento de la matriz (último índice).
												
		mul r1, r2, r1															
		sub r1, #1																@; R2 = índice. Se podría realizar la multiplicación con la fórmula de acceso a la matriz, pero en 
																				@; este caso resulta más sencillo y eficiente calcular el área de dicha matriz y restar uno para 
																				@; acceder al último elemento.
.LforAleat:																		@; La primera iteración siempre se realiza (no se espera una matriz de 0x0 elementos).
		ldrb r2, [r4, r5]
		tst r2, #GEL_MASK														@; Comprovación de si se trata un espacio vacío (sin importar el tipo de gelatina, aplicando 
																				@; la misma máscara aplicada en la rutina 1E).
		moveq r3, r5
		beq .LintroduceElemento													@; Si en R2 hay un espacio vacío, se procede a introducir aleatoriamente un elemento, conservando la gelatina.
		@; Si no se salta a introducir el elemento, hay que comprobar que tipo de elemento tenemos.
		cmp r2, #15																@; Dado que el hueco es un elemento no influenciado por los tipos de gelatina, se puede realizar directamente
																				@; la comparación.
		bne .LcontinueAleat														@; Si no es un hueco, se continua el recorrido, puesto que será un elemento normal o un bloque sólido.
		mov r3, r5
.LwhileAleat:
		add r3, #COLUMNS														@; Se avanza una fila.
		cmp r3, r1
		bhs .LcontinueAleat														@; Se ha acabado de recorrer la fila sin éxito en el intercambio.
		ldrb r2, [r4, r3]									
		tst r2, #GEL_MASK														@; Comprovación de si se trata un espacio vacío (sin importar el tipo de gelatina, aplicando 
																				@; la misma máscara aplicada en la rutina 1E).
		beq .LintroduceElemento
		cmp r2, #15																@; Dado que el hueco es un elemento no influenciado por los tipos de gelatina, se puede realizar directamente
																				@; la comparación.
		beq .LwhileAleat														@; Nueva vuelta, se salta esta posición.
		b .LcontinueAleat														@; Ni un elemento vacío ni un hueco, se salta a la siguiente columna para continuar mirando.
.LintroduceElemento:															@; Para introducir el elemento, en R2 debe estar cargado el elemento originalmente leído (para poder aplicar
																				@; la máscara al nuevo generado) y en R3 el índice de la matriz donde se guarda el aleatorio.
		and r2, #ELEM_MASK														@; Se guardan los bits de gelatina para aplicar sobre el nuevo elemento generado.																
		mov r0, #6																@; Se quiere generar un elemento de entre 6 posibles (0 - 5).
		bl mod_random
		add r0, #1																@; Se reajusta el rango del elemento generado para cumplir con las especificaciones del nuevo hueco (1 - 6)
		orr r2, r0																@; Se aplican sobre R0 (elemento generado) los bits de gelatina que se habían obtenido previamente.
		strb r2, [r4, r3]														@; Se almacena dicho elemento en la posición de la matriz indicada por R3.
.LcontinueAleat:
		add r5, #1																@; índice++;
		cmp r5, #COLUMNS														@; Si índice < num_de_columnas ...
		blo .LforAleat															@; ... continuar con el recorrido por la fila.
@;.LfinforAleat
		pop {r1 - r3, r5, pc}
.end
