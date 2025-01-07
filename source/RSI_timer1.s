@;=                                                          	     	=
@;=== RSI_timer1.s: rutinas para escalar los elementos (sprites)	  ===
@;=                                                           	    	=
@;=== Programador tarea 2F: eric.garcia@estudiants.urv.cat			  ===
@;=                                                       	        	=

.include "candy2_incl.i"

TIMER1_DATA = 0x04000104		@; Registro de datos del timer1
TIMER1_CR = 0x04000106			@; Registro de control del timer1

@;-- .data. variables (globales) inicializadas ---
.data
		.global timer1_on
	timer1_on:	.byte	0 				@;1 -> timer1 en marcha, 0 -> apagado
		.align 1
	divFreq1: .hword	-5727			@;divisor de frecuencia para timer 1 --> valor real: -5727,487158


@;-- .bss. variables (globales) no inicializadas ---
.bss
	escSen: .space	1				@;sentido de escalado (0-> dec, 1-> inc)
	escNum: .space	1				@;número de variaciones del factor
		.align 1
	escFac: .space	2				@;factor actual de escalado


@;-- .text. código de las rutinas ---
.text	
		.align 2
		.arm


@;TAREA 2Fb;
@;activa_timer1(init); rutina para activar el timer 1, inicializando el sentido
@;	de escalado según el parámetro init.
@;	Parámetros:
@;		R0 = init;  valor a trasladar a la variable global escSen (0/1)
	.global activa_timer1
activa_timer1:
		push {r0 - r2, lr}
		
		ldr r1, =escSen
		strb r0, [r1]					@; escSen = init
		
		cmp r0, #0						@; CICLO DE DECREMENTO ???
		bne .Lnext_activa_timer1
		ldr r1, =escFac
		mov r2, #1
		mov r2, r2, lsl #8				@; 1,0 EN FORMATO DECIMAL COMA FIJA 0.8.8
		strh r2, [r1]
		mov r1, r2
		bl SPR_fija_escalado			@; SPR_fija_escalado(grupo0, factor de escalado x (1,0), factor de escalado y (1,0))
		
		.Lnext_activa_timer1:
		ldr r0, =escNum
		mov r1, #0
		strb r1, [r0]					@; escNum = 0
		
		ldr r0, =divFreq1
		ldsh r1, [r0]					@; R1 -> divFreq1
		ldr r0, =TIMER1_DATA
		strh r1, [r0]					@; divFreq1 -> TIMER1_DATA
		
		ldr r0, =TIMER1_CR
		mov r1, #0xC1
		strh r1, [r0]					@; TIMER1 -> BIT 1..0 : 01 -> F/64 | BIT 2 : 0 -> Enlace de contadores desactivado | BIT 6 : 1 -> Interrupciones activadas |
										@; 			 BIT 6 : 1 -> Interrupciones activadas | BIT 7 : 1 -> Timer en marcha
		ldr r0, =timer1_on
		mov r1, #1
		strb r1, [r0]					@; timer1_on -> true
		
		pop {r0 - r2, pc}


@;TAREA 2Fc;
@;desactiva_timer1(); rutina para desactivar el timer 1.
	.global desactiva_timer1
desactiva_timer1:
		push {r0 - r1, lr}
		
		ldr r0, =TIMER1_CR				@; R0 -> 0x04000106
		ldrh r1, [r0]					@; R1 -> TIMER1_CR
		bic r1, #0x80					@; BIT 7(START/STOP) DEL TIMER1_CR A 0
		strh r1, [r0]
		
		ldr r0, =timer1_on				@; R0 -> [timer1_on]
		mov r1, #0			
		strb r1, [r0]					@; timer1_on -> false
		
		pop {r0 - r1, pc}



@;TAREA 2Fd;
@;rsi_timer1(); rutina de Servicio de Interrupciones del timer 1: incrementa el
@;	número de escalados y, si es inferior a 32, actualiza factor de escalado
@;	actual según el código de la variable global escSen; cuando llega al máximo
@;	desactiva el timer1.
	.global rsi_timer1
rsi_timer1:
		push {r0 - r2, lr}
		
		ldr r0, =escNum
		ldrb r1, [r0]
		add r1, #1
		cmp r1, #32						@; escNum == 32 ???
		blo .Lnext_rsi_timer1
		
		bl desactiva_timer1				@; Desactivar timer1
		b .Lend_rsi_timer1
		
		.Lnext_rsi_timer1:
		strb r1, [r0]					@; escNum++
		
		ldr r0, =escSen
		ldrb r1, [r0]					@; R1 -> escSen
		
		ldr r0, =escFac
		ldrh r2, [r0]					@; R2 -> escFac
		
		cmp r1, #1						@; incremento ? escFac - 8 : escFac + 8
		subeq r2, #8					@; Intervalo entre [2,1] para el escalado del sprite que corresponde al sprite reducido a la mitad (2) y el tamaño original (1).
		addne r2, #8					@; Por lo tanto hay que repartir esta unidad de variacion del escalado en los 32 tics (1/32) y esto pasarlo al formato coma 
		strh r2, [r0]					@; fija 0.8.8 multiplicando por 2^8, por lo tanto tenemos ((1/32)*2^8) = 8 que vendria a ser nuestra variacion del escalado en coma fija.
		
		mov r0, #0
		mov r1, r2
		bl SPR_fija_escalado			@; SPR_fija_escalado(grupo0, factor de escalado x (escFac), factor de escalado y (escFac))
		
		ldr r0, =update_spr
		mov r1, #1
		strb r1, [r0]					@; update_spr -> true
		
		.Lend_rsi_timer1:
		pop {r0 - r2, pc}



.end
