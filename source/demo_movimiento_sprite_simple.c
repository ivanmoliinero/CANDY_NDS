#include <nds.h>
#include <stdio.h>
#include <time.h>
#include "candy2_incl.h"

// int main() 
// {
//     // Inicializaciones gráficas e interrupciones para que el programa funcione.
//     init_grafA();
// 	TIMER0_CR = 0x00;  		            // inicialmente los timers no generan interrupciones
// 	irqSet(IRQ_TIMER0, rsi_timer0);		// cargar direcciones de las RSI
// 	irqEnable(IRQ_TIMER0);				// habilitar la IRQ correspondiente
//     irqSet(IRQ_VBLANK, rsi_vblank);     // interrupciones para los vertical blank

//     genera_sprites(mapas[9]);   // Generación de los sprites del mapa número 9.
//     genera_mapa1(mapas[9]);     // Generación del patrón ajedreado.

//     consoleDemoInit(); // Inicialización visualización gráfica.
//     printf("DEMO PARA LA VISUALIZACION GRAFICA DE MOVIMIENTO DE SPRITE\n\nPulse A para inicializar el movimiento.");
//     escribe_matriz(mapas[9]);
//     // Encuesta continua para la realización del movimiento gráfico.
//     do
//     {
//         scanKeys();
//         swiWaitForVBlank();
//     } while ((keysHeld() & KEY_A) == 0);
//     // Realización de la demo, intercambio de posiciones lógicas y llamada a activa elemento para el movimiento (se simula movimiento horizontal).
//     mapas[9][2][2] = 0;
//     mapas[9][2][6] = 3;

//     escribe_matriz(mapas[9]); // Muestreo de la matriz.
//     activa_elemento(2, 2, 2, 6); // Movimiento del sprite.
//     activa_timer0(1); // 1 para establecer el divisor de frecuencia original.

//     // Fin de demo, bucle infinito bloqueante.
//     do
//     {
//         swiWaitForVBlank();
//     } while (1);
    
//     return 0;
// }