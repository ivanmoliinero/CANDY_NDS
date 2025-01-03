@;=                                                          	     	=
@;=== RSI_timer0.s: rutinas para mover los elementos (sprites)		  ===
@;=                                                           	    	=
@;=== Programador tarea 2E: xxx.xxx@estudiants.urv.cat				  ===
@;=== Programador tarea 2G: yyy.yyy@estudiants.urv.cat				  ===
@;=== Programador tarea 2H: eric.garcia@estudiants.urv.cat				  ===
@;=                                                       	        	=

.include "candy2_incl.i"

@; ##################### CONSTANTES #####################
OAM_MEM = 0x07000000	
TIMER0_DATA = 0x04000100
TIMER0_CR = 0x04000102
VARIACION = 29				// TODO: Preguntar si es correcto
LIMITE_DIV_FREQ = -1694		
MAP_PTR_BG1 = 0x6000000
BG3X = 0x04000038
@; ##################### ---------- ##################### // TODO: Actualizar constantes en archivo de conf, temporalmente en este.

@;-- .data. variables (globales) inicializadas ---
.data
		.global update_spr
	update_spr:	.byte	0			@;1 -> actualiza sprites
		.global timer0_on
	timer0_on:	.byte	0 			@;1 -> timer0 en marcha, 0 -> apagado
			.align 1
		.global divFreq0
	divFreq0: .hword	-5754		@; divisor de frecuencia inicial para timer 0 
									@; Frecuencia de entrada: F/64 (segunda más alta).
									@; Número de tics / 0.35 segundos (n) = 32, según inicialización de campo ii propuesto
									@; en el manual de la práctica 2 (sin esta limitación, n se podría escoger a gusto
									@; para conseguir un movimiento más o menos fluido). // TODO: Revisar corrección divFreq0 


@;-- .bss. variables (globales) no inicializadas ---
.bss
		.align 1
	.global divF0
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
	ldr r2, =update_spr
	ldrb r3, [r2]				@; R3 = update_spr
	cmp r3, #0
	beq .Lrsi_vblank_cont		@; Si R3 == 0, no actualizar sprites en OAM ...
	mov r0, #OAM_MEM
	mov r1, #128
	bl SPR_actualiza_sprites	@;... si no, actualizar los 128 sprites de OAM ...
	mov r3, #0
	strb r3, [r2]				@; ... y update_spr = 0 de nuevo pues ya se ha realizado la actualización.
	
.Lrsi_vblank_cont:	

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
		cmp r2, #COLUMNS

		blo .L_2Ga_for_col

		@; END -> .L_2Ga_for_col 

	@; loop control ------------
	add r1, #1
	cmp r1, #ROWS

	blo .L_2Ga_for_row
	@; END -> .L_2Ga_for_row

	.L_end_2Ga:	
		
@;Tarea 2Ha
		ldr r0, =update_bg3
		ldrb r1, [r0]
		
		cmp r1, #0
		beq .Lend_rsi_vblank
		
		ldr r1, =offsetBG3X
		ldrh r2, [r1]
		mov r2, r2, lsl #8
		ldr r1, =BG3X
		str r2, [r1]
		
		mov r1, #0
		strb r1, [r0]
		
	.Lend_rsi_vblank:

	pop {r0-r4, pc}


@;TAREA 2Eb;
@;activa_timer0(init); rutina para activar el timer 0, inicializando o no el
@;	divisor de frecuencia según el parámetro init.
@;	Parámetros:
@;		R0 = init; si 1, restablecer divisor de frecuencia original divFreq0
	.global activa_timer0
activa_timer0:
		push {r1, r2, lr}

		cmp r0, #0						@; Si init == 0...
		ldreq r2, =TIMER0_DATA			@; ... cargar en R2 TIMER0_DATA ...
		beq .Lactiva_timer0_activate	@; ... e ir a activar el timer ...

		ldr r1, =divFreq0				
		ldsh r1, [r1]					@; ... si no, R1 = div freq inicial timer0 ...
		ldr r2, =divF0
		strh r1, [r2]					@; ... divF0 = divFreq0 ...
		ldr r2, =TIMER0_DATA
		strh r1, [r2]					@; ... y TIMER0_DATA = divFreq0.

.Lactiva_timer0_activate:
		mov r1, #0xC1					@; bit 7 (start), bit 6 (enable IRQ) y bit 0 = 1 (FREC_ENT = F/64, 523.656 Hz approx).		
		strh r1, [r2, #2]				@; Actualizar TIMER0_CR

		mov r1, #1
		ldr r2, =timer0_on				@; Finalmente, indicar que timer0_on = 1 (iniciado).
		strb r1, [r2]	

		pop {r1, r2, pc}


@;TAREA 2Ec;
@;desactiva_timer0(); rutina para desactivar el timer 0.
	.global desactiva_timer0
desactiva_timer0:
		push {r0, r1, lr}

		mov r0, #0					
		ldr r1, =TIMER0_CR				@; Desactivar timer con registro de control (se pone todo a 0
										@; para poder reaprovechar el mov parar timer0_on, en la activación
										@; del timer se reconfigura la frecuencia de entrada para dicho timer).
		strh r0, [r1]

		ldr r1, =timer0_on
		strb r0, [r1]					@; Indicar que timer0_on = 0 (parado).
		
		pop {r0, r1, pc}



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
		push {r0 - r7, lr}
		ldr r3, =n_sprites
		ldrb r3, [r3] 					@; R3 = n_sprites
		mov r0, #0						@; R0 = índice de recorrido del vector.
		mov r7, #0						@; R7 = índice de conteo de sprites analizados.

		@; Se necesita un doble índice, esto se debe a que el recorrido debe ser sobre n_sprites elementos,
		@; que no quiere decir que sea sobre las primeras n_sprites posiciones del vector vect_elem.
		@; Adicionalmente, a la rutina SPR_mueve_sprite hay que comunicar el índice del sprite que se
		@; desea mover, que en este caso si tiene relación directa con la posición de la información del sprite
		@; en vect_elem.

		ldr r4, =vect_elem				@; R4 = vect_elem (== &(vect_elem[0])).
		mov r6, #0						@; R6 = hay_movimiento (booleano).

.Lrsi_timer0_for:
		cmp r7, r3						@; Si índice_conteo == n_sprites ...
		beq .Lrsi_timer0_end_for		@; ... fin de bucle de la interrupción.
		@; A diferencia de otros bucles for realizados a lo largo del proyecto,
		@; en este caso NO SE PUEDE ANTICIPAR QUE SIEMPRE VAYA A HABER UNA ITERACIÓN
		@; COMO MÍNIMO; puede darse el caso (aunque no debería pasar) que n_sprites = 0.

	@; Procesamiento del sprite en la posición del vector r0.
		ldsh r1, [r4]					@; R1 = (vect_elem[r0]).ii (no se indica el campo ELE_II para evitar sumar innecesariamente 0).
		cmp r1, #-1						@; Si en la posición no tenemos un sprite ...
		beq .Lrsi_timer0_next			@; ... siguiente posición del vector ... 
		add r7, #1						@; si no, se cuenta un sprite que se va a analizar.
		cmp r1, #0						@; Si el sprite no requiere movimiento ...
		beq .Lrsi_timer0_next			@; ... ir a buscar el siguiente.

		mov r6, #1						@; Indicar que ha habido movimiento de sprite.
		sub r1, #1
		strh r1, [r4]					@; (vect_elem[r0]).ii--;

		ldrh r1, [r4, #ELE_PX]			@; R1 = px (siempre será positivo).
		ldsh r2, [r4, #ELE_PY]			@; R2 = py (puede ser negativo, se debe cargar como tal).
		ldsh r5, [r4, #ELE_VX]			@; R5 = vx (las velocidades pueden ser negativas en la recombinación de elementos).
		add r1, r5						@; R1 (px) += vx (si la velocidad es negativa, se decrementará).
		ldsh r5, [r4, #ELE_VY]			@; R5 = vy (las velocidades pueden ser negativas en la recombinación de elementos).
		add r2, r5						@; R2 (py) += vy (si la velocidad es negativa, se decrementará).
		strh r1, [r4, #ELE_PX]
		strh r2, [r4, #ELE_PY]			@; Actualizar la nueva posición del sprite en vect_elem ...
		bl SPR_mueve_sprite				@; ... y en oam_data.
		
.Lrsi_timer0_next:
		add r0, #1						@; Se incremwenta el índice de recorrido del vector.
		add r4, #ELE_TAM				@; ... Se incrementa el índice de acceso en ELE_TAM unidades (redireccionamiento de vector)...
		b .Lrsi_timer0_for				@; ... y vuelta a inicio de for.

.Lrsi_timer0_end_for:

		cmp r6, #0						@; Si no ha habido movimiento ...
		beq .Lrsi_timer0_deactivate		@; ... ir a desactivar timer 0.

		ldr r0, =update_spr				@; Si no, cargamos dir mem de update_spr ...
		strb r6, [r0]					@; ... y lo ponemos a 1 (ha habido movimiento de sprites) ...			
		ldr r0, =divF0
		ldsh r1, [r0]
		ldr r2, =LIMITE_DIV_FREQ
		cmp r1, r2						@; ... además si no se ha llegado a la velocidad máxima ...
		bge .Lrsi_timer0_end

		ldr r2, =VARIACION
		add r1, r2						@; ... modificar divF0 para efecto aceleración ...
		strh r1, [r0]					@; ... y guardarlo tanto en divF0 ...
		ldr r0, =TIMER0_DATA	
		strh r1, [r0]					@; ... como en TIMER0_DATA ...
		b .Lrsi_timer0_end				@; ... e ir al final de la RSI.

.Lrsi_timer0_deactivate:
		bl desactiva_timer0

.Lrsi_timer0_end:
		pop {r0 - r7, pc}

.end
