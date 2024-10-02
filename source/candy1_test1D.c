/* ---------------------------------------------------------------- */
/* candy1_main.c : función principal main() para test de tarea 1D 	*/
/* ---------------------------------------------------------------- */

#include <nds.h>
#include <stdio.h>
#include <time.h>
#include "candy1_incl.h"

// NÚMERO DE MAPAS PARA TESTING
#define MAX_VAL 11

char matrix[ROWS][COLUMNS];		// matriz global de juego
char mat_mar[ROWS][COLUMNS];	// matriz de marcas

/*
	TESTS TAREA 1D
		1- NO HAY SECUENCIA
		2- SOLO HAY SECUENCIA VERTICAL
		3- SOLO HAY SECUENCIA HORIZONTAL
		4- CRUCE DE SECUENCIAS EN LA PRIMERA POSICIÓN
		5- CRUCE DE SECUENCIAS EN LA ÚLTIMA POSICIÓN
		6- VARIOS CRUCES DE SECUENCIAS
		7- SECUENCIAS CON GELATINAS SIMPLES
		8- SECUENCIAS CON GELATINAS DOBLES
		9- SECUENCIAS DE GELATINA DOBLE Y SIMPLE
		10- SECUENCIAS CRUZADAS EN  LAS 4 ESQUINAS Y BORDES
		11- VARIEDAD DE SECUENCIAS
		12- CRUCE DE SECUENCIAS ENTRE LA ZONA VERTICAL Y HORIZONTAL
		13- SECUENCIAS EN LA ZONA VERTICAL
		14- SECUENCIAS EN LA ZONA HORIZONTAL
*/

// Definición de las matrices esperadas para cada nivel
char matrices_esperadas[MAX_VAL][ROWS][COLUMNS] = {
    // Matriz esperada para el nivel 1
    {
        {0, 0, 0, 0, 0}, 
        {0, 0, 0, 0, 0},
        {0, 0, 0, 0, 0},
        {0, 0, 0, 0, 0},
        {0, 0, 0, 0, 0}
    },
    // Matriz esperada para el nivel 2 (cambia estos valores según sea necesario)
    {
        {1, 1, 1, 0, 0}, 
        {0, 0, 0, 0, 0},
        {0, 0, 0, 0, 0},
        {0, 0, 0, 0, 0},
        {0, 0, 0, 0, 0}
    },
};

char compararMatrices(int matriz_base[ROWS][COLUMNS], int matriz_esperada[ROWS][COLUMNS]) {
    for (int i = 0; i < ROWS; i++) {
        for (int j = 0; j < COLUMNS; j++) {
            if (matriz_base[i][j] != matriz_esperada[i][j]) {
                return 0; // Las matrices no coinciden
            }
        }
    }
    return 1; // Las matrices son iguales
}

int main(void)
{
	unsigned char level = 11;		// nivel del juego (nivel inicial = 11) -> EMPIEZAN TESTS TAREA D
	
	consoleDemoInit();			// inicialización de pantalla de texto
	printf("candyNDS (prueba tarea 1D)\n");
	printf("\x1b[38m\x1b[1;0H  nivel: %d", level);

	do							// bucle principal de pruebas
	{
		copia_matriz(matrix, mapas[level]);	// sustituye a inicializa_matriz()
		escribe_matriz_testing(matrix);
		if (hay_secuencia(matrix))			// si hay secuencias
			elimina_secuencias(matrix, mat_mar);
			if(!compararMatrices(matrix, matrices_esperadas[level]))
				printf("\x1b[39m\x1b[3;0H CORRECTO: NO");
			else
				printf("\x1b[39m\x1b[3;0H CORRECTO: SI");
		else
			printf("\x1b[39m\x1b[3;0H NO HAY SECUENCIA");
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
}
