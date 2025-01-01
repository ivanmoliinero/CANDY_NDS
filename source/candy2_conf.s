@;=                                                        				=
@;=== candy2_conf: variables globales de configuración del juego  	  ===
@;=                                                       	        	=
@;=== Analista-programador: santiago.romani@urv.cat				  	  ===
@;=                                                       	        	=


@;-- .data. variables (globales) inicializadas ---
.data


@; límites de movimientos para cada nivel;
@;	los límites corresponderán a los niveles 0, 1, 2, ..., hasta MAXLEVEL-1
@;								(MAXLEVEL está definida en "include/candy1.h")
@;	cada límite debe ser un número entre 3 y 99.
		.global max_mov
	max_mov:	.byte 20, 27, 11, 25, 24, 8, 21, 30, 25


@; objetivo de puntos para cada nivel;
@;	si el objetivo es cero, se supone que existe otro reto para superar el
@;	nivel, por ejemplo, romper todas las gelatinas.
@;	el objetivo de puntos debe ser un número menor que cero, que se irá
@;	incrementando a medida que se rompan elementos.
		.align 1
		.global pun_obj
	pun_obj:	.hword -1000, -330, -500, 0, -240, -500, -200, -900, 0



@; mapas de configuración de la matriz;
@;	cada mapa debe contener tantos números como posiciones tiene la matriz,
@;	con el siguiente significado para cada posicion:
@;		0:		posición vacía (a rellenar con valor aleatorio)
@;		1-6:	elemento concreto
@;		7:		bloque sólido (irrompible)
@;		8+:		gelatinas simple (a sumarle código de elemento)
@;		16+:	gelatina doble (a sumarle código de elemento)
		.global mapas
	mapas:

	@; mapa 0: gelatinas dobles y simples, vacios, sólidos
		.byte 9,9,10,11,12,13,14,9
		.byte 15,7,15,7,15,7,15,7
		.byte 17,17,18,19,20,21,22,17
		.byte 15,7,15,7,15,7,15,7
		.byte 9,9,10,11,12,13,14,9
		.byte 15,7,15,7,15,7,15,7

	@; mapa 1: sin gelatinas, vacios, sólidos
		.byte 15,7,15,7,15,7,15,7
		.byte 15,7,15,7,15,7,15,7
		.byte 15,7,15,7,15,7,15,7
		.byte 15,7,15,7,15,7,15,7
		.byte 15,7,15,7,15,7,15,7
		.byte 15,7,15,7,15,7,15,7

	@; mapa 2: sin gelatinas y gelatinas simples
		.byte 0,1,8,9,0,1,8,9
		.byte 0,1,8,10,0,1,8,10
		.byte 0,1,8,11,0,1,8,11
		.byte 0,1,8,12,0,1,8,12
		.byte 0,1,8,13,0,1,8,13
		.byte 0,1,8,14,0,1,8,14
	
	@; mapa 3: sin gelatinas y gelatinas dobles
		.byte 0,1,16,17,0,1,16,17
		.byte 0,1,16,18,0,1,16,18
		.byte 0,1,16,19,0,1,16,19
		.byte 0,1,16,20,0,1,16,20
		.byte 0,1,16,21,0,1,16,21
		.byte 0,1,16,22,0,1,16,22

	@; mapa 4: vacio
		.byte 0,0,0,0,0,0,0,0
		.byte 0,0,0,0,0,0,0,0
		.byte 0,0,0,0,0,0,0,0
		.byte 0,0,0,0,0,0,0,0
		.byte 0,0,0,0,0,0,0,0
		.byte 0,0,0,0,0,0,0,0

	@; mapa 4: dificil recombinación
		.byte 7,7,7,7,7,7,7,7
		.byte 7,7,7,7,7,7,7,7
		.byte 7,7,1,1,2,1,7,7
		.byte 7,7,7,7,7,7,7,7
		.byte 7,7,7,7,7,7,7,7
		.byte 7,7,7,7,7,7,7,7


.end
	
