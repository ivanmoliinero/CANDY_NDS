#include <nds.h>
#include <stdio.h>
#include <time.h>
#include "candy2_incl.h"

unsigned int seed32;                    // Variable para los aleatorios.
extern short divF0;
extern short divFreq0;


// inicioCronometro():
// utiliza los timers 1 y 2 encadenados, como un cronómetro de alta precición,
// llegando a contar hasta 2**32 tics (aprox. 4.000 millones), donde cada tic es
// un periodo del reloj principal que presenta una frecuencia de 33.513.982 Hz.
void inicioCronometro()
{
	TIMER1_DATA = 0;
	TIMER2_DATA = 0;
	TIMER2_CR = TIMER_ENABLE | TIMER_CASCADE;
	TIMER1_CR = TIMER_ENABLE;
}

// paroCronometro():
// para los timers 1 y 2, y devuelve el número de microsegundos desde que
// se inició el cronómetro (máx. 2 minutos).
unsigned int paroCronometro()
{
	unsigned int tic_count;
	
	TIMER1_CR = 0;		// para los timers
	TIMER2_CR = 0;
	tic_count = ((unsigned int)TIMER2_DATA << 16) | TIMER1_DATA;
	return(tic_count/33.513982);
}


// int main()
// {
//     // Variables
//     unsigned char fall_init = 1;        // Para indicar si se debe reiniciar el
//     unsigned char continua;
// 	int microsec;
	
//     // Inicializaciones gráficas y de interrupciones.
//     init_grafA();
// 	TIMER0_CR = 0x00;  		            // inicialmente los timers no generan interrupciones
// 	irqSet(IRQ_TIMER0, rsi_timer0);		// cargar direcciones de las RSI
// 	irqEnable(IRQ_TIMER0);				// habilitar la IRQ correspondiente
//     irqSet(IRQ_VBLANK, rsi_vblank);     // interrupciones para los vertical blank
//     seed32 = time(NULL);                // inicializar semilla aleatoria.

//     genera_sprites(mapas[10]);   // Generación de los sprites del mapa número 9.
//     genera_mapa1(mapas[10]);     // Generación del patrón ajedreado.
//     consoleDemoInit();
    
//     // Bajar los elementos de la matriz.
//     do
//     {
//         swiWaitForIRQ();
// 		if (timer0_on == 0)		// Esperar a que se complete la caída.
// 		{
// 			inicioCronometro();
// 			continua = baja_elementos(mapas[10]);                   // Realizar un movimiento.
// 			microsec = paroCronometro();
// 			activa_timer0(fall_init);                               // Activar el timer 0 para dicha caída.
// 			escribe_matriz_testing(mapas[10]);
// 			fall_init = 0;                                          // Reiniciar fall_init para mantener la aceleración de caída.
//             printf("\x1b[38m\x1b[6;0H micros baja_elemento(): %d  ", microsec);
// 		}
// 		/*
//         else
//         {
//            //printf("\x1b[38m\x1b[4;0H                               ");
//             printf("\x1b[38m\x1b[4;0H DIVF0: %d, DIV_FREQ0: %d, TIMER0_DATA: %d  ", divF0, divFreq0, *(short *)0x04000100);
//         }
// 		*/
//     } while(continua); // se continua mientras haya habido movimiento (simulaci�n del estado de grafos propuesto en el mdeain).
//     do
//     {
//         swiWaitForVBlank();
//     } while (1);
    

//     return 0;
// }