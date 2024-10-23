@;=                                                        				=
@;=== candy1_conf.s: variables globales de configuración del juego    ===
@;=                                                       	        	=
@;=== Analista-programador: santiago.romani@urv.cat				  	  ===
@;=                                                       	        	=


@;-- .data. variables (globales) inicializadas ---
.data


@; límites de movimientos para cada nivel;
@;	los límites corresponderán a los niveles 0, 1, 2, ..., hasta MAXLEVEL-1
@;						(MAXLEVEL está definida en 'include/candy1_incl.h')
@;	cada límite debe ser un número entre 3 y 99.
		.global max_mov
	max_mov:	.byte 20, 27, 31, 45, 52, 32, 21, 90, 50 


@; objetivo de puntos para cada nivel;
@;	si el objetivo es cero, se supone que existe otro reto para superar el
@;	nivel, por ejemplo, romper todas las gelatinas.
@;	el objetivo de puntos debe ser un número menor que cero, que se irá
@;	incrementando a medida que se rompan elementos.
		.align 1
		.global pun_obj
	pun_obj:	.hword -1000, -830, -500, 0, -240, -500, -200, -900, 0



@; mapas de configuración de la matriz;
@;	cada mapa debe contener tantos números como posiciones tiene la matriz,
@;	con el siguiente significado para cada posicion:
@;		0:		posición vacía (a rellenar con valor aleatorio)
@;		1-6:	elemento concreto
@;		7:		bloque sólido (irrompible)
@;		8+:		gelatina simple (a sumarle código de elemento)
@;		16+:	gelatina doble (a sumarle código de elemento)
		.global mapas
	mapas:

	@; Mapas de test para 1A-1B

	@; mapa 0: todo aleatorio
		.byte 0,0,0,0,0,0,0,0,0
		.byte 0,0,0,0,0,0,0,0,0
		.byte 0,0,0,0,0,0,0,0,0
		.byte 0,0,0,0,0,0,0,0,0
		.byte 0,0,0,0,0,0,0,0,0
		.byte 0,0,0,0,0,0,0,0,0
		.byte 0,0,0,0,0,0,0,0,0
		.byte 0,0,0,0,0,0,0,0,0
		.byte 0,0,0,0,0,0,0,0,0

	@; mapa 1: paredes horizontales y verticales
		.byte 0,0,0,0,0,0,0,0,0
		.byte 0,0,0,0,0,0,0,0,0
		.byte 0,7,7,7,7,7,0,0,0
		.byte 0,7,0,0,0,0,0,0,0
		.byte 0,7,0,0,0,7,7,7,7
		.byte 0,7,0,0,0,0,0,0,7
		.byte 0,0,0,0,0,0,0,0,7
		.byte 0,0,7,7,7,7,0,0,7
		.byte 0,0,0,0,0,0,0,0,7

	@; mapa 2: huecos y bloques sólidos
		.byte 15,15,7,15,0,0,0,0,0
		.byte 0,15,15,7,15,0,0,0,15
		.byte 0,0,0,0,0,15,0,0,15
		.byte 0,0,0,0,0,0,7,7,7
		.byte 0,0,0,0,0,0,0,15,15
		.byte 15,0,15,15,0,0,0,0,15
		.byte 0,0,15,0,0,0,0,0,0
		.byte 0,0,0,0,0,15,0,0,0
		.byte 0,0,0,0,0,0,0,0,15
	
	@; mapa 3: gelatinas simples
		.byte 0,0,0,8,8,8,0,0,15
		.byte 0,0,0,0,8,0,0,0,15
		.byte 0,0,8,8,8,8,0,0,15
		.byte 0,0,8,0,8,0,0,0,15
		.byte 0,0,8,0,8,0,0,0,15
		.byte 0,0,8,0,8,0,0,0,15
		.byte 0,0,8,8,8,8,0,0,15
		.byte 0,0,0,0,0,0,0,0,15
		.byte 0,0,0,0,0,0,0,0,15

	@; mapa 4: gelatinas dobles (+ elementos prefijados)
		.byte 0,15,0,15,0,7,0,15,15
		.byte 0,0,7,0,0,7,0,0,15
		.byte 10,3,8,1,1,8,3,3,0
		.byte 10,1,9,0,0,20,3,4,7
		.byte 17,2,15,15,3,19,4,3,15
		.byte 3,2,10,0,0,20,0,15,0
		.byte 2,3,15,0,0,16,0,0,15
		.byte 0,0,8,0,0,8,0,0,0
		.byte 0,4,7,0,0,7,0,0,15

	@; mapa 5: secuencias en horizontal de 3, 4 y 5 elementos
		.byte 1,1,1,15,2,2,2,2,7
		.byte 3,3,3,3,3,15,7,7,15
		.byte 4,1,4,4,4,4,15,7,15
		.byte 1,4,4,2,6,3,7,0,15
		.byte 5,2,2,15,5,5,5,5,5
		.byte 6,5,5,2,5,6,6,6,15
		.byte 15,7,6,6,6,7,7,7,7
		.byte 7,7,7,15,7,7,7,15,15
		.byte 15,15,7,15,15,15,7,15,15

	@; mapa 6: secuencias en vertical de 3, 4 y 5 elementos
		.byte 1,3,4,1,5,6,2,15,15
		.byte 1,3,1,4,2,5,7,15,15
		.byte 1,3,4,4,2,5,15,7,15
		.byte 2,3,4,2,6,15,2,7,15
		.byte 2,3,4,15,6,6,5,7,15
		.byte 2,7,4,3,5,15,6,7,15
		.byte 2,7,15,6,6,5,6,7,7
		.byte 7,15,15,7,7,5,6,7,15
		.byte 15,15,7,15,15,5,7,15,15

	@; mapa 7: combinaciones cruzadas (hor/ver) de 5, 6 y 7 elementos
		.byte 15,15,7,15,15,7,15,15,15
		.byte 1,2,3,3,4,3,7,0,15
		.byte 1,2,7,5,3,7,7,0,15
		.byte 4,1,1,2,3,8,7,0,15
		.byte 1,4,4,2,6,3,7,0,15
		.byte 4,2,2,5,2,2,7,0,15
		.byte 4,5,5,2,5,5,7,0,15
		.byte 7,8,1,5,4,6,8,0,15
		.byte 8,8,8,8,8,8,8,0,15
		
	@; mapa 8: no hay combinaciones ni secuencias
		.byte 15,15,15,15,15,15,15,15,15
		.byte 15,15,15,15,15,15,15,15,15
		.byte 1,2,3,3,7,3,15,15,15
		.byte 1,2,7,5,3,7,15,15,15
		.byte 7,1,1,2,3,9,15,15,15
		.byte 1,4,20,10,9,6,15,15,15
		.byte 6,18,22,5,6,2,15,15,15
		.byte 12,5,4,3,11,5,15,15,15
		.byte 7,7,17,19,4,6,15,15,15

	@; mapas de configuracion especificos para la funcion inicializa_matriz +++++++++++++++++++++++
	@; mapa 9: elementos vacios -> posiciones aleatorias manteniendo códigos de gelatina 
		.byte 0, 8, 16, 0, 8, 16, 0, 8, 16
		.byte 0, 8, 16, 0, 8, 16, 0, 8, 16
		.byte 0, 8, 16, 0, 8, 16, 0, 8, 16
		.byte 0, 8, 16, 0, 8, 16, 0, 8, 16
		.byte 0, 8, 16, 0, 8, 16, 0, 8, 16
		.byte 0, 8, 16, 0, 8, 16, 0, 8, 16
		.byte 0, 8, 16, 0, 8, 16, 0, 8, 16
		.byte 0, 8, 16, 0, 8, 16, 0, 8, 16
		.byte 0, 8, 16, 0, 8, 16, 0, 8, 16

	@; mapa 10: se colocan consecutivamente 2 bloques iguales (no hueco y no solido) i se deja un tercero aleatorio,
	@; 	con el objetivo de verificar que la función no genere secuencias nuevas
	@; Se debe tener en cuenta que cabe la posibilidad de que se generen secuencias en caso de que haya valores
	@; definidos diferentes de huecos, bloques solidos o huecos, ya que el algoritmo tiene en cuenta comprovar las secuencias
	@; "mirando hacia atras", és decir, teniendo cuidado de no formar secuencias únicamente con lo que el algoritmo ha generado anteriormente,
	@; pero en caso de haber por exemplo -> 0, 4, 4 -> podria generarse un 4 perfectamente en el elemento aleatorio, ya que los cuatros posteriores
	@; no estan contemplados. No hay problema ya que el algoritmo tiene en cuenta esta situación y la permite sin problema. Además puede interesarnos crear
	@; secuencias forzadas al inicio de cada mapa para dar al usuario un par de secuencias que animen el inicio de nivel
		.byte 1,  2,  3,  4,  5,  6,  6,  0,  6
		.byte 1,  2,  3,  4,  5,  6,  6,  8,  6
		.byte 0,  0,  0,  0,  0,  9,  9,  0,  9
		.byte 1,  2,  3,  4,  5,  10, 10, 16, 10
		.byte 1,  2,  3,  4,  5,  11, 11, 16, 11
		.byte 8,  8,  8,  8,  8,  12, 12, 8,  12
		.byte 1,  2,  3,  4,  5,  17, 17, 0,  17
		.byte 1,  2,  3,  4,  5,  18, 18, 16, 18
		.byte 16, 16, 16, 16, 16, 19, 19, 0,  19
	
	@; mapa 11: elementos tales como {huecos, solidos, no vacios}, no deben ser alterados
		.byte 7, 15, 1, 2, 3, 4, 18, 23, 12
		.byte 7, 15, 1, 2, 3, 4, 18, 23, 12
		.byte 7, 15, 1, 2, 3, 4, 18, 23, 12
		.byte 7, 15, 1, 2, 3, 4, 18, 23, 12
		.byte 7, 15, 1, 2, 3, 4, 18, 23, 12
		.byte 7, 15, 1, 2, 3, 4, 18, 23, 12
		.byte 7, 15, 1, 2, 3, 4, 18, 23, 12
		.byte 7, 15, 1, 2, 3, 4, 18, 23, 12
		.byte 7, 15, 1, 2, 3, 4, 18, 23, 12


	@; mapas de configuracion especificos para la funcion recombina_elementos +++++++++++++++++++++++
	@; mapa 12: solidos, huecos, gelatinas -> no deben moverse
		.byte 7, 15, 0, 8, 16, 7, 15, 16, 8
		.byte 7, 15, 0, 8, 16, 7, 15, 16, 8
		.byte 7, 15, 0, 8, 16, 7, 15, 16, 8
		.byte 7, 15, 0, 8, 16, 7, 15, 16, 8
		.byte 7, 15, 0, 8, 16, 7, 15, 16, 8
		.byte 7, 15, 0, 8, 16, 7, 15, 16, 8
		.byte 7, 15, 0, 8, 16, 7, 15, 16, 8
		.byte 7, 15, 0, 8, 16, 7, 15, 16, 8
		.byte 7, 15, 0, 8, 16, 7, 15, 16, 8

	@; mapa 13: se fuerza un mapa en el que se inicia con secuencias, pero dejando la posibilidad
	@; 	de que exista un estado recombinable del mapa que no las genere, de tal forma que se verifica
	@; 	que la funcion no genere secuencias
		.byte 15, 15, 15, 1,  1,  1,  2,  15, 15
		.byte 15, 15, 15, 15, 15, 15, 15, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 15, 15, 15
		.byte 3,  15, 15, 15, 15, 15, 15, 15, 15
		.byte 20, 15, 15, 15, 15, 15, 15, 15, 15
		.byte 20, 15, 15, 15, 15, 15, 15, 15, 22
		.byte 20, 15, 15, 15, 15, 15, 15, 15, 6
		.byte 15, 15, 15, 15, 15, 15, 15, 15, 22
		.byte 15, 15, 15, 6,  9,  9,  9,  15, 22

	@; mapa 14: se fuerza un mapa en el que se inicia con secuencias, pero dejando la posibilidad
	@; 	de que exista un estado recombinable del mapa que no las genere, de tal forma que se verifica
	@; 	que la funcion no genere secuencias
		.byte 15, 15, 15, 15, 15, 15, 15, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 15, 15, 15
		.byte 15, 15, 10, 15, 15, 15, 15, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 15, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 15, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 15, 15, 15
		.byte 15, 15, 1, 15, 15, 15, 15, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 15, 15, 15
		.byte 11, 10, 10, 15, 15, 15, 15, 15, 15

	@; Mapas de test para 1G

	@; mapa 0: todo aleatorio
		.byte 1,3,1,1,0,0,0,0,0
		.byte 0,0,0,0,0,0,0,0,0
		.byte 0,0,0,0,0,0,0,0,0
		.byte 0,0,0,0,0,0,0,0,0
		.byte 0,0,0,0,0,0,0,0,0
		.byte 0,0,0,0,0,0,0,0,0
		.byte 0,0,0,0,0,0,0,0,0
		.byte 0,0,0,0,0,0,0,0,0
		.byte 0,0,0,0,0,0,0,0,0

	@; mapa 1: paredes horizontales y verticales
		.byte 0,0,0,0,0,0,0,0,0
		.byte 0,0,0,0,0,0,0,0,0
		.byte 0,7,7,7,7,7,0,0,0
		.byte 0,7,0,0,0,0,0,0,0
		.byte 0,7,0,0,0,7,7,7,7
		.byte 0,7,0,0,0,0,0,0,7
		.byte 0,0,0,0,0,0,0,0,7
		.byte 0,0,7,7,7,7,0,0,7
		.byte 0,0,0,0,0,0,0,0,7

	@; mapa 2: huecos y bloques sólidos
		.byte 15,15,7,15,0,0,0,0,0
		.byte 0,15,15,7,15,0,0,0,15
		.byte 0,0,0,0,0,15,0,0,15
		.byte 0,0,0,0,0,0,7,7,7
		.byte 0,0,0,0,0,0,0,15,15
		.byte 15,0,15,15,0,0,0,0,15
		.byte 0,0,15,0,0,0,0,0,0
		.byte 0,0,0,0,0,15,0,0,0
		.byte 0,0,0,0,0,0,0,0,15
	
	@; mapa 3: gelatinas simples
		.byte 0,0,0,8,8,8,0,0,15
		.byte 0,0,0,0,8,0,0,0,15
		.byte 0,0,8,8,8,8,0,0,15
		.byte 0,0,8,0,8,0,0,0,15
		.byte 0,0,8,0,8,0,0,0,15
		.byte 0,0,8,0,8,0,0,0,15
		.byte 0,0,8,8,8,8,0,0,15
		.byte 0,0,0,0,0,0,0,0,15
		.byte 0,0,0,0,0,0,0,0,15

	@; mapa 4: gelatinas dobles (+ elementos prefijados)
		.byte 0,15,0,15,0,7,0,15,15
		.byte 0,0,7,0,0,7,0,0,15
		.byte 10,3,8,1,1,8,3,3,0
		.byte 10,1,9,0,0,20,3,4,7
		.byte 17,2,15,15,3,19,4,3,15
		.byte 3,2,10,0,0,20,0,15,0
		.byte 2,3,15,0,0,16,0,0,15
		.byte 0,0,8,0,0,8,0,0,0
		.byte 0,4,7,0,0,7,0,0,15

	@; mapa 5: secuencias en horizontal de 3, 4 y 5 elementos
		.byte 1,1,1,15,2,2,2,2,7
		.byte 3,3,3,3,3,15,7,7,15
		.byte 4,1,4,4,4,4,15,7,15
		.byte 1,4,4,2,6,3,7,0,15
		.byte 5,2,2,15,5,5,5,5,5
		.byte 6,5,5,2,5,6,6,6,15
		.byte 15,7,6,6,6,7,7,7,7
		.byte 7,7,7,15,7,7,7,15,15
		.byte 15,15,7,15,15,15,7,15,15

	@; mapa 6: secuencias en vertical de 3, 4 y 5 elementos
		.byte 1,3,4,1,5,6,2,15,15
		.byte 1,3,1,4,2,5,7,15,15
		.byte 1,3,4,4,2,5,15,7,15
		.byte 2,3,4,2,6,15,2,7,15
		.byte 2,3,4,15,6,6,5,7,15
		.byte 2,7,4,3,5,15,6,7,15
		.byte 2,7,15,6,6,5,6,7,7
		.byte 7,15,15,7,7,5,6,7,15
		.byte 15,15,7,15,15,5,7,15,15

	@; mapa 7: combinaciones cruzadas (hor/ver) de 5, 6 y 7 elementos
		.byte 15,15,7,15,15,7,15,15,15
		.byte 1,2,3,3,4,3,7,0,15
		.byte 1,2,7,5,3,7,7,0,15
		.byte 4,1,1,2,3,8,7,0,15
		.byte 1,4,4,2,6,3,7,0,15
		.byte 4,2,2,5,2,2,7,0,15
		.byte 4,5,5,2,5,5,7,0,15
		.byte 7,8,1,5,4,6,8,0,15
		.byte 8,8,8,8,8,8,8,0,15
		
	@; mapa 8: no hay combinaciones ni secuencias
		.byte 15,15,15,15,15,15,15,15,15
		.byte 15,15,15,15,15,15,15,15,15
		.byte 1,2,3,3,7,3,15,15,15
		.byte 1,2,7,5,3,7,15,15,15
		.byte 7,1,1,2,3,9,15,15,15
		.byte 1,4,20,10,9,6,15,15,15
		.byte 6,18,22,5,6,2,15,15,15
		.byte 12,5,4,3,11,5,15,15,15
		.byte 7,7,17,19,4,6,15,15,15

	@; mapa 9: 
		.byte 1, 1, 2, 1, 1, 2, 1, 1, 2
		.byte 2, 2, 1, 2, 2, 1, 2, 2, 1
		.byte 1, 1, 2, 1, 1, 2, 1, 1, 2
		.byte 2, 2, 1, 2, 2, 1, 2, 2, 1
		.byte 1, 1, 2, 1, 1, 2, 1, 1, 2
		.byte 2, 2, 1, 2, 2, 1, 2, 2, 1
		.byte 1, 1, 2, 1, 1, 2, 1, 1, 2
		.byte 2, 2, 1, 2, 2, 1, 2, 2, 1
		.byte 1, 1, 2, 1, 1, 2, 1, 1, 2

	@; mapa 10:
		.byte 15,3,15,15,15,15,15,15,15
		.byte 15,3,15,15,15,15,15,15,15
		.byte 19,4,15,15,15,15,15,15,15
		.byte 15,15,15,15,15,15,15,15,15
		.byte 15,15,15,15,15,15,15,15,15
		.byte 15,15,15,15,15,15,15,15,15
		.byte 15,15,15,15,15,15,15,15,15
		.byte 15,15,15,15,15,15,15,15,15
		.byte 15,15,15,15,15,15,15,15,15

	
	@; mapa 11: sin combinacion (sin gelatinas)
		.byte 1, 15, 15, 15, 15, 15, 15, 15, 15
		.byte 1, 15, 15, 15, 15, 15, 15, 15, 15
		.byte 2, 15, 15, 15, 15, 15, 15, 15, 15
		.byte 2, 15, 15, 15, 15, 15, 15, 15, 15
		.byte 1, 15, 15, 15, 15, 15, 15, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 15, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 15, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 15, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 15, 15, 15	

	@; mapa 12: sin combinacion (con gelatinas)
		.byte 15, 15, 15, 15, 15, 15, 15, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 15, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 15, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 9, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 9, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 11, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 11, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 9, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 15, 15, 15

	@; mapa 13: sin combinacion por bloque solido
		.byte 15, 15, 15, 15, 15, 15, 15, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 15, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 15, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 9, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 9, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 7, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 9, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 9, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 15, 15, 15

	@; mapa 14: sin combinacion por bloque hueco
		.byte 15, 15, 15, 15, 15, 15, 15, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 15, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 15, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 9, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 9, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 15, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 9, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 9, 15, 15
		.byte 15, 15, 15, 15, 15, 15, 15, 15, 15	

	@; mapa 15: solo 1 combinacion
		.byte 1, 2, 3, 4, 5, 6, 1, 2, 3
		.byte 1, 10, 3, 4, 5, 6, 1, 2, 3   
		.byte 1, 2, 3, 4, 5, 6, 9, 2, 19   
		.byte 1, 2, 11, 4, 5, 6, 1, 2, 3   
		.byte 1, 2, 3, 4, 5, 6, 1, 2, 3   
		.byte 1, 18, 3, 4, 5, 6, 1, 2, 11   
		.byte 1, 2, 22, 14, 5, 6, 1, 2, 3   
		.byte 1, 2, 8, 0, 5, 6, 1, 2, 3   
		.byte 1, 2, 3, 20, 5, 6, 17, 2, 3



.end
	
