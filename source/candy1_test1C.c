/* ---------------------------------------------------------------- */
/* candy1_main.c : función principal main() para test de tarea 1C 	*/
/*					(requiere tener implementada la tarea 1E)		*/
/* ---------------------------------------------------------------- */

#include <nds.h>
#include <stdio.h>
#include <time.h>
#include "candy1_incl.h"

// NÚMERO DE MAPAS PARA TESTING
#define MAX_VAL 22

char matrix[ROWS][COLUMNS];		// matriz global de juego

/*int main(void)
{	char esperado[] = 
	{
		// RESULTADOS ESPERADOS PARA CADA MAPA (0 -> NO HAY SECUENCIA | 1 -> HAY SECUENCIA)
	
		0, // 1- SOLO BLOQUES IGNORADOS
		1, // 2- SOLO SECUENCIAS EN LA ZONA HORIZONTAL
		1, // 3- SOLO SECUENCIAS EN LA ZONA VERTICAL
		1, // 4- SECUENCIA HORIZONTAL EN LA ZONA VERTICAL/HORIZONTAL
		1, // 5- SECUENCIA VERTICAL EN LA ZONA VERTICAL/HORIZONTAL
		1, // 6- SECUENCIA VERTICAL EN LA PRIMERA POSICIÓN
		1, // 7- SECUENCIA HORIZONTAL EN LA PRIMERA POSICIÓN
		1, // 8- SECUENCIA VERTICAL EN LA ÚLTIMA POSICIÓN
		1, // 9- SECUENCIA HORIZONTAL EN LA ÚLTIMA POSICIÓN
		0, // 10- BLOQUES VARIADOS PERO NO HAY SECUENCIA
		1  // 11- SECUENCIA VERTICAL Y HORIZONTAL JUNTAS 
	}; 
	unsigned char level = 0;		// nivel del juego (nivel inicial = 0)
	
	consoleDemoInit();			// inicialización de pantalla de texto
	printf("candyNDS (prueba tarea 1C)\n");
	printf("\x1b[38m\x1b[1;0H  nivel: %d", level);

	do							// bucle principal de pruebas
	{
		copia_matriz(matrix, mapas[level]);	// sustituye a inicializa_matriz()
		escribe_matriz_testing(matrix);
		if (hay_secuencia(matrix) == esperado[level])			// si hay secuencias
			printf("\x1b[39m\x1b[3;0H CORRECTO: SI");
		else
			printf("\x1b[39m\x1b[3;0H CORRECTO: NO");
		retardo(3);
		printf("\x1b[39m\x1b[3;19H (pulse A/B)");
		do
		{	swiWaitForVBlank();
			scanKeys();					// esperar pulsación tecla 'A' o 'B'
		} while (!(keysHeld() & (KEY_A | KEY_B)));
		printf("\x1b[3;0H                               ");
		retardo(3);
		if (keysHeld() & KEY_A)			// si pulsa 'A',
		{								// pasa a siguiente nivel
			level = (level + 1) % MAX_VAL;
			printf("\x1b[38m\x1b[1;8H %d", level);
		}
	} while (1);
	return(0);
}*/
