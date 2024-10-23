/* code_tests_1.txt  :  trozos de código para testear algunas tareas de la
						fase 1 de la práctica CandyNDS (fase 1) */


/* ---------------------------------------------------------------- */
/* candy1_main.c : función principal main() para test de tarea 1A 	*/
/*					(requiere tener implementada la tarea 1E)		*/
/* ---------------------------------------------------------------- */

#include <nds.h>
#include <stdio.h>
#include <time.h>
#include "candy1_incl.h"

// global constants (start) ++++++++++++++++++++++++++++++++
#define BLOQUE_SOLIDO 7
#define HUECO 15
#define VACIO 0
#define GELATINA_SIMPLE 8
#define GELATINA_DOBLE 16

#define NORTE 3
#define OESTE 2
#define SUR 1
#define ESTE 0
// global constants (end)   --------------------------------

typedef char game_matrix_t[ROWS][COLUMNS];

// global variables (start) ++++++++++++++++++++++++++++++++
char matrix[ROWS][COLUMNS]; 
unsigned seed32;
// global variables (end)   --------------------------------

/**
 * @brief Automatiza los tests de los mapas para la función 1A
 * @returns test_case_successful -> 1; else -> 0
 */
int check_case_inicializa_matriz(game_matrix_t config_matrix, game_matrix_t output_matrix);

/**
 * @brief Automatiza los tests de los mapas para la función 1B
 * @returns test_case_successful -> 1; else -> 0
 */
int check_case_recombina_matriz(game_matrix_t base, game_matrix_t recombined);

int main(void)
{
	unsigned char level = 0;		// nivel del juego (nivel inicial = 0)
    const unsigned TOTAL_TESTS_1A_1B = 15;
    unsigned correct_cases_1A = 0, wrong_cases_1A = 0;
    unsigned correct_cases_1B = 0, wrong_cases_1B = 0;

    seed32 = time(NULL);		// fija semilla de números aleatorios

    consoleDemoInit();
    printf("Ejecutando tests ...");
    

    // ##################### test 1A #####################
    game_matrix_t initialized_matrix;

    for (unsigned n_test = 0; n_test < TOTAL_TESTS_1A_1B; n_test++) {

        inicializa_matriz(matrix, n_test);

        if (check_case_inicializa_matriz(mapas[n_test], matrix)) {
            correct_cases_1A++;
        }
        else {
            wrong_cases_1A++;
        }
    }

    retardo(1);
    printf("\n1A terminado");

    // ##################### test 1B #####################
    game_matrix_t recombined_matrix;

    for (int lev = 0; lev < TOTAL_TESTS_1A_1B; lev++) {

        inicializa_matriz(initialized_matrix, lev);
        copia_matriz(recombined_matrix, initialized_matrix);
        recombina_elementos(recombined_matrix);

        if (check_case_recombina_matriz(initialized_matrix, recombined_matrix) == 1) {
            correct_cases_1B++;
        }
        else {
            wrong_cases_1B++;
        }
    }

    retardo(1);
    printf("\n1B terminado");
    printf("\nResultados:");

    retardo(1);
    printf("\n1A -> total: %u, correct: %u", TOTAL_TESTS_1A_1B, correct_cases_1A);

    retardo(1);
    printf("\n1B -> total: %u, correct: %u", TOTAL_TESTS_1A_1B, correct_cases_1B);
    printf("\nPulsa A para continuar");

    do
    {	
        swiWaitForVBlank();
        scanKeys();					
    } while (!(keysHeld() & KEY_A));

    // ##################### test 1G #####################

    consoleDemoInit();
	printf("candyNDS (test manual 1G)\n");

    level = 16; // mapa de inicio para los tests de la rutina 1G
	printf("\x1b[38m\x1b[1;0H  nivel: %d", level);

    unsigned char inicializar_matriz = 1;

	do							// bucle principal de pruebas
	{
		if (inicializar_matriz)
			inicializa_matriz(matrix, level);
			
		if (level == 31) {
			copia_matriz(matrix, mapas[level]);
		}

        // debido a la recombinacion, si permitimos que se empieze de nuevo
        // desde el inicio del do-while, se inicializaria de nuevo la matriz y no se apreciaria la recombinacion

        printf("\x1b[38m\x1b[2;0H hay_cmb: %d", hay_combinacion(matrix) == (unsigned char)1 ? (int)1 : (int)0);

		escribe_matriz_testing(matrix);
		retardo(3);
		printf("\x1b[39m\x1b[3;8H (pulse A o B)");
		do
		{	swiWaitForVBlank();
			scanKeys();					// esperar pulsación tecla 'A' o 'B'
		} while (!(keysHeld() & (KEY_A | KEY_B)));
		printf("\x1b[3;8H              ");
		retardo(3);
		if (keysHeld() & KEY_A)			// si pulsa 'A',
		{								// pasa a siguiente nivel
			level++;
            if (level >= 31)
                level = 16;
			printf("\x1b[38m\x1b[1;8H %02d", level);
			inicializar_matriz = 1;
		}

		if (keysHeld() & KEY_B)			// si pulsa 'B',
		{								// pasa a anterior nivel
			level--;
            if (level <= 15)
                level = 16;
			printf("\x1b[38m\x1b[1;8H %02d", level);
			inicializar_matriz = 1;
		}

	} while (1);
	return(0);
}

int check_case_recombina_matriz(game_matrix_t base, game_matrix_t recombined) {
    char count_each_type_base[23];
    char count_each_type_recombined[23];

    // init count_each_type
    for (int i = 0; i < 23; i++) {
        count_each_type_base[i] = 0;
        count_each_type_recombined[i] = 0;
    }
        
    for (int y = 0; y < ROWS; y++) {
        for (int x = 0; x < COLUMNS; x++) {
            char base_element = base[y][x];
            char recombined_element = recombined[y][x];


            // si (BLOQUE_SOLIDO || HUECO || GELATINA_SIMPLE || GELATINA_DOBLE)
            if (base_element == BLOQUE_SOLIDO || base_element == HUECO || base_element == GELATINA_SIMPLE || base_element == GELATINA_DOBLE) {
                (count_each_type_base[(int)base_element])++;
                (count_each_type_recombined[(int)recombined_element])++;

                if (base_element != recombined_element) {
                    return 0;
                }
            }
            else {

                if ((base_element & 0b11000) != (recombined_element & 0b11000)) // la gelatina no se mueve
                {
                    return 0;
                }

                (count_each_type_base[(int)(base_element & ~0b11000)])++;
                (count_each_type_recombined[(int)(recombined_element & ~0b11000)])++;

                if (y >= 2) {
                    unsigned char tmp = cuenta_repeticiones(recombined, y, x, NORTE);
                    if (tmp >= 3) {
                        return 0;
                    }
                }
                if (x >= 2) {
                    unsigned char tmp = cuenta_repeticiones(recombined, y, x, OESTE);
                    if (tmp >= 3) {
                        return 0;
                    }
                }
            }
            
        }
    }

    for (int i = 0; i < 23; i++) {
        if (count_each_type_base[i] != count_each_type_recombined[i]) {
            return 0;
        }
    }

    return 1;
}

int check_case_inicializa_matriz(game_matrix_t config_matrix, game_matrix_t output_matrix) {

    for (unsigned char row = 0; row < ROWS; row++) {
        for (unsigned char column = 0; column < COLUMNS; column++) {

            unsigned config_element = config_matrix[row][column];
            unsigned output_element = output_matrix[row][column];

            if (config_element == 0 || config_element == 8 || config_element == 16) {
                // variable object
                if (output_element < (1 + config_element) || output_element > (6 + config_element)) {
                    return 0;
                }
                else {
                    if (row >= 2 && (cuenta_repeticiones(output_matrix, row, column, 3) >= 3))
                        return 0;
                    
                    if (column >= 2 && (cuenta_repeticiones(output_matrix, row, column, 2) >= 3))
                        return 0;

                }
            }
            else {
                if (output_element != config_element) {
                    return 0;
                }
            }
            
        }
    }

    return 1;
}