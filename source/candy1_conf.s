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

	@; MAPAS TESTING TAREA 1C
	
	@; mapa 10: bloques ignorados
		.byte 15,8,8,8,15,8,8,8,15
		.byte 15,7,7,7,15,7,7,7,15
		.byte 15,15,15,15,15,15,15,15,15
		.byte 15,8,8,8,15,8,8,8,15
		.byte 15,7,7,7,15,7,7,7,15
		.byte 15,15,15,15,10,15,15,15,15
		.byte 15,8,8,8,15,8,8,8,15
		.byte 15,7,7,7,15,7,7,7,15
		.byte 15,15,15,15,15,15,15,15,15
	
	@; mapa 11: solo secuencias en zona horizontal
		.byte 15,8,8,8,15,8,8,8,15
		.byte 15,7,7,7,15,7,7,7,15
		.byte 15,15,15,15,15,15,15,15,15
		.byte 15,8,8,8,15,8,8,8,15
		.byte 15,7,7,7,15,7,7,7,15
		.byte 15,15,15,15,10,15,15,15,15
		.byte 15,8,8,8,15,8,8,8,15
		.byte 1,5,2,6,2,3,1,2,2
		.byte 1,2,3,5,3,3,3,2,1
		
	@; mapa 12: solo secuencias en zona vertical
		.byte 15,8,8,8,15,8,8,2,1
		.byte 15,7,7,7,15,7,7,2,2
		.byte 15,15,15,15,15,15,15,1,2
		.byte 15,8,8,8,15,8,8,3,1
		.byte 15,7,7,7,15,7,7,5,1
		.byte 15,15,15,15,10,15,15,4,3
		.byte 15,8,8,8,15,8,8,2,3
		.byte 15,7,7,7,15,7,7,2,3
		.byte 15,15,15,15,15,15,15,15,3
	
	@; mapa 13: secuencia horizontal en zona horizontal/vertical
		.byte 15,8,8,8,15,8,8,8,15
		.byte 15,7,2,2,2,7,7,7,15
		.byte 15,15,15,15,15,15,15,15,15
		.byte 15,8,8,8,15,8,8,8,15
		.byte 15,7,7,7,15,7,7,7,15
		.byte 15,15,15,15,10,15,15,15,15
		.byte 15,8,8,8,15,8,8,8,15
		.byte 15,7,7,7,15,7,7,7,15
		.byte 15,15,15,15,15,15,15,15,15
	
	@; mapa 14: secuencia vertical en zona horizontal/vertical
		.byte 15,8,8,8,15,8,8,8,15
		.byte 15,7,2,7,7,7,7,7,15
		.byte 15,15,2,15,15,15,15,15,15
		.byte 15,8,2,8,15,8,8,8,15
		.byte 15,7,7,7,15,7,7,7,15
		.byte 15,15,15,15,10,15,15,15,15
		.byte 15,8,8,8,15,8,8,8,15
		.byte 15,7,7,7,15,7,7,7,15
		.byte 15,15,15,15,15,15,15,15,15
	
	@; mapa 15: secuencia vertical en la primera posición
		.byte 2,8,8,8,15,8,8,8,15
		.byte 2,7,7,7,15,7,7,7,15
		.byte 2,15,15,15,15,15,15,15,15
		.byte 15,8,8,8,15,8,8,8,15
		.byte 15,7,7,7,15,7,7,7,15
		.byte 15,15,15,15,10,15,15,15,15
		.byte 15,8,8,8,15,8,8,8,15
		.byte 15,7,7,7,15,7,7,7,15
		.byte 15,15,15,15,15,15,15,15,15
	
	@; mapa 16: secuencia horizontal en la primera posición
		.byte 2,2,2,8,15,8,8,8,15
		.byte 15,7,7,7,15,7,7,7,15
		.byte 15,15,15,15,15,15,15,15,15
		.byte 15,8,8,8,15,8,8,8,15
		.byte 15,7,7,7,15,7,7,7,15
		.byte 15,15,15,15,10,15,15,15,15
		.byte 15,8,8,8,15,8,8,8,15
		.byte 15,7,7,7,15,7,7,7,15
		.byte 15,15,15,15,15,15,15,15,15
	
	@; mapa 17: secuencia vertical en la última posición
		.byte 15,8,8,8,15,8,8,8,15
		.byte 15,7,7,7,15,7,7,7,15
		.byte 15,15,15,15,15,15,15,15,15
		.byte 15,8,8,8,15,8,8,8,15
		.byte 15,7,7,7,15,7,7,7,15
		.byte 15,15,15,15,10,15,15,15,15
		.byte 15,8,8,8,15,8,8,8,2
		.byte 15,7,7,7,15,7,7,7,2
		.byte 15,15,15,15,15,15,15,15,2
	
	@; mapa 18: secuencia horizontal en la última posición
		.byte 15,8,8,8,15,8,8,8,15
		.byte 15,7,7,7,15,7,7,7,15
		.byte 15,15,15,15,15,15,15,15,15
		.byte 15,8,8,8,15,8,8,8,15
		.byte 15,7,7,7,15,7,7,7,15
		.byte 15,15,15,15,10,15,15,15,15
		.byte 15,8,8,8,15,8,8,8,15
		.byte 15,7,7,7,15,7,7,7,15
		.byte 15,15,15,15,15,15,2,2,2

	@; mapa 19: bloques variados pero ninguna secuencia
		.byte 1,2,3,3,2,2,1,8,15
		.byte 1,2,3,3,2,2,8,15,15
		.byte 3,1,2,2,1,15,8,7,11
		.byte 15,15,15,15,15,15,15,15,15
		.byte 8,15,8,15,2,3,7,4,2
		.byte 8,15,8,15,2,3,7,4,2
		.byte 1,2,3,4,5,6,2,3,1
		.byte 8,15,8,15,2,3,7,4,2
		.byte 15,8,15,8,15,8,15,8,15
		
	@; mapa 20: secuencia horizontal y vertical juntas
		.byte 2,2,2,8,15,8,8,8,15
		.byte 2,7,7,7,15,7,7,7,15
		.byte 2,15,15,15,15,15,15,15,15
		.byte 15,8,8,8,15,8,8,8,15
		.byte 15,7,7,7,15,7,7,7,15
		.byte 15,15,15,15,10,15,15,15,15
		.byte 15,8,8,8,15,8,8,8,15
		.byte 15,7,7,7,15,7,7,7,15
		.byte 15,15,15,15,15,15,15,15,15
	
	@; MAPAS TESTING TAREA 1D
	
	@; mapa 21: no hay ninguna secuencia
		.byte 1,2,3,3,2,2,1,8,15
		.byte 1,2,3,3,2,2,8,15,15
		.byte 3,1,2,2,1,15,8,7,11
		.byte 15,15,15,15,15,15,15,15,15
		.byte 8,15,8,15,2,3,7,4,2
		.byte 8,15,8,15,2,3,7,4,2
		.byte 1,2,3,4,5,6,2,3,1
		.byte 8,15,8,15,2,3,7,4,2
		.byte 15,8,15,8,15,8,15,8,15
	
	@; mapa22: solo secuencias verticales
		.byte 1,2,3,3,2,2,1,8,15
		.byte 1,2,3,3,2,2,8,15,15
		.byte 1,1,2,2,1,15,8,7,11
		.byte 15,15,1,15,15,15,15,4,15
		.byte 8,15,1,15,2,3,7,4,2
		.byte 8,15,1,15,2,3,7,4,2
		.byte 1,2,1,4,5,6,2,4,1
		.byte 8,15,8,15,2,3,7,4,2
		.byte 15,8,15,8,15,8,15,8,15
		
	@; mapa23: solo secuencias horizontales
		.byte 1,2,3,3,3,2,1,8,15
		.byte 1,2,3,3,2,2,8,15,15
		.byte 3,1,2,2,1,15,8,7,11
		.byte 15,15,15,4,4,4,15,15,15
		.byte 8,15,8,15,2,3,7,4,2
		.byte 8,15,8,15,2,3,7,4,2
		.byte 1,2,3,4,5,6,2,3,1
		.byte 8,1,1,1,1,1,7,4,2
		.byte 15,8,15,8,15,8,15,8,15
		
	@; mapa24: cruce de secuencias en la primera posición
		.byte 1,1,1,1,2,2,1,8,15
		.byte 1,2,3,3,2,2,8,15,15
		.byte 1,1,2,2,1,15,8,7,11
		.byte 15,15,15,15,15,15,15,15,15
		.byte 8,15,8,15,2,3,7,4,2
		.byte 8,15,8,15,2,3,7,4,2
		.byte 1,2,3,4,5,6,2,3,1
		.byte 8,15,8,15,2,3,7,4,2
		.byte 15,8,15,8,15,8,15,8,15
	
	@; mapa 25: cruce de secuencias en la última posición
		.byte 1,2,3,3,2,2,1,8,15
		.byte 1,2,3,3,2,2,8,15,15
		.byte 3,1,2,2,1,15,8,7,11
		.byte 15,15,15,15,15,15,15,15,15
		.byte 8,15,8,15,2,3,7,4,1
		.byte 8,15,8,15,2,3,7,4,1
		.byte 1,2,3,4,5,6,2,3,1
		.byte 8,15,8,15,2,3,7,4,1
		.byte 15,8,15,8,15,8,1,1,1
	
	@; mapa26: varios cruces de secuencia
		.byte 1,1,1,1,2,2,1,8,15
		.byte 1,2,1,3,2,2,8,15,15
		.byte 3,1,1,2,1,15,8,7,11
		.byte 15,15,15,15,15,15,15,15,15
		.byte 8,15,8,15,2,1,1,1,2
		.byte 8,15,8,15,2,1,7,4,2
		.byte 1,2,1,4,5,1,2,3,1
		.byte 8,15,1,15,2,3,7,4,2
		.byte 15,1,1,1,1,8,15,8,15

	@; mapa27: secuencias con gelatinas simples
		.byte 1,2,1,9,1,2,1,8,15
		.byte 1,2,1,3,2,2,8,15,15
		.byte 3,1,9,2,1,15,8,7,11
		.byte 15,15,15,15,15,15,15,15,15
		.byte 8,15,8,15,2,3,7,4,2
		.byte 8,15,8,15,2,3,3,4,2
		.byte 1,2,3,4,5,6,11,2,1
		.byte 8,15,8,3,3,11,3,4,2
		.byte 15,8,15,8,15,8,15,8,15

	@; mapa28: secuencias con gelatinas dobles
		.byte 1,2,1,17,1,2,1,8,15
		.byte 1,2,1,3,2,2,8,15,15
		.byte 3,1,17,2,1,15,8,7,11
		.byte 15,15,15,15,15,15,15,15,15
		.byte 8,15,8,15,2,3,7,4,2
		.byte 8,15,8,15,2,3,3,4,2
		.byte 1,2,3,4,5,6,19,2,1
		.byte 8,15,8,3,3,19,3,4,2
		.byte 15,8,15,8,15,8,15,8,15

	@; mapa29: gelatinas simples y dobles mezcladas
		.byte 1,1,9,3,2,2,1,8,15
		.byte 1,2,3,3,2,2,8,15,15
		.byte 17,1,2,2,1,15,8,7,11
		.byte 9,15,15,15,15,15,15,15,15
		.byte 8,15,8,15,2,3,7,4,2
		.byte 8,15,8,15,2,3,7,11,2
		.byte 1,2,3,4,5,6,2,19,1
		.byte 8,15,8,15,2,11,3,19,2
		.byte 15,8,15,8,15,8,15,8,15

	@; mapa30: secuencias cruzadas en esquinas y bordes
		.byte 1,1,1,2,2,2,1,1,1
		.byte 1,2,3,3,2,2,8,15,1
		.byte 1,1,2,2,1,15,8,7,1
		.byte 2,15,15,15,15,15,15,15,2
		.byte 2,15,8,15,2,3,7,4,2
		.byte 2,15,8,15,2,3,7,4,2
		.byte 1,2,3,4,5,6,2,3,1
		.byte 1,15,8,15,2,3,7,4,1
		.byte 1,1,1,2,2,2,1,1,1

	@; mapa31: cruce de secuencias entre la zona vertical e horizontal
		.byte 1,2,3,3,2,2,1,8,15
		.byte 1,2,3,3,2,2,8,15,15
		.byte 3,1,2,2,1,15,8,7,11
		.byte 15,15,15,15,15,15,15,15,15
		.byte 8,15,8,15,2,3,7,1,2
		.byte 8,15,8,15,2,3,7,1,2
		.byte 1,2,3,4,5,6,2,1,2
		.byte 8,15,8,15,1,1,1,1,2
		.byte 15,8,15,8,2,2,2,2,2
.end
	
