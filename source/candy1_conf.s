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

	@; mapa 9: secuencias de gelatinas simples, dobles y elementos básicos
		.byte 5, 5, 5, 13, 13, 21, 21, 13, 5
		.byte 0, 8, 16, 8, 0, 16, 8, 0, 16
		.byte 1, 0, 8, 16, 17, 1, 9, 0, 8
		.byte 17, 16, 3, 11, 19, 21, 17, 8, 1
		.byte 9, 1, 17, 0, 8, 21, 22, 1, 0
		.byte 0, 8, 4, 12, 20, 5, 0, 8, 16
		.byte 15,15,15,15,15,15,15,15,15
		.byte 2, 10, 10, 3, 10, 11, 19, 18, 0
		.byte 0, 0, 8, 16, 16, 0, 8, 16, 0
		
	@; MAPAS ESPECÍFICOS CREADOS POR PROG3 PARA TESTEAR SUS TAREAS	
	@; mapa 10: elementos básicos prefijados mas elementos vacíos. (pensado para testear la caida vertical). 
		.byte 1, 2, 3, 4, 5, 6, 1, 2, 3
		.byte 1, 2, 3, 4, 5, 6, 1, 2, 3
		.byte 1, 2, 3, 4, 5, 6, 1, 2, 3
		.byte 1, 2, 3, 4, 5, 6, 1, 2, 3
		.byte 1, 2, 3, 4, 5, 6, 1, 2, 3
		.byte 1, 2, 3, 4, 5, 6, 1, 2, 3
		.byte 1, 0, 3, 4, 5, 6, 0, 2, 3
		.byte 1, 0, 3, 4, 5, 6, 1, 2, 3
		.byte 1, 0, 3, 4, 5, 6, 1, 2, 3
	
	@; mapa 11: combinación [0, 1] con todo gelatinas simples vacías al principio de la matriz.
		.byte 2, 3, 8, 8, 8, 8, 8, 8, 8
		.byte 3, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 3, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8

	@; mapa 12: combinación [0, 2] con todo lleno de elementos y gelatinas (simples y dobles) en la combinación. HAY ALGUNOS HUECOS PARA FORZAR LA COMBINACIÓN.
		.byte 1, 2, 3, 4, 5, 6, 1, 2, 3
		.byte 1, 10, 3, 4, 5, 6, 1, 2, 3
		.byte 1, 2, 3, 4, 5, 6, 9, 2, 19
		.byte 1, 2, 11, 4, 5, 6, 1, 2, 3
		.byte 1, 2, 3, 4, 5, 6, 1, 2, 3
		.byte 1, 18, 3, 4, 5, 6, 1, 2, 11
		.byte 1, 2, 22, 14, 5, 6, 1, 2, 3
		.byte 1, 2, 8, 0, 5, 6, 1, 2, 3
		.byte 1, 2, 3, 20, 5, 6, 17, 2, 3
	
	@; mapa 13: combinación [0, 3] con gelatinas simples vacías. Falsa [0, 3] con una gelatina vacía que hace imposible la combinación
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 3, 8, 8, 3, 8, 8
		.byte 8, 8, 8, 3, 8, 8, 3, 8, 8
		.byte 8, 8, 8, 8, 3, 8, 2, 3, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		
	@; mapa 14: combinación [0, 5] con gelatinas simples vacías. Falsa [0, 5] con un bloque vacío que hace imposible la combinación.
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 3, 8, 8, 19, 8, 8
		.byte 8, 8, 8, 0, 19, 8, 2, 11, 8
		.byte 8, 8, 8, 3, 8, 8, 3, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		
	@; mapa 15: combinación [1, 0] con gelatinas simples vacías.
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 1, 3, 1, 9, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		
	@; mapa 16: combinación [1, 1] con diferentes tipos de gelatina.
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 12, 2, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 4, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 20, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		
	@; mapa 17: combinación [1, 3] con alguna falsa combinación con una secuencia ya colocada.
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 3, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 3, 8
		.byte 8, 8, 8, 8, 3, 8, 3, 3, 8
		.byte 8, 8, 8, 8, 3, 8, 8, 8, 8
		.byte 8, 8, 8, 3, 2, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		
	@; mapa 18: combinación [1, 5] al final de la matriz.
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 4
		.byte 8, 8, 8, 8, 8, 8, 8, 4, 5
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 4
		
	@; mapa 19: combinación [2, 0] con una falsa combinación del mismo tipo no permitida por un bloque sólido.
		.byte 8, 8, 7, 2, 2, 8, 8, 8, 8
		.byte 8, 8, 2, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 4, 11, 3, 8, 8, 8, 8
		.byte 8, 8, 3, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		
	@; mapa 20: combinación [2, 2] con una falsa combinación del mismo tipo no permitida por un hueco.
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 6, 14, 3, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 22, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 6, 6, 15, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 14, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		
	@; mapa 21: combinación [2, 3] con una matriz llena de elementos con gelatina para probar que la matriz vuelve
	@; a su estado original aunque se intercambien los bits de gelatina con los elementos.
		.byte 1, 2, 11, 12, 5, 6, 1, 2, 1
		.byte 9, 10, 3, 4, 13, 14, 1, 2, 19
		.byte 1, 18, 19, 4, 5, 6, 1, 10, 3
		.byte 17, 2, 3, 20, 21, 14, 9, 2, 3
		.byte 9, 18, 11, 4, 5, 6, 1, 2, 3
		.byte 1, 2, 3, 20, 21, 22, 1, 18, 3
		.byte 17, 10, 3, 12, 13, 5, 9, 2, 3
		.byte 17, 10, 19, 4, 21, 14, 1, 2, 11
		.byte 9, 2, 3, 20, 5, 13, 1, 2, 3
		
	@; mapa 22: combinación [2, 4] con una falsa combinación con una larga secuencia.
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 9
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 9
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 9
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 9
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 9
		.byte 8, 8, 8, 9, 2, 9, 8, 8, 9
		.byte 8, 8, 8, 8, 17, 8, 8, 8, 9
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 9
		.byte 9, 9, 9, 9, 9, 9, 9, 9, 9
	
	@; mapa 23: combinación [3, 0] con matriz vacía en esquina inferior izquierda.
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 3, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 2, 3, 11, 8, 8, 8, 8, 8, 8
	
	@; mapa 24: combinación [3, 1] con matriz vacía y combinación en la esquina superior derecha.
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 3
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 1
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 3
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 3
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8

	@; mapa 25: combinación [3, 2] con matriz vacía de gelatinas dobles.
		.byte 16, 16, 10, 16, 16, 16, 16, 16, 16
		.byte 18, 2, 3, 16, 16, 16, 16, 16, 16
		.byte 16, 16, 16, 16, 16, 16, 16, 16, 16
		.byte 16, 16, 16, 16, 16, 16, 16, 16, 16
		.byte 16, 16, 16, 16, 16, 16, 16, 16, 16
		.byte 16, 16, 16, 16, 16, 16, 16, 16, 16
		.byte 16, 16, 16, 16, 16, 16, 16, 16, 16
		.byte 16, 16, 16, 16, 16, 16, 16, 16, 16
		.byte 16, 16, 16, 16, 16, 16, 16, 16, 16
	
	@; mapa 26: combinación [3, 4] con matriz vacía.
		.byte 0, 0, 0, 0, 0, 0, 0, 0, 0
		.byte 0, 0, 0, 0, 0, 0, 0, 0, 0
		.byte 0, 0, 0, 0, 0, 0, 0, 0, 0
		.byte 0, 0, 0, 0, 22, 0, 0, 0, 0
		.byte 0, 0, 0, 6, 5, 6, 0, 0, 0
		.byte 0, 0, 0, 0, 0, 0, 0, 0, 0
		.byte 0, 0, 0, 0, 0, 0, 0, 0, 0
		.byte 0, 0, 0, 0, 0, 0, 0, 0, 0
		.byte 0, 0, 0, 0, 0, 0, 0, 0, 0
	
	@; mapa 27: caída vertical con huecos que permiten caída de elementos a través.
		.byte 15, 15, 15, 15, 15, 15, 15, 15, 15
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
	
	@; mapa 28: no se permite la caída vertical por bloques sólidos.
		.byte 7, 7, 7, 7, 7, 7, 7, 7, 7
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
	
	@; mapa 29: mezcla de huecos con bloques sólidos: los huecos deben permitir la caída de elementos a través,
	@; los bloques sólidos no.
		.byte 7, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 15, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 7, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 15, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 15, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		
	@; mapa 30: bajada de elementos con todo bloques sólidos arriba: no se deben generar nuevos bloques.
		.byte 7, 7, 7, 7, 7, 7, 7, 7, 7
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 14, 8, 8, 8, 8
		.byte 8, 8, 3, 8, 8, 8, 4, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
	
	@; mapa 31: intento de bajada lateral con elementos vacíos/elementos válidos/bloques sólidos/huecos
	@; encima del vacío donde se quiere realizar la bajada.
		.byte 7, 7, 7, 7, 7, 7, 7, 7, 7
		.byte 8, 8, 8, 3, 15, 4, 8, 8, 8
		.byte 8, 8, 7, 7, 8, 7, 7, 8, 8
		.byte 3, 8, 4, 7, 7, 7, 3, 2, 4
		.byte 7, 8, 7, 7, 7, 7, 7, 8, 7
		.byte 7, 7, 7, 7, 8, 7, 7, 7, 7
		.byte 8, 8, 8, 3, 7, 4, 8, 8, 8
		.byte 8, 8, 7, 7, 8, 7, 7, 8, 8
		.byte 8, 8, 8, 7, 7, 7, 8, 8, 8
		
	@; mapa 32: intento de bajada diagonal con un hueco que tiene un elemento arriba: debería producirse la bajada vertical
	@; Mismo caso con un bloque sólido: debería producirse la bajada diagonal.
		.byte 7, 7, 7, 7, 7, 7, 7, 7, 7
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 2, 8, 8, 8, 8, 8, 2, 8
		.byte 3, 15, 4, 8, 8, 8, 3, 7, 4
		.byte 7, 8, 7, 7, 7, 7, 7, 8, 7
		.byte 7, 7, 7, 8, 8, 7, 7, 7, 7
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 8, 8, 8, 8, 8, 8, 8, 8, 8
	
	@; mapa 33: caída diagonal de varios elementos consecutiva.
		.byte 7, 7, 7, 7, 7, 7, 7, 7, 7
		.byte 4, 8, 8, 8, 8, 8, 8, 8, 8
		.byte 7, 2, 8, 8, 8, 8, 8, 8, 8
		.byte 7, 7, 14, 8, 8, 8, 8, 8, 8
		.byte 7, 7, 7, 8, 8, 8, 8, 8, 8
		.byte 7, 7, 7, 7, 8, 8, 8, 8, 8
		.byte 7, 7, 7, 7, 7, 8, 8, 8, 8
		.byte 7, 7, 7, 7, 7, 7, 8, 8, 8
		.byte 7, 7, 7, 7, 7, 7, 7, 8, 8
.end
	
