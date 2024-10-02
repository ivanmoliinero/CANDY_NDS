/* ---------------------------------------------------------------- */
/* candy1_main.c : función principal main() para test de tarea 1D 	*/
/* ---------------------------------------------------------------- */

#include <nds.h>
#include <stdio.h>
#include <time.h>
#include "candy1_incl.h"

// NÚMERO DE MAPAS PARA TESTING 1C
#define MAX_1C 11

// NÚMERO DE MAPAS PARA TESTING TOTALES
#define MAX_VAL 22

char matrix[ROWS][COLUMNS];		// matriz global de juego
char mat_mar[ROWS][COLUMNS];	// matriz de marcas

// Definición de las matrices esperadas para cada nivel
char matrices_esperadas[MAX_VAL][ROWS][COLUMNS] = {
    // Matriz esperada para el nivel 1 (NO HAY SECUENCIA)
    {
        {1, 2, 3, 3, 2, 2, 1, 8, 15},
        {1, 2, 3, 3, 2, 2, 8, 15, 15},
        {3, 1, 2, 2, 1, 15, 8, 7, 11},
        {15, 15, 15, 15, 15, 15, 15, 15, 15},
        {8, 15, 8, 15, 2, 3, 7, 4, 2},
        {8, 15, 8, 15, 2, 3, 7, 4, 2},
        {1, 2, 3, 4, 5, 6, 2, 3, 1},
        {8, 15, 8, 15, 2, 3, 7, 4, 2},
        {15, 8, 15, 8, 15, 8, 15, 8, 15}
    },
    // Matriz esperada para el nivel 2 (SOLO HAY SECUENCIA VERTICAL)
    {
        {0, 2, 3, 3, 2, 2, 1, 8, 15},
        {0, 2, 3, 3, 2, 2, 8, 15, 15},
        {0, 1, 2, 2, 1, 15, 8, 7, 11},
        {15, 15, 0, 15, 15, 15, 15, 0, 15},
        {8, 15, 0, 15, 2, 3, 7, 0, 2},
        {8, 15, 0, 15, 2, 3, 7, 0, 2},
        {1, 2, 0, 4, 5, 6, 2, 0, 1},
        {8, 15, 8, 15, 2, 3, 7, 0, 2},
        {15, 8, 15, 8, 15, 8, 15, 8, 15}
    },
	// Matriz esperada para el nivel 3 (SOLO HAY SECUENCIA HORIZONTAL)
	{
        {1, 2, 0, 0, 0, 2, 1, 8, 15},
        {1, 2, 3, 3, 2, 2, 8, 15, 15},
        {3, 1, 2, 2, 1, 15, 8, 7, 11},
        {15, 15, 15, 0, 0, 0, 15, 15, 15},
        {8, 15, 8, 15, 2, 3, 7, 4, 2},
        {8, 15, 8, 15, 2, 3, 7, 4, 2},
        {1, 2, 3, 4, 5, 6, 2, 3, 1},
        {8, 0, 0, 0, 0, 0, 7, 4, 2},
        {15, 8, 15, 8, 15, 8, 15, 8, 15}
    },
	// Matriz esperada para el nivel 4 (CRUCE DE SECUENCIAS EN LA PRIMERA POSICIÓN)
	{
        {0, 0, 0, 0, 2, 2, 1, 8, 15},
        {0, 2, 3, 3, 2, 2, 8, 15, 15},
        {0, 1, 2, 2, 1, 15, 8, 7, 11},
        {15, 15, 15, 15, 15, 15, 15, 15, 15},
        {8, 15, 8, 15, 2, 3, 7, 4, 2},
        {8, 15, 8, 15, 2, 3, 7, 4, 2},
        {1, 2, 3, 4, 5, 6, 2, 3, 1},
        {8, 15, 8, 15, 2, 3, 7, 4, 2},
        {15, 8, 15, 8, 15, 8, 15, 8, 15}
    },
	// Matriz esperada para el nivel 5 (CRUCE DE SECUENCIAS EN LA ÚLTIMA POSICIÓN)
	{
        {1, 2, 3, 3, 2, 2, 1, 8, 15},
        {1, 2, 3, 3, 2, 2, 8, 15, 15},
        {3, 1, 2, 2, 1, 15, 8, 7, 11},
        {15, 15, 15, 15, 15, 15, 15, 15, 15},
        {8, 15, 8, 15, 2, 3, 7, 4, 0},
        {8, 15, 8, 15, 2, 3, 7, 4, 0},
        {1, 2, 3, 4, 5, 6, 2, 3, 0},
        {8, 15, 8, 15, 2, 3, 7, 4, 0},
        {15, 8, 15, 8, 15, 8, 0, 0, 0}
    },
	// Matriz esperada para el nivel 6 (VARIOS CRUCES DE SECUENCIAS)
	{
        {0, 0, 0, 0, 2, 2, 1, 8, 15},
        {1, 2, 0, 3, 2, 2, 8, 15, 15},
        {3, 1, 0, 2, 1, 15, 8, 7, 11},
        {15, 15, 15, 15, 15, 15, 15, 15, 15},
        {8, 15, 8, 15, 2, 0, 0, 0, 2},
        {8, 15, 8, 15, 2, 0, 7, 4, 2},
        {1, 2, 0, 4, 5, 0, 2, 3, 1},
        {8, 15, 0, 15, 2, 3, 7, 4, 2},
        {15, 0, 0, 0, 0, 8, 15, 8, 15}
    },
	// Matriz esperada para el nivel 7 (SECUENCIAS CON GELATINAS SIMPLES)
	{
        {1, 2, 0, 0, 0, 2, 1, 8, 15},
        {1, 2, 0, 3, 2, 2, 8, 15, 15},
        {3, 1, 0, 2, 1, 15, 8, 7, 11},
        {15, 15, 15, 15, 15, 15, 15, 15, 15},
        {8, 15, 8, 15, 2, 3, 7, 4, 2},
        {8, 15, 8, 15, 2, 3, 0, 4, 2},
        {1, 2, 3, 4, 5, 6, 0, 2, 1},
        {8, 15, 8, 0, 0, 0, 0, 4, 2},
        {15, 8, 15, 8, 15, 8, 15, 8, 15}
    },
	// Matriz esperada para el nivel 8 (SECUENCIAS CON GELATINAS DOBLES)
	{
        {1, 2, 0, 8, 0, 2, 1, 8, 15},
        {1, 2, 0, 3, 2, 2, 8, 15, 15},
        {3, 1, 8, 2, 1, 15, 8, 7, 11},
        {15, 15, 15, 15, 15, 15, 15, 15, 15},
        {8, 15, 8, 15, 2, 3, 7, 4, 2},
        {8, 15, 8, 15, 2, 3, 0, 4, 2},
        {1, 2, 3, 4, 5, 6, 8, 2, 1},
        {8, 15, 8, 0, 0, 8, 0, 4, 2},
        {15, 8, 15, 8, 15, 8, 15, 8, 15}
    },
	// Matriz esperada para el nivel 9 (SECUENCIAS DE GELATINA DOBLE Y SIMPLE)
	{
        {0, 0, 0, 3, 2, 2, 1, 8, 15},
        {0, 2, 3, 3, 2, 2, 8, 15, 15},
        {8, 1, 2, 2, 1, 15, 8, 7, 11},
        {0, 15, 15, 15, 15, 15, 15, 15, 15},
        {8, 15, 8, 15, 2, 3, 7, 4, 2},
        {8, 15, 8, 15, 2, 3, 7, 0, 2},
        {1, 2, 3, 4, 5, 6, 2, 8, 1},
        {8, 15, 8, 15, 2, 0, 0, 8, 2},
        {15, 8, 15, 8, 15, 8, 15, 8, 15}
    },
	// Matriz esperada para el nivel 10 (SECUENCIAS CRUZADAS EN  LAS 4 ESQUINAS Y BORDES)
	{
        {0, 0, 0, 0, 0, 0, 0, 0, 0},
        {0, 2, 3, 3, 2, 2, 8, 15, 0},
        {0, 1, 2, 2, 1, 15, 8, 7, 0},
        {0, 15, 15, 15, 15, 15, 15, 15, 0},
        {0, 15, 8, 15, 2, 3, 7, 4, 0},
        {0, 15, 8, 15, 2, 3, 7, 4, 0},
        {0, 2, 3, 4, 5, 6, 2, 3, 0},
        {0, 15, 8, 15, 2, 3, 7, 4, 0},
        {0, 0, 0, 0, 0, 0, 0, 0, 0}
    },
	// Matriz esperada para el nivel 11 (CRUCE DE SECUENCIAS ENTRE LA ZONA VERTICAL Y HORIZONTAL
	{
        {1, 2, 3, 3, 2, 2, 1, 8, 15},
        {1, 2, 3, 3, 2, 2, 8, 15, 15},
        {3, 1, 2, 2, 1, 15, 8, 7, 11},
        {15, 15, 15, 15, 15, 15, 15, 15, 15},
        {8, 15, 8, 15, 2, 3, 7, 0, 0},
        {8, 15, 8, 15, 2, 3, 7, 0, 0},
        {1, 2, 3, 4, 5, 6, 2, 0, 0},
        {8, 15, 8, 15, 0, 0, 0, 0, 0},
        {15, 8, 15, 8, 0, 0, 0, 0, 0}
    }
};

char compararMatrices(char matriz_base[ROWS][COLUMNS], char matriz_esperada[ROWS][COLUMNS]) {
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
	unsigned char level = MAX_1C;		// nivel del juego (nivel inicial = 11) -> EMPIEZAN TESTS TAREA D
	
	consoleDemoInit();			// inicialización de pantalla de texto
	printf("candyNDS (prueba tarea 1D)\n");
	printf("\x1b[38m\x1b[1;0H  nivel: %d", level);

	do							// bucle principal de pruebas
	{
		copia_matriz(matrix, mapas[level]);	// sustituye a inicializa_matriz()
		escribe_matriz_testing(matrix);
		if (hay_secuencia(matrix))			// si hay secuencias
		{
			retardo(10);
			elimina_secuencias(matrix, mat_mar);
			if(!compararMatrices(matrix, matrices_esperadas[level - MAX_1C]))
			{
				printf("\x1b[39m\x1b[3;0H CORRECTO: NO");
				escribe_matriz_testing(matrix);
			}
			else
			{
				printf("\x1b[39m\x1b[3;0H CORRECTO: SI");
				escribe_matriz_testing(matrix);
			}
		}
		else
		{
			printf("\x1b[39m\x1b[3;0H NO HAY SECUENCIA");
		}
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
