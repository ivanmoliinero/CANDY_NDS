@;=                                                          	     	=
@;=== RSI_timer2.s: rutinas para animar las gelatinas (metabaldosas)  ===
@;=                                                           	    	=
@;=== Programador tarea 2G: javimejias.mejias@estudiants.urv.cat	  ===
@;=                              

@; constants (start) ++++++++++++++++++++++++++++++++
TIMER2_DATA = 0x04000108
TIMER2_CR = 0x0400010A

MTOTAL_2 = (ROWS*COLUMNS) * 2
@; constants (end)   --------------------------------                         	        	

.include "candy2_incl.i"


@;-- .data. variables (globales) inicializadas ---
.data
		.global update_gel
	update_gel:	.byte	0			@;1 -> actualiza gelatinas
		.global timer2_on
	timer2_on:	.byte	0 			@;1 -> timer2 en marcha, 0 -> apagado
		.align 1
	divFreq2: .hword	-5237		@;divisor de frecuencia para timer 2 (100 Hz)



@;-- .text. código de las rutinas ---
.text	
		.align 2
		.arm


@;TAREA 2Gb;
@;activa_timer2(); rutina para activar el timer 2.
	.global activa_timer2
activa_timer2:
	push {r0-r1, lr}
	
	ldr r0, =timer2_on
	mov r1, #1
	strb r1, [r0]		@; timer2_on = 1

	ldr r0, =TIMER2_DATA

	ldr r1, =divFreq2
	ldrh r1, [r1]			@; r1 = divFreq2
	strh r1, [r0]			@; TIMER2_DATA = divFreq2

	mov r1, #0b11000001
	strh r1, [r0, #2]		@; TIMER2_CR = divFreq2
	
	pop {r0-r1, pc}


@;TAREA 2Gc;
@;desactiva_timer2(); rutina para desactivar el timer 2.
	.global desactiva_timer2
desactiva_timer2:
    push {r0-r1, lr}

    ldr r0, =timer2_on
    mov r1, #0
    ldrb r1, [r0]        @; timer2_on = 0

    ldr r0, =TIMER2_CR
    strh r1, [r0]        @; TIMER2_CR = 0

    pop {r0-r1, pc}



@;TAREA 2Gd;
@;rsi_timer2(); rutina de Servicio de Interrupciones del timer 2: recorre todas
@;	las posiciones de la matriz mat_gel[][] y, en el caso que el código de
@;	activación (ii) sea mayor o igual a 1, decrementa dicho código en una unidad
@;	y, en el caso que alguna llegue a 0, incrementa su código de metabaldosa y
@;	activa una variable global update_gel para que la RSI de VBlank actualice
@;	la visualización de dicha metabaldosa.
	.global rsi_timer2
rsi_timer2:
	push {r0-r3, lr}
	
	ldr r0, =mat_gel		@; r0 = &mat_gel[0][0]
	add r1, r0, #MTOTAL_2	@; dirección de memoria de (mat_gel[MTROWS-1][MTCOLS - 1] + 2)

	mov r3, #0				@; r3 = update_gel = 0

	.L_2Gd_while_gel:
	
		ldsb r2, [r0]		@; r2 = mat_gel[row][col].ii
		cmp r2, #0

		beq .L_2Gd_eq

		@; if (ii > 0) {
			subgt r2, #1		@; ii--
			strgtb r2, [r0]		@; mat_gel[row][col].ii--
		@; }

		b .L_2Gd_while_gel_continue

		.L_2Gd_eq:

			ldrb r2, [r0, #GEL_IM]		@; r2 = mat_gel[row][col].im

			cmp r2, #7
			moveq r2, #0		@; im = 0 (gelatina simple)
			beq .L_2Gd_str

			cmp r2, #15		
			moveq r2, #8		@; im = 8 (gelatina doble)
			beq .L_2Gd_str

			add r2, #1			@; im++

			.L_2Gd_str:
				strb r2, [r0, #GEL_IM]		@; mat_gel[row][col].im = r2 (actualizar im)

			mov r3, #1			@; update_gel = 1

		.L_2Gd_while_gel_continue:
		@; loop control --
		add r0, #GEL_TAM		@; siguiente gelatina
		cmp r0, r1
		bne .L_2Gd_while_gel

		cmp r3, #1
		ldreq r0, =update_gel
		streqb r3, [r0]			@; update_gel = 1

	
	pop {r0-r3, pc}



.end
