#include <nds.h>
#include <stdio.h>
#include <time.h>
#include "candy1_incl.h"

#define NUM_TESTS 16

char matrix[ROWS][COLUMNS];		// matriz global de juego
unsigned char pos_sug[6];		// posiciones de una sugerencia de combinación
unsigned int seed32;			// semilla de números aleatorios

/* Para diseñar estos tests se ha seguido la estructura de los diferentes casos presentada en el documento
 * de la práctica, de manera que los números presentados siguen el formato [c.p.i, c.ori.].
 * Se ha decidido implementar una combinación por mapa para poder realizar una comprobación más rápida de los tests
 * (comparación del vector de posiciones sugeridas resultado con el esperado introducido por el programador).
 * ATENCIÓN: NO SE TESTEA LA NO EXISTENCIA DE UNA COMBINACIÓN: De ser así, la rutina entrarà en un bucle infinito.
 */
typedef struct 
{
	short n_map;					// Número de mapa a testear.
	unsigned char pre_pos_sug[6];	// Coordenadas de la posición sugerida (x1, y1, x2, y2, x3, y3), según esta programado en genera_posiciones.
} test_struct;
test_struct testing_blocks[] = 
{
	{11, {1, 0, 0, 1, 0, 2}},   		// Combinación [0, 1] al principio de la matriz y el hecho de ignorar las posiciones vacías.   
	{12, {5, 6, 3, 6, 2, 6}},			// Combinación [0, 2] con todo lleno de elementos que no forman combinación y gelatinas simples y dobles.
	{13, {7, 5, 6, 4, 6, 3}},			// Combinación [0, 3] con todo lleno de gelatinas simples vacías y con una falsa combinación con gelatina vacía.
	{14, {7, 4, 6, 3, 6, 5}},			// Combinación [0, 5] con todo lleno de gelatinas simples vacías y con una falsa combinación con un elemento vacío.
	{15, {4, 4, 6, 4, 7, 4}},			// Combinación [1, 0] con todo lleno de gelatinas simples vacía.
	{16, {3, 3, 4, 4, 4, 5}},			// Combinación [1, 1] con diferentes tipos de gelatina en la combinación.
	{17, {3, 7, 4, 6, 4, 5}},			// Combinación [1, 3] con una falsa combinación con una secuencia ya colocada.
	{18, {7, 7, 8, 6, 8, 8}},			// Combinación [1, 5] al final de la matriz.
	{19, {2, 5, 3, 4, 4, 4}},			// Combinación [2, 0] con falsa combinación del mismo tipo no permitida por un bloque sólido.
	{20, {7, 4, 6, 3, 5, 3}},			// Combinación [2, 2] con falsa combinación del mismo tipo no permitida por un bloque sólido.
	{21, {5, 7, 5, 5, 5, 4}},			// Combinación [2, 3] con elementos con gelatinas diversas (probar que no se modifica la matriz final).
	{22, {4, 6, 3, 5, 5, 5}},			// Combinación [2, 4] con una falsa combinación que es una sugerencia que recorre los límites de la matriz.
	{23, {0, 7, 1, 8, 2, 8}},			// Combinación [3, 0] en esquina inferior izquierda.
	{24, {8, 0, 8, 2, 8, 3}},			// Combinación [3, 1] en esquina superior derecha.
	{25, {2, 0, 1, 1, 0, 1}},			// Combinación [3, 2] con matriz llena de gelatinas dobles vacías.
	{26, {4, 3, 3, 4, 5, 4}}			// Combinación [3, 4] con matriz llena de posiciones vacías sin gelatina (elementos vacíos).
};

/* ---------------------------------------------------------------- */
/* candy1_main.c : función principal main() para test de tarea 1H 	*/
/* ---------------------------------------------------------------- */
//int main()
//{
//	unsigned char num_test = 0;								// variable para controlar el número de test actual.
//	unsigned char level = testing_blocks[num_test].n_map;	// mapa del test inicial.
//	unsigned char posiciones_correctas;						// variable para controlar que las posiciones generadas son las esperadas.
//	unsigned char i;										// variable para recorrer los vectores de posiciones sugeridas (resultante y esperado)
//	
//	consoleDemoInit();			// inicialización de pantalla de texto
//	printf("candyNDS (prueba tarea 1H)\n");
//	printf("\x1b[38m\x1b[1;0H  nivel: %d", level);
//	copia_matriz(matrix, mapas[level]);	// sustituye a inicializa_matriz(), utilizado para evitar la generación indeseada de aleatorios.
//	escribe_matriz_testing(matrix);
//
//	do							// bucle principal de pruebas
//	{
//		sugiere_combinacion(matrix, pos_sug); 		// genera las posiciones sugeridas.
//		i = 0;
//		do											// la primera comprobación siempre se realiza.
//		{
//			posiciones_correctas = pos_sug[i] == testing_blocks[num_test].pre_pos_sug[i];
//			if(posiciones_correctas) i++;			// si las posiciones son iguales, continuar con la búsqueda.
//		} while (posiciones_correctas && i < 6);
//		if (posiciones_correctas)
//			printf("\x1b[38m\x1b[2;0H  prueba superada con exito");
//		else
//			printf("\x1b[38m\x1b[2;0H  prueba NO superada");
//			
//		printf("\x1b[39m\x1b[3;18H (pulse A/B/X)");
//		do
//		{	swiWaitForVBlank();
//			scanKeys();					// esperar pulsación tecla 'A' o 'B' o 'X'
//		} while (!(keysHeld() & (KEY_A | KEY_B | KEY_X)));
//		if (keysHeld() & KEY_A)			// si se pulsa la tecla 'A' ...
//		{
//			num_test++;					// ... siguiente test (si lo hay)
//			if (num_test < NUM_TESTS)
//			{
//				level = testing_blocks[num_test].n_map;
//				printf("\x1b[38m\x1b[1;8H %d", level); // cambiar el mapa actual
//				copia_matriz(matrix, mapas[level]);	// sustituye a inicializa_matriz(), utilizado para evitar la generación indeseada de aleatorios.
//				escribe_matriz_testing(matrix);
//			}
//		}
//		else if (keysHeld() & KEY_B)  		// si se pulsa la tecla 'B' ...
//		{
//			if (num_test > 0) num_test--;	// ... y el test actual no era el primero, retroceder un test.
//			level = testing_blocks[num_test].n_map;
//			printf("\x1b[38m\x1b[1;8H %d", level); // cambiar el mapa actual
//			copia_matriz(matrix, mapas[level]);	// sustituye a inicializa_matriz(), utilizado para evitar la generación indeseada de aleatorios.
//			escribe_matriz_testing(matrix);
//		}
//		else if (keysHeld() & KEY_X) 		// si se pulsa la tecla 'X' ...
//		{									// ... mantener número de test y actualizar la matriz en pantalla.
//			copia_matriz(matrix, mapas[level]);	// sustituye a inicializa_matriz(), utilizado para evitar la generación indeseada de aleatorios.
//			escribe_matriz_testing(matrix);
//		}
//		printf("\x1b[3;0H                                ");
//		printf("\x1b[38m\x1b[2;0H                           ");
//		retardo(3);
//	} while (num_test < NUM_TESTS);
//	printf("\x1b[38m\x1b[5;19H (fin tests)");
//	do { swiWaitForVBlank(); } while(1);	// bucle infinito
//	return 0;
//}