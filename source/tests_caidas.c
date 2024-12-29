// ##################### PROGRAMA PARA TESTEAR LAS CAÍDAS DE LOS ELEMENTOS #####################
// En este programa se prueba la caída vertical i lateral de sprites, que a su vez
// sirve para testear la rutina de activa_elemento y todo el bloque relacionado con la animación
// de los sprites
// #############################################################################################

// ##################### INCLUDES #####################
#include <nds.h>
#include <stdio.h>
#include <time.h>
#include "candy2_incl.h"

// ##################### CONSTANTES #####################
#define NUM_TESTS 10

// ##################### VARIABLES GLOBALES #####################
unsigned int seed32;                    // Variable para los aleatorios.
extern short divF0;
extern short divFreq0;
char mapa_actual[ROWS][COLUMNS];

/*
 * Mapas para los tests de caídas. Consultar candy2_conf.s para ver
 * mapas y lo que se pretende testear.
 */
short testing_graph_maps[] = 
{
    4,
    10,
    12,
    13,
    14,
    15,
    16,
    17,
    18,
    19
};

// ##################### SUBRUTINAS DE SOPORTE #####################
/**
 * Rutina que inicializa las interrupciones del timer0 y las gráficas.
 */
void inicializa_interrupciones_timer0()
{
    init_grafA();
	TIMER0_CR = 0x00;  		            // inicialmente los timers no generan interrupciones
	irqSet(IRQ_TIMER0, rsi_timer0);		// cargar direcciones de las RSI
	irqEnable(IRQ_TIMER0);				// habilitar la IRQ correspondiente
    irqSet(IRQ_VBLANK, rsi_vblank);     // interrupciones para los vertical blank
    seed32 = time(NULL);                // inicializar semilla aleatoria.
    consoleDemoInit();
}

// ##################### PROGRAMA PRINCIPAL #####################
// int main() 
// {
//     // Variables del programa principal
//     unsigned char fall_init;        // Para indicar si se debe reiniciar la aceleración de caída.
//     unsigned char continua;
//     int num_test = 0, keys;

//     inicializa_interrupciones_timer0();

//     do
//     {
//         genera_sprites(mapas[testing_graph_maps[num_test]]);   // Generación de los sprites del mapa número num_test.
//         genera_mapa1(mapas[testing_graph_maps[num_test]]);     // Generación del patrón ajedreado.
//         fall_init = 1;
//         printf("\x1b[0;0H TEST %d", num_test);
//         printf("\x1b[1;0H MAPA: %d", testing_graph_maps[num_test]);
//         printf("\x1b[7;16H A: Ejecutar");
//         printf("\x1b[8;16H B: Siguiente");
//         printf("\x1b[9;16H X: Anterior");
//         do
//         {
//             scanKeys();
//             keys = keysHeld();
//             swiWaitForVBlank();
//         } while (!(keys & KEY_A || keys & KEY_B || keys & KEY_X));
//         retardo(1);
//         printf("\x1b[2J"); // Limpiar pantalla.
        
//         if(keys & KEY_B)
//         {
//             num_test++; // No se controla final ya que sirve para determinar la finalización del bucle principal.
//         }
//         else if((keys & KEY_X))
//         {
//             if(num_test > 0)  // Se inclye aquí para evitar ejecución si en el nivel 0 se pulsa X.
//             {
//                 num_test--;
//             }
//         }
//         else // Ni X ni B se han pulsado; para salir de la encuesta bloqueante se ha pulsado A.
//         { 
//             copia_matriz(mapa_actual, mapas[testing_graph_maps[num_test]]); // Se copia el mapa para poder realizar modificaciones sin afectar
//                                                                       // a la variable global.
//             do
//             {
//                 continua = baja_elementos(mapa_actual);                 // Realizar un movimiento.
//                 escribe_matriz_testing(mapa_actual);
//                 activa_timer0(fall_init);                               // Activar el timer 0 para dicha caída.
//                 fall_init = 0;                                          // Reiniciar fall_init para mantener la aceleración de caída.
//                 while(timer0_on)
//                 {
//                     swiWaitForVBlank();                                             // Esperar a que se complete la caída ...
//                     printf("\x1b[0;0H                                               ");     // ... e ir mostrando valores de divisores de frecuencia.
//                     printf("\x1b[38m\x1b[0;0H DIVF0: %d, DIV_FREQ0: %d, TIMER0_DATA: %d", divF0, divFreq0, *(short *)0x04000100);
//                 }
//             } while(continua); // se continua mientras haya habido movimiento (simulación del estado de grafos propuesto en el main).

//             printf("\x1b[0m\x1b[7;16H A: No avanzar");
//             printf("\x1b[8;16H B: Siguiente");
//             printf("\x1b[9;16H X: Anterior");
//             do
//             {
//                 scanKeys();
//                 keys = keysHeld();
//                 swiWaitForVBlank();
//             } while (!(keys & KEY_A || keys & KEY_B || keys & KEY_X));
//             retardo(1);
            
//             if(keys & KEY_B)
//             {
//                 num_test++; // No se controla final ya que sirve para determinar la finalización del bucle principal.
//             }
//             else if(keys & KEY_X && num_test > 0)
//             {
//                 num_test--;
//             } // Si se ha pulsado A, no hacer nada.

//             printf("\x1b[2J"); // Limpiar pantalla.
//         }
//     } while (num_test < NUM_TESTS);

//     printf("\x1b[2;3H FIN TESTS");
//     do
//     {
//         swiWaitForVBlank(); // Bucle indefinido para esperar a final de ejecución relajando el uso de CPU.
//     } while (1);
// }