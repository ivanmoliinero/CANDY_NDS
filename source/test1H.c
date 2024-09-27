#include <nds.h>
#include <stdio.h>
#include <time.h>
#include "candy1_incl.h"

char matrix[ROWS][COLUMNS];		// matriz global de juego
unsigned char pos_sug[6];		// posiciones de una sugerencia de combinación
unsigned int seed32;			// semilla de números aleatorios

/* ---------------------------------------------------------------- */
/* candy1_main.c : función principal main() para test de tarea 1H 	*/
/* ---------------------------------------------------------------- */
/*int main()
{
	unsigned char level = 11;		// nivel del juego (nivel inicial = 0)
	
	consoleDemoInit();			// inicialización de pantalla de texto
	printf("candyNDS (prueba tarea 1H)\n");
	printf("\x1b[38m\x1b[1;0H  nivel: %d", level);

	do							// bucle principal de pruebas
	{
		copia_matriz(matrix, mapas[level]);	// sustituye a inicializa_matriz()
		escribe_matriz_testing(matrix);
		// Se presupone que los tests tienen alguna combinación disponible.
		retardo(3);
		sugiere_combinacion(matrix, pos_sug); 		// genera las posiciones sugeridas.
		oculta_elementos(matrix, pos_sug);
		escribe_matriz_testing(matrix);				// Reescribe los elementos en la matriz.
		printf("\x1b[39m\x1b[3;19H (pulse A/B)");
		do
		{	swiWaitForVBlank();
			scanKeys();					// esperar pulsación tecla 'A' o 'B'
		} while (!(keysHeld() & (KEY_A | KEY_B)));
		muestra_elementos(matrix, pos_sug);
		printf("\x1b[3;0H                               ");
		retardo(3);
	} while (1);

	return 0;
}*/