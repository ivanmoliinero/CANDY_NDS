#include <nds.h>
#include <stdio.h>
#include <time.h>
#include "candy2_incl.h"

unsigned int seed32;                    // Variable para los aleatorios.
extern short divF0;
extern short divFreq0;

// int main()
// {
//     // Variables
//     unsigned char fall_init = 1;        // Para indicar si se debe reiniciar el
//     unsigned char continua;

//     // Inicializaciones gráficas y de interrupciones.
//     init_grafA();
// 	TIMER0_CR = 0x00;  		            // inicialmente los timers no generan interrupciones
// 	irqSet(IRQ_TIMER0, rsi_timer0);		// cargar direcciones de las RSI
// 	irqEnable(IRQ_TIMER0);				// habilitar la IRQ correspondiente
//     irqSet(IRQ_VBLANK, rsi_vblank);     // interrupciones para los vertical blank
//     seed32 = time(NULL);                // inicializar semilla aleatoria.

//     genera_sprites(mapas[12]);   // Generación de los sprites del mapa número 12.
//     genera_mapa1(mapas[12]);     // Generación del patrón ajedreado.
//     consoleDemoInit();
    
//     // Bajar los elementos de la matriz.
//     do
//     {
//         continua = baja_elementos(mapas[12]);                    // Realizar un movimiento.
//         escribe_matriz_testing(mapas[12]);
//         activa_timer0(fall_init);                               // Activar el timer 0 para dicha caída.
//         fall_init = 0;                                          // Reiniciar fall_init para mantener la aceleración de caída.
//         while(timer0_on)
//         {
//             swiWaitForVBlank();                                 // Esperar a que se complete la caída.
//             printf("\x1b[38m\x1b[0;0H                               ");
//             printf("\x1b[38m\x1b[0;0H DIVF0: %d, DIV_FREQ0: %d, TIMER0_DATA: %d", divF0, divFreq0, *(short *)0x04000100);
//         }
//     } while(continua); // se continua mientras haya habido movimiento (simulaci�n del estado de grafos propuesto en el mdeain).

//     do
//     {
//         swiWaitForVBlank();
//     } while (1);
    

//     return 0;
// }