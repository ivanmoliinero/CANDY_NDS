@;=                                                               		=
@;== candy2_supo.s: rutinas de soporte a la práctia CandyNDS (fase 2) ===
@;=                                                         			=
@;=== Analista-programador: santiago.romani@urv.cat			 		  ===
@;=                                                         	      	=

.include "candy2_incl.i"


@;-- .text. Program code ---
.text	
		.align 2
		.arm


@;busca_elemento(unsigned char fil, unsigned char col);
@;	busca un elemento dentro del vector de elementos, a partir de las
@;	coordenadas de fila y columna del elemento, que se tienen que contrastar
@;	con las coordenadas (px,py) de cada sprite;
@;	devuelve el índice del elemento, o ROWS*COLUMNS si no lo ha encontrado.
@;	Parámetros:
@;		R0 :	fila del elemento
@;		R1 :	columna del elemento
@;	Resultado:
@;		R0 :	índice del elemento encontrado, o ROWS*COLUMNS 
	.global busca_elemento
busca_elemento:
		push {r2-r6, lr}
		
		ldr r6, =n_sprites
		ldrb r6, [r6]			@;R6 = número de sprites creados
		mov r2, r1, lsl #5		@;R2 = px (columna * 32)
		mov r3, r0, lsl #5		@;R3 = py (fila * 32)
		mov r0, #0				@;R0 es índice de elementos
		ldr r4, =vect_elem		@;R4 es dirección base del vector elementos
	.Lbe_bucle:
		ldsh r5, [r4, #ELE_II]
		cmp r5, #-1
		addeq r6, #1
		beq .Lbe_cont			@;continua si vect_elem[i].ii == -1
		ldsh r5, [r4, #ELE_PX]
		cmp r5, r2
		bne .Lbe_cont			@;continua si vect_elem[i].px != posición px
		ldsh r5, [r4, #ELE_PY]
		cmp r5, r3
		beq .Lbe_finbucle		@;salir si vect_elem[i].py == posición py
		
	.Lbe_cont:
		add r4, #ELE_TAM
		add r0, #1				@;repetir para todos los sprites creados
		cmp r0, r6
		blo .Lbe_bucle
		mov r0, #ROWS*COLUMNS	@;código de no encontrado (>= n_sprites)
		
	.Lbe_finbucle:
		
		pop {r2-r6, pc}
	
@;crea_elemento(unsigned char tipo, unsigned char fil, unsigned char col,
@;															unsigned char prio);
@;	crea un nuevo elemento de juego, buscando un sprite libre (ii = -1) y
@;	le asigna el índice de baldosa correspondiente al tipo de elemento que
@;	se pasa por parámetro, además de la posición inicial según la fila y
@;	columna en la matriz de juego;
@;	devuelve como resultado el índice del sprite/elemento que se ha reservado,
@;	o bien el total de posiciones del tablero de juego (ROWS*COLUMNS)
@;	si no ha encontrado ninguno libre.
@;	Parámetros:
@;		R0 :	tipo de elemento
@;		R1 :	fila del elemento
@;		R2 :	columna del elemento
@;		R3 :	prioridad del elemento
@;	Resultado:
@;		R0 :	índice del elemento encontrado, o ROWS*COLUMNS 
	.global crea_elemento
crea_elemento:
	push {r1-r6, lr}
		
		
		@; /* código extra para que funcionen las tareas 2Ab, 2E y 2F */
		
		
	@;	unsigned char i = 0;
		
	@;	while ((vect_elem[i].ii != -1) && (i < ROWS*COLUMNS))
	@;		i++;
	@;	if (i < ROWS*COLUMNS)		// si lo ha encontrado
	@;	{							// inicializa sus campos principales
	@;		SPR_crea_sprite(i, 0, 2, 'indice metabaldosa');
	@;		SPR_mueve_sprite(i, vect_elem[i].px, vect_elem[i].py);
	@;		SPR_fija_prioridad(i, prio);
	@;		SPR_muestra_sprite(i);
	@;	}

	mov r4, r3			@; r4 = prioridad elemento
	mov r3, r0			@; r3 = tipo de elemento

	mov r0, #0			@; r0 = i = 0
	ldr r5, =vect_elem	@; r5 = &vect_elem[0]

	.L_2Ja_while:

		ldsh r6, [r5, #ELE_II]	@; r6 = vect_elem[i].ii

		cmp r6, #-1
		beq .L_2Ja_while_end

		@; loop control --
		.L_2Ja_while_continue:
		add r0, #1			@; i++
		cmp r0, #(ROWS*COLUMNS)		
		addlo r5, #ELE_TAM	@; r5 = &vect_elem[i]
		blo .L_2Ja_while

	@; si la ejecución del código llega a esta línea, quiere decir que no se ha encontrado una posición libre (i = ROWS*COLUMNS)
	@; por lo tanto se debe retornar de la función
	b .L_2Ja_return

	.L_2Ja_while_end:
	@; en caso de llegar aqui, se ha finalizado el bucle while debido a que se ha encontrado una posición libre, por lo tanto se ejecuta
	@; el siguiente bloque de instrucciones
	@; elem.ii = 0;
	mov r6, #0
	strh r6, [r5, #ELE_II]

	mov r6, #MTHEIGHT
	mul r1, r6, r1		@; r1 = MTHEIGHT * row
	mov r6, #MTWIDTH
	mul r2, r6, r2		@; r2 = MTWIDTH * col

	strh r1, [r5, #ELE_PY]	@; vect_elem[i].py = fila del elemento * MTHEIGHT
	strh r2, [r5, #ELE_PX]	@; vect_elem[i].px = columna del elemento * MTWIDTH

	@; swap r1, r2
	mov r5, r1
	mov r1, r2
	mov r2, r5				@; Swap elements for correct representation. 

	bl SPR_mueve_sprite		@; SPR_mueve_sprite(i, vect_elem[i].px, vect_elem[i].py)

	mov r1, #0
	mov r2, #2
	mov r3, r3, lsl #4
	bl SPR_crea_sprite		@; SPR_crea_sprite(i, 0, 2, tipo de elemento);

	mov r1, r4				@; r1 = prioridad del elemento
	bl SPR_fija_prioridad	@; SPR_fija_prioridad(i, prio);

	bl SPR_muestra_sprite	@; SPR_muestra_sprite(i);

	.L_2Ja_return:
		
	pop {r1-r6, pc}



@;elimina_elemento(unsigned char fil, unsigned char col);
@;	elimina un elemento de juego, a partir de sus coordenadas fila y columna
@;	actuales; si se encuentra dicho elemento, se libera la posición del vector
@;	y se oculta el sprite asociado;
@;	devuelve el índice del elemento eliminado, o bien el total de posiciones
@;	del tablero de juego (ROWS*COLUMNS) si no lo ha encontrado.
@;	Parámetros:
@;		R0 :	fila del elemento
@;		R1 :	columna del elemento
@;	Resultado:
@;		R0 :	índice del elemento encontrado, o ROWS*COLUMNS
	.global elimina_elemento
elimina_elemento:
		push {r1, r3-r4, lr}
		
	@;	unsigned char i = busca_elemento(fil, col);
		bl busca_elemento
		
	@;	if (i < ROWS*COLUMNS)			// si lo ha encontrado
		cmp r0, #ROWS*COLUMNS
		beq .Lee_fin
	@;	{
	@;		vect_elem[i].ii = -1;		// libera la entrada en el vector
		ldr r4, =vect_elem
		mov r3, #ELE_TAM
		mla r4, r0, r3, r4				@;R4 = @vect_elem + i * TAMELEM;
		mov r1, #-1
		strh r1, [r4, #ELE_II]
	@;		SPR_oculta_sprite(i);		// oculta el sprite asociado
		bl SPR_oculta_sprite
	@;	}
	.Lee_fin:
		pop {r1, r3-r4, pc}



@; activa_elemento(unsigned char fil, unsigned char col,
@;											unsigned char f2, unsigned char c2);
@;	activa la animación del movimiento de un elemento/sprite a partir
@;	de sus coordenadas fila y columna actuales, así como la posición
@;	del tablero donde se tiene que mover dicho elemento;
@;	devuelve el índice del elemento activado, o bien el total de posiciones
@;	del tablero de juego (ROWS*COLUMNS) si no lo ha encontrado.
@;	Parámetros:
@;		R0 :	fila del elemento
@;		R1 :	columna del elemento
@;		R2 :	fila destino
@;		R3 :	columna destino
@;	Resultado:
@;		R0 :	índice del elemento encontrado, o ROWS*COLUMNS
	.global activa_elemento
activa_elemento:
		push {r1 - r3, lr}
		
		@; ##################### Esquema de funcionamiento #####################
		@; unsigned char i = busca_elemento(fil, col);		
		@; if (i < ROWS*COLUMNS)			// si lo ha encontrado
		@; {
		@; 		vect_elem[i].vx = c2 - col;	// fija la velocidad como la diferencia
		@; 		vect_elem[i].vy = f2 - fil;	// de posiciones a desplazarse
		@;		vect_elem[i].ii = 32;		// activa el movimiento (32 interrups.)
		@; }
		@; return i;
		@; ##################### ------------------------- #####################

		sub r2, r0						@; R2 = f2 - fil
		sub r3, r1						@; R3 = c2 - col (podríamos hacer mov a otros registros de salvado de memoria también).

		bl busca_elemento				@; R0 = i = busca_elemento(fil = R0, col = R1)
		cmp r0, #ROWS*COLUMNS			@; Si i >= ROWS*COLUMNS ...
		bhs .Lactiva_elemento_end		@; ... saltar al final de la rutina i no activar el elemento para su movimiento.

		@; En caso contrario, modificar vect_elem[i] para realizar el movimiento.
		ldr r1, =vect_elem
		@; Para evitar el uso de mul, se puede realizar una serie de transformaciones
		@; algebraicas:
		@; vect_elem[i] = vect_elem + i*ELE_TAM (aritmética de punteros) =
		@; = vect_elem + i*10 = vect_elem + i*(8 + 2) =
		@; = vect_elem + i*8 + i*2
		add r1, r0, lsl #1				@; vect_elem += i*8
		add r1, r0, lsl #3				@; vect_elem + i*8 += i*2 -> índice i con desplazamiento realizado // TODO: comentar validez de este cálculo y efectos en optimización
		
		strh r3, [r1, #ELE_VX]			@; vect_elem[i].vx = c2 - col;	
		strh r2, [r1, #ELE_VY] 			@; vect_elem[i].vy = f2 - fil;
		mov r2, #32
		strh r2, [r1]					@; vect_elem[i].ii = 32;

.Lactiva_elemento_end:
		pop {r1 - r3, pc}



@;activa_escalado(unsigned char fil, unsigned char col);
@;	activa la animación de escalado de un elemento/sprite a partir de sus
@;	sus coordenadas fila y columna actuales;
@;	devuelve el índice del elemento activado, o bien el total de posiciones
@;	del tablero (ROWS*COLUMNS) si no lo ha encontrado.
@;	Parámetros:
@;		R0 :	fila del elemento
@;		R1 :	columna del elemento
@;	Resultado:
@;		R0 :	índice del elemento encontrado, o ROWS*COLUMNS
	.global activa_escalado
activa_escalado:
		push {r1, lr}
		
	@;	unsigned char i = busca_elemento(fil, col);
		bl busca_elemento
		
	@;	if (i < ROWS*COLUMNS)			// si lo ha encontrado
		cmp r0, #ROWS*COLUMNS
	@;	{								// activa escalado del sprite (grupo 0)
	@;		SPR_activa_rotacionEscalado(i, 0);
		movlo r1, #0
		bllo SPR_activa_rotacionEscalado
	@;	}
		
		pop {r1, pc}



@;desactiva_escalado(unsigned char fil, unsigned char col);
@;	desactiva la animación de escalado de un elemento/sprite a partir de sus
@;	coordenadas fila y columna actuales;
@;	devuelve el índice del elemento activado, o bien el total de posiciones
@;	del tablero (ROWS*COLUMNS) si no lo ha encontrado.
@;	Parámetros:
@;		R0 :	fila del elemento
@;		R1 :	columna del elemento
@;	Resultado:
@;		R0 :	índice del elemento encontrado, o ROWS*COLUMNS
	.global desactiva_escalado
desactiva_escalado:
		push {lr}
		
	@;	unsigned char i = busca_elemento(fil, col);
		bl busca_elemento
		
	@;	if (i < ROWS*COLUMNS)			// si lo ha encontrado
		cmp r0, #ROWS*COLUMNS
	@;	{								// desactiva escalado del sprite
	@;		SPR_desactiva_rotacionEscalado(i);
		bllo SPR_desactiva_rotacionEscalado
	@;	}
		
		pop {pc}




@;fija_metabaldosa(u16 *mapbase, unsigned char fil, unsigned char col,
@;														unsigned char imeta);
@;	guarda, en el mapa de baldosas cuya dirección base se pasa por
@;	parámetro, los índices de las baldosas correspondientes a una metabaldosa
@;	de MTROWS x MTCOLS (MTWIDTH x MTHEIGHT píxeles), a partir de la posición
@;	(fil, col) del espacio de juego y del índice de la metabaldosa.
@;	Parámetros:
@;		R0 :	dirección base del mapa de baldosas (mapbase)
@;		R1 :	fila del elemento
@;		R2 :	columna del elemento
@;		R3 :	índice de metabaldosa (imeta)
	.global fija_metabaldosa
fija_metabaldosa:
	push {r0 - r8, lr}
	@; /* código extra para que funcionen las tareas 2Bb, 2Cb y 2G */
	
	@;	i_baldosa = imeta*MTOTAL;
	mov r4, #MTOTAL
	mul r4, r3, r4
	
	@;	for (df = 0; df < MTROWS; df++)
	@;	{								// dir. base en mapa de fila actual
	@;		base_fila = mapbase + (fil*MTROWS + df)*32;
	@;		for (dc = 0; dc < MTCOLS; dc++)
	@;		{
	@;			*(base_fila + col*MTCOLS + dc) = i_baldosa;
	@;			i_baldosa++;
	@;		}
	@;	}
	mov r5, #0
	.Lfor_fila_fija_metabaldosa:
	mov r6, #0
	mov r7, #MTROWS
	mla r7, r1, r7, r5
	add r7, r0, r7, lsl #6
	.Lfor_columna_fija_metabaldosa:
	mov r8, #MTCOLS
	mla r8, r2, r8, r6
	mov r8, r8, lsl #1
	strh r4, [r8, r7]
	add r4, #1
	add r6, #1
	cmp r6, #MTCOLS
	blo .Lfor_columna_fija_metabaldosa
	add r5, #1
	cmp r5, #MTROWS
	blo .Lfor_fila_fija_metabaldosa
		
	pop {r0 - r8, pc}


@;elimina_gelatina(u16 * mapaddr, unsigned char fil, unsigned char col);
@;	elimina una gelatina del tablero de juego, a partir de la dirección base
@;	del mapa de baldosas que contiene las gelatinas y de las coordenadas
@;	de fila y columna de la gelatina a eliminar.
@;	Parámetros:
@;		R0 :	dirección base del mapa de baldosas (mapbase) para gelatinas
@;		R1 :	fila del elemento
@;		R2 :	columna del elemento
	.global elimina_gelatina
elimina_gelatina:
		push {r3-r5, lr}
		
		ldr r4, =mat_gel
		mov r3, #COLUMNS
		mla r5, r1, r3, r2
		mov r3, #GEL_TAM
		mla r4, r5, r3, r4				@;R4 += (fil * COLUMNS + col) * GEL_TAM;
	@;	imeta = mat_gel[fil,col].im;
		ldrb r3, [r4, #GEL_IM]
	@;	if (imeta > 8)
	@;	{								// si código animación gelatina doble
		cmp r3, #8
		blo .Leligel_else
	@;		imeta -= 8;					// pasar a animación gelatina simple
		sub r3, #8
	@;		mat_gel[fil,col].im = imeta
		strb r3, [r4, #GEL_IM]
		b .Leligel_finif
	@;	}
	@;	else
	@;	{								// si código animación gelatina simple
	.Leligel_else:
	@;		mat_gel[fil,col].ii = -1	// desactiva gelatina
		mov r5, #-1
		strb r5, [r4, #GEL_II]
	@;		imeta = 19;					// índice metabaldosa transparente
		mov r3, #19
	@;	}
	.Leligel_finif:
		bl fija_metabaldosa			@;//fija_metabaldosa(mapbase,fil,col,imeta);
		
		pop {r3-r5, pc}

