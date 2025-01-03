@;=                                                          	     	=
@;=== RSI_timer3.s: rutinas para desplazar el fondo 3 (imagen bitmap) ===
@;=                                                           	    	=
@;=== Programador tarea 2H: eric.garcia@estudiants.urv.cat				  ===
@;=                                                       	        	=

.include "candy2_incl.i"

TIMER3_DATA = 0x0400010C
TIMER3_CR = 0x0400010E

@;-- .data. variables (globales) inicializadas ---
.data
		.global update_bg3
	update_bg3:	.byte	0			@;1 -> actualizar fondo 3
		.global timer3_on
	timer3_on:	.byte	0 			@;1 -> timer3 en marcha, 0 -> apagado
	sentidBG3X:	.byte	0			@;sentido desplazamiento (0-> inc / 1-> dec)
		.align 1
		.global offsetBG3X
	offsetBG3X: .hword	0			@;desplazamiento vertical fondo 3
	divFreq3: .hword	-13091		@; divisor de frecuencia para timer 3 -> ((F/256)/10) = -13091,39922 
									@; donde 10 = 10 tics/seg y F/256 = 130.913,9921875 Hz
	


@;-- .text. código de las rutinas ---
.text	
		.align 2
		.arm


@;TAREA 2Hb;
@;activa_timer3(); rutina para activar el timer 3.
	.global activa_timer3
activa_timer3:
		push {r0 - r1, lr}
		
		ldr r0, =divFreq3
		ldsh r1, [r0]					@; R1 -> divFreq3
		ldr r0, =TIMER3_DATA
		strh r1, [r0]					@; divFreq3 -> TIMER3_DATA
		
		ldr r0, =TIMER3_CR
		mov r1, #0xC2
		strh r1, [r0]					@; TIMER3 -> BIT 1..0 : 10 -> F/256 | BIT 2 : 0 -> Enlace de contadores desactivado | BIT 6 : 1 -> Interrupciones activadas |
										@; 			 BIT 6 : 1 -> Interrupciones activadas | BIT 7 : 1 -> Timer en marcha
		ldr r0, =timer3_on
		mov r1, #1
		strb r1, [r0]					@; timer3_on -> true
		
		pop {r0 - r1, pc}


@;TAREA 2Hc;
@;desactiva_timer3(); rutina para desactivar el timer 3.
	.global desactiva_timer3
desactiva_timer3:
		push {r0 - r1, lr}
		
		ldr r0, =TIMER3_CR				@; R0 -> 0x0400010E
		ldrh r1, [r0]					@; R1 -> TIMER3_CR
		bic r1, #0x80					@; BIT 7(START/STOP) DEL TIMER3_CR A 0
		strh r1, [r0]
		
		ldr r0, =timer3_on				@; R0 -> [timer3_on]
		mov r1, #0			
		strb r1, [r0]					@; timer3_on -> false
		
		pop {r0 - r1, pc}



@;TAREA 2Hd;
@;rsi_timer3(); rutina de Servicio de Interrupciones del timer 3: detecta el
@;	sentido de movimiento del fondo gráfico según el valor de sentidBG3X,
@;	actualiza su posición (incrementa o decrementa) en offsetBG3X y activa
@;	una variable global update_bg3 para que la RSI de VBlank actualice la
@;	posición de dicho fondo.
	.global rsi_timer3
rsi_timer3:
		push {r0 - r3, lr}
		
		ldr r0, =sentidBG3X
		ldrb r1, [r0]					@; R1 -> sentidBG3X
		
		ldr r2, =offsetBG3X
		ldrh r3, [r2]					@; R3 -> offsetBG3X
		
		cmp r3, #256
		moveq r1, #1					@; Si pos = max_pos -> iniciar ciclo de decremento
		
		cmp r3, #0
		moveq r1, #0					@; Si pos = min_pos -> iniciar ciclo de incremento
		
		cmp r1, #0						@; ciclo_incremento ? offsetBG3X++ : offsetBG3X--
		addeq r3, #1
		subne r3, #1
		
		strb r1, [r0]
		strh r3, [r2]					@; Actualizamos valores de sentidBG3X y offsetBG3X
		
		ldr r0, =update_bg3
		mov r1, #1
		strb r1, [r0]					@; update_bg3 -> true
		
		pop {r0 - r3, pc}



.end
