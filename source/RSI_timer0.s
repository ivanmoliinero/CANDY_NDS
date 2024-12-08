@;=                                                          	     	=
@;=== RSI_timer0.s: rutinas para mover los elementos (sprites)		  ===
@;=                                                           	    	=
@;=== Programador tarea 2E: xxx.xxx@estudiants.urv.cat				  ===
@;=== Programador tarea 2G: yyy.yyy@estudiants.urv.cat				  ===
@;=== Programador tarea 2H: zzz.zzz@estudiants.urv.cat				  ===
@;=                                                       	        	=

.include "candy2_incl.i"

@; constants (start) ++++++++++++++++++++++++++++++++
MAP_PTR_BG1 = 0x06000000	@; Virtual_VRAM + 0*2 KB

@; constants (end)   --------------------------------


@;-- .data. variables (globales) inicializadas ---
.data
		.global update_spr
	update_spr:	.byte	0			@;1 -> actualiza sprites
		.global timer0_on
	timer0_on:	.byte	0 			@;1 -> timer0 en marcha, 0 -> apagado
			.align 1
	@; divFreq0: .hword	?			@;divisor de frecuencia inicial para timer 0 !! comentado por bypass


@;-- .bss. variables (globales) no inicializadas ---
.bss
		.align 1
	divF0: .space	2			@;divisor de frecuencia actual


@;-- .text. código de las rutinas ---
.text	
		.align 2
		.arm

@;TAREAS 2Ea,2Ga,2Ha;
@;rsi_vblank(); Rutina de Servicio de Interrupciones del retroceso vertical;
@;Tareas 2E,2F: actualiza la posición y forma de todos los sprites
@;Tarea 2G: actualiza las metabaldosas de todas las gelatinas
@;Tarea 2H: actualiza el desplazamiento del fondo 3
	.global rsi_vblank
rsi_vblank:
	push {r0-r4, lr}
		
@;Tareas 2Ea
		
		
@;Tarea 2Ga
	ldr r0, =update_gel		@; r0 = &update_gel
	ldrb r1, [r0]			@; r1 = update_gel

	cmp r1, #0

	mov r1, #0			
	strneb r1, [r0]			@; update_gel = 0
	beq .L_end_2Ga

	mov r0, #MAP_PTR_BG1	@; r0 = MAP_PTR_BG1
	@; r1 = row = 0
	@; r2 = col
	ldr r4, =mat_gel		@; r4 = &elem = &mat_gel[row][col]

	
 	.L_2Ga_for_row:

		mov r2, #0		@; col = 0
		.L_2Ga_for_col:

		ldsb r3, [r4]	@; r3 = *(gelatina + GEL_II)

		cmp r3, #-1
		beq .L_2Ga_for_col_continue
		cmp r3, #0
		bgt .L_2Ga_for_col_continue

		mov r3, #10		@; ii = 10
		strb r3, [r4]	@; *(gelatina + GEL_II) = gelatina.ii = 10

		ldrb r3, [r4, #GEL_IM]	@; r3 = gelatina.im

		bl fija_metabaldosa		@; fija_metabaldosa(MAP_PTR_BG1, row, col, im)

		@; loop control ------------
		.L_2Ga_for_col_continue:
		add r4, #GEL_TAM	@; next &gelatina

		add r2, #1
		cmp r2, #MTCOLS

		blo .L_2Ga_for_col

		@; END -> .L_2Ga_for_col 

	@; loop control ------------
	add r1, #1
	cmp r1, #MTROWS

	blo .L_2Ga_for_row
	@; END -> .L_2Ga_for_row

	.L_end_2Ga:	
		
@;Tarea 2Ha
		
		
	pop {r0-r4, pc}




@;TAREA 2Eb;
@;activa_timer0(init); rutina para activar el timer 0, inicializando o no el
@;	divisor de frecuencia según el parámetro init.
@;	Parámetros:
@;		R0 = init; si 1, restablecer divisor de frecuencia original divFreq0
	.global activa_timer0
activa_timer0:
		push {lr}
		
		
		pop {pc}


@;TAREA 2Ec;
@;desactiva_timer0(); rutina para desactivar el timer 0.
	.global desactiva_timer0
desactiva_timer0:
		push {lr}
		
		
		pop {pc}



@;TAREA 2Ed;
@;rsi_timer0(); rutina de Servicio de Interrupciones del timer 0: recorre todas
@;	las posiciones del vector vect_elem y, en el caso que el código de
@;	activación (ii) sea mayor o igual a 0, decrementa dicho código y actualiza
@;	la posición del elemento (px, py) de acuerdo con su velocidad (vx,vy),
@;	además de mover el sprite correspondiente a las nuevas coordenadas.
@;	Si no se ha movido ningún elemento, se desactivará el timer 0. En caso
@;	contrario, el valor del divisor de frecuencia se reducirá para simular
@;  el efecto de aceleración (con un límite).
	.global rsi_timer0
rsi_timer0:
		push {lr}
		
		
		pop {pc}



.end
