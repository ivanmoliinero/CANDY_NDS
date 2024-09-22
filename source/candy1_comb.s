@;=                                                               		=
@;=== candy1_comb.s: rutinas para detectar y sugerir combinaciones    ===
@;=                                                               								=
@;=== Programador tarea 1G: eric.garcia@estudiants.urv.cat		      						  ===
@;=== Programador tarea 1H: ivan.molinero@estudiants.urv.cat (genera_posiciones)			  ===
@;===						javier.mejias@estudiants.urv.cat (detecta_orientacion)			  ===
@;=                                                             	 							=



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
		push {lr}
		
		
		pop {pc}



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
	.global sugiere_combinacion
sugiere_combinacion:
		push {lr}
		
		
		pop {pc}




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
		tst r4, #0b01																			@; Comprobar sentido de intercambio (izquierda/arriba, derecha/abajo).
		moveq r5, #1																			@; Si el tst evalua a 1 (Z = 0), el sentido es a la izquierda o arriba, en ambos casos debemos restar 1 al registro de soporte.
		movne r5, #-1																			@; En caso contario, el sentido es a la derecha o hacia abajo, y en ambos casos se debe incrementar dicho registro.
		tst r4, #0b10																			@; Comprobación de posición (vertical o horizontal).
		addne r2, r5																			@; En caso de evaluarse el tst a 1 (Z = 0), las orientaciones son horizontales, el índice sobre el que hay que operar es el 
																								@; de columnas.
		addeq r1, r5																			@; En caso contrario, la dirección es vertical, y se procederá a modificar el índice de filas.
		@; En caso de que r5 sea -1 debido a la orientación, se restará automáticamente de la fila o columna proporcionada.
		strb r2, [r0]
		strb r1, [r0, #1]																		@; Almacenamiento de ambas posiciones en el vector de posiciones proporcionado (primero columnas, luego filas).				
		
		@; SEGUNDO PASO: Generar las coordenadas de las posiciones que completan la secuencia (x2, y2 / x3, y3).
		tst r3, #0b100																			@; Comprobar posición relativa de la fila inicial respecto al resto de elementos. 
		bne .Lmiddle																			@; La posición inicial está en el centro de las otras dos que completan la secuencia, se realiza un tratamiento 
																								@; especial.
		tst r3, #0b10																			@; Comprobar sentido de la secuencia (este/sur, oeste/norte).
		moveq r5, #1																			@; Si el movimiento es horizontal, el índice de desplazamiento se verá modificado en una unidad positiva.
		movne r5, #-1																			@; Si el movimiento es vertical, el índice de desplazamiento se verá modificado en una unidad negativa.
		tst r3, #0b01																			@; Comprobar la dirección de secuencia (horizontal, vertical).
		addeq r2, r5																			@; Si la orientación es horizontal, modificar índice de columna
		addne r1, r5																			@; En caso contrario, modificar el de fila.
		strb r2, [r0, #3]
		strb r1, [r0, #4]																		@; Cargar nueva posición.
		addeq r2, r5	
		addne r1, r5
		strb r2, [r0, #5]
		strb r2, [r0, #6]																		@; Repetir el proceso para la segunda posición.
		@; Se ha evitado hacer un bucle puesto que no se requiere realizar más de dos iteraciones, y comportaría ir incrementando un índice e ir realizando comparaciones y saltos innecesarios para el poco número
		@; de iteraciones que se deben realizar.
		
.Lmiddle:	
		tst r3, #0b01																			@; Comprobar dirección de la secuencia.
		subeq r2, #1																			@; Si el tst evalúa a 1 (Z = 0), significa que la orientación es horizontal, se modifican las columnas.
		subne r1, #1																			@; En caso contrario, la orientación es horizontal, y se decrementa el índice de filas.
		strb r2, [r0, #3]
		strb r1, [r0, #4]																		@; Cargar nueva posición.
		addeq r2, #2
		addne r1, #2																			@; Se reajusta el índice de filas o columnas según la orientación ya determinada en el anterior tst para saltar 2
																								@; posiciones hacia adelante para leer el último elemento de la secuencia (el del medio, p.i., se salta).
		strb r2, [r0, #4]
		strb r1, [r0, #5]																		@; Cargar nueva posición.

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
		push {lr}
		
		
		pop {pc}



.end
