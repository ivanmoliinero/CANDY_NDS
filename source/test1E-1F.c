#include <nds.h>
#include <stdio.h>
#include <time.h>
#include "candy1_incl.h"

/* variables globales */
char matrix[ROWS][COLUMNS];		// matriz global de juego

/* ---------------------------------------------------------------- */
/* candy1_main.c : función principal main() para test de tarea 1E 	*/
/* ---------------------------------------------------------------- */
#define NUMTESTS_E 32
// Estructura de organización de tests cambiada para poder añadir comentarios sobre el objetivo de cada test (para mejor análisis).
typedef struct 
{
	short nmap; 										// Número del mapa a cargar para el test.
	short posX;											// Posición X del tablero a acceder (columna).
	short posY;											// Posición Y del tablero a acceder (fila).
	short cori;											// Orientación para realizar la búsqueda.
	short resp;											// Respuesta esperada del test.
} testing_struct;

/* 
 * Para testear estas rutinas de la pràctica, se pretende emparejar todos los tipos posibles de elementos afectados con todas las direcciones, para comprobar que realiza correctamente
 * los filtros de máscara necesarios y todas las comprobaciones de contabilización. También se debe testear el tipo de final, si se devuelve más de un elemento, y si se cuentan elementos
 * iguales con misma gelatina (descritos como "diferentes" en los tests). Cada una de estas variables tiene dos valores, los cuales deben aparecer por lo menos una vez en todos los tests
 * en los tests de cada dirección (no hace falta combinar todos con todos, puesto que se estarían probando las mismas funcionalidades de más y el número de tests se puede llegar a disparar
 */
testing_struct tests[] =								/* ELEMENTO AFECTADO --------- DIRECCIÓN ----- TIPO DE FINAL --------- OUT OF BOUNDS ------- RETURN > 1? ------ CONTADOS DIFERENTES? */
{
	{4, 0, 2, 0, 1},									// Sobre gelatina simple, 	   hacia el este,  final por no repetición.
	{4, 0, 2, 1, 2},									// Sobre gelatina simple, 	   hacia el sur,   final por no repetición  				   (más de un elemento).
	{4, 0, 2, 2, 1},									// Sobre gelatina simple, 	   hacia el oeste, final por out of bounds (col < 0).
	{4, 0, 2, 3, 1},									// Sobre gelatina simple, 	   hacia el norte, final por no repetición.
	{4, 4, 4, 0, 2},									// Sobre elemento básico, 	   hacia el este,  final por no repetición 					   (más de un elemento).
	{4, 4, 4, 1, 1},									// Sobre elemento básico, 	   hacia el sur,   final por no repetición.
	{4, 4, 4, 2, 1},									// Sobre elemento básico,      hacia el oeste, final por no repetición.
	{4, 0, 4, 1, 1},									// Sobre gelatina doble,  	   hacia el sur,   final por no repetición
	{4, 5, 3, 3, 1},									// Sobre gelatina doble,	   hacia el norte, final por no repetición.
	{5, 0, 0, 0, 3},									// Sobre elemento básico,      hacia el este,  final por no repetición 					   (más de un elemento).
	{5, 0, 0, 3, 1},									// Sobre elemento básico, 	   hacia el norte, final por out of bounds (fila < 0).
	{5, 5, 0, 0, 3},									// Sobre elemento básico, 	   hacia el este,  final por no repetición 					   (más de un elemento).
	{5, 4, 4, 0, 5},									// Sobre elemento básico, 	   hacia el este,  final por out of bounds (col = COLUMNS)     (más de un elemento).
	{6, 1, 3, 1, 2},									// Sobre elemento básico, 	   hacia el sur,   final por no repetición 					   (más de un elemento).
	{6, 1, 3, 3, 4},									// Sobre elemento básico, 	   hacia el norte, final por out of bounds (fila < 0).
	{6, 2, 6, 1, 3},									// Sobre hueco, 		  	   hacia el sur,   final por out of bounds (fila = ROWS)	   (más de un elemento).
	{7, 6, 0, 1, 7},									// Sobre bloque sólido,   	   hacia el sur,   final por no repetición 					   (más de un elemento)	 (elementos diferentes).
	{7, 0, 8, 0, 8},									// Sobre gelatina vacía,       hacia el este,  final por no repetición					   (más de un elemento)  (elementos diferentes).
	{7, 6, 6, 3, 7},									// Sobre bloque sólido, 	   hacia el norte, final por out of bounds (fila < 0)   	   (más de un elemento)  (elementos diferentes).
	{7, 7, 8, 3, 8},									// Sobre casilla vacía, 	   hacia el norte, final por no repetición 					   (más de un elemento).
	{7, 7, 8, 2, 8},									// Sobre casilla vacía,		   hacia el oeste, final por out of bounds (col < 0)		   (más de un elemento)  (elementos diferentes).
	{8, 1, 5, 0, 2},									// Sobre elemento básico, 	   hacia el este,  final por no repetición 					   (más de un elemento)  (elementos diferentes).
	{8, 0, 8, 1, 1},									// Sobre elemento básico, 	   hacia el sur,   final por out of bounds (fila = ROWS)	
	{8, 0, 0, 0, 9},									// Sobre hueco, 		       hacia el este,  final por out of bounds (fila = ROWS)	   (más de un elemento).
	{8, 5, 3, 0, 4},									// Sobre bloque sólido,   	   hacia el este,  final por out of bounds (col = COLUMNS)	   (más de un elemento)	 (elementos diferentes).
	{8, 2, 0, 2, 3},									// Sobre hueco, 		  	   hacia el oeste, final por out of bounds (col < 0)     	   (más de un elemento)
	{8, 1, 8, 2, 2},									// Sobre bloque sólido,        hacia el oeste, final por out of bounds (col < 0)   		   (más de un elemento).
	{9, 0, 0, 0, 9},									// Sobre gelatina doble,  	   hacia el este,  final por out of bounds (fila = ROWS) 	   (más de un elemento)  (elementos diferentes).
	{9, 4, 3, 2, 3},									// Sobre gelatina doble,  	   hacia el oeste, final por no repetición					   (más de un elemento)  (elementos diferentes).
	{9, 3, 8, 1, 1},									// Sobre gelatina doble vacía, hacia el sur,   final por out of bounds (fila = ROWS).													
	{11, 0, 8, 3, 9},									// Sobre gelatina vacía,	   hacia el norte, final por out of bounds (col < 0)		   (más de un elemento)  (elementos diferentes).				
	{11, 3, 5, 3, 3}									// Sobre hueco,     		   hacia el norte, final por no repetición					   (más de un elemento). 													
};

#define NUMTESTS_F 9
/* La generación de elementos aleatorios, así como la correcta bajada de elementos (manteniendo las gelatinas) se prueban en cada test,
 * no hace falta realizar tests específicos para dichas operaciones.
 */
short testing_maps[] = {
	4, 								// Caída de elementos con gelatinas verticales y horizontales con huecos y bloques sólidos.
	10, 							// Caída de elementos simples verticales y horizontales.
	27,								// Caída de elementos con huecos para que los elementos los sobrepasen.		
	28,								// Falsa caída de elementos en vertical con bloques sólidos.
	29,								// Diferentes bloques sólidos y huecos para testear su comportamiento correcto.
	30,								// Caída de elementos con bloques sólidos arriba que imposibilitan la generación de nuevos bloques.
	31,								// Testeo de cuando se debe realizar la caída lateral.
	32,								// Testeo de caídas laterales con bloques sólidos y huecos con elementos encima de estos).
	33								// Testeo de caídas laterales consecutivas (simulando una especie de tobogán).
};

//int main(void)
//{
//	unsigned char level;			// nivel del juego
//	unsigned char ntest = 0;		// número de test
//	unsigned char result;			// resultado de cuenta_repeticiones()
//	unsigned char continua = 0;		// booleano para controlar la continuidad a las pruebas de 1F.
//
//	consoleDemoInit();			// inicialización de pantalla de texto
//	printf("candyNDS (prueba tarea 1E)\n");
//	level = tests[0].nmap;
//	printf("\x1b[38m\x1b[1;0H  nivel: %d", level);
//	copia_matriz(matrix, mapas[level]);
//	escribe_matriz_testing(matrix);
//	do							// bucle principal de pruebas
//	{
//		printf("\x1b[39m\x1b[2;0H test %d: posXY (%d, %d), c.ori %d",
//									ntest, tests[ntest].posX, tests[ntest].posY, tests[ntest].cori);
//		printf("\x1b[39m\x1b[3;0H resultado esperado: %d", tests[ntest].resp);
//		
//		result = cuenta_repeticiones(matrix, tests[ntest].posY, tests[ntest].posX, tests[ntest].cori);
//		
//		printf("\x1b[39m\x1b[4;0H resultado obtenido: %d", result);
//		retardo(3);
//		printf("\x1b[38m\x1b[5;18H (pulse A/B/X)");
//		do
//		{	swiWaitForVBlank();
//			scanKeys();					// esperar pulsación tecla 'A' o 'B' o 'X'
//		} while (!(keysHeld() & (KEY_A | KEY_B | KEY_X)));
//		printf("\x1b[2;0H                               ");
//		printf("\x1b[3;0H                               ");
//		printf("\x1b[4;0H                               ");
//		printf("\x1b[38m\x1b[5;19H            ");
//		retardo(3);
//		if (keysHeld() & KEY_A)		// si pulsa 'A',
//		{
//			ntest++;				// siguiente test
//			if ((ntest < NUMTESTS_E) && (tests[ntest].nmap != level))
//			{				// si número de mapa del siguiente test diferente
//				level = tests[ntest].nmap;		// del número de mapa actual,
//				printf("\x1b[38m\x1b[1;8H %d", level); // cambiar el mapa actual
//				copia_matriz(matrix, mapas[level]);
//				escribe_matriz_testing(matrix);
//			}
//		}
//		else if(keysHeld() & KEY_B) // si pulsa 'B'
//		{
//			if(ntest > 0) ntest--;  // test anterior (si no es el primero).
//			if (tests[ntest].nmap != level) // En este caso no hace falta comprobar si el número de tests es el último.
//			{				// si número de mapa del anterior test diferente
//				level = tests[ntest].nmap;		// del número de mapa actual,
//				printf("\x1b[38m\x1b[1;8H %d", level); // cambiar el mapa actual
//				copia_matriz(matrix, mapas[level]);
//				escribe_matriz_testing(matrix);
//			}
//		}
//		else if (keysHeld() & KEY_X) // si pulsa 'X'
//			continua = 1;
//			
//	} while (ntest < NUMTESTS_E && !continua);		// bucle de pruebas
//	
//	consoleDemoInit();			// reinicialización de pantalla de texto
//	printf("candyNDS (prueba tarea 1F)\n");
//	ntest = 0; 					// reinicialización del número de tests.
//	level = testing_maps[ntest];			
//	printf("\x1b[38m\x1b[1;0H  nivel: %d", level);
//	copia_matriz(matrix, mapas[level]);
//	escribe_matriz_testing(matrix);
//	do
//	{
//		printf("\x1b[38m\x1b[3;15H A: Siguiente");
//		printf("\x1b[38m\x1b[4;15H B: Ejecutar");
//
//		do
//		{	swiWaitForVBlank();
//			scanKeys();					// esperar pulsación tecla 'A' o 'B'
//		} while (!(keysHeld() & (KEY_A | KEY_B)));
//		
//		if (keysHeld() & KEY_B) 			// si se pulsa B
//		{								// se ejecuta el test.
//			printf("\x1b[38m\x1b[3;15H             ");
//			printf("\x1b[38m\x1b[4;15H            "); // Se borran los mensajes.
//			do
//			{
//				retardo(10); 	// retardo para ver las bajadas correctamente. La caída es algo más lenta a comparación a la velocidad del
//								// programa final.
//				continua = baja_elementos(matrix);
//				if (continua) escribe_matriz_testing(matrix); // si se ha producido caida, reescribir matriz.
//			} while(continua); // se continua mientras haya habido movimiento (simulación del estado de grafos propuesto en el main).
//			
//			printf("\x1b[38m\x1b[5;19H (pulse A/B)");
//			do
//			{	swiWaitForVBlank();
//				scanKeys();					// esperar pulsación tecla 'A' o 'B'
//			} while (!(keysHeld() & (KEY_A | KEY_B)));
//			
//			printf("\x1b[2;0H                               ");
//			printf("\x1b[3;0H                               ");
//			printf("\x1b[4;0H                               ");
//			if (keysHeld() & KEY_A) 		// si se pulsa 'A'
//			{
//				ntest++;					// avanzar al siguiente test.
//				if ((ntest < NUMTESTS_F))
//				{
//					level = testing_maps[ntest];		// del número de mapa actual,
//					printf("\x1b[38m\x1b[1;8H %d", level); // cambiar el mapa actual
//					copia_matriz(matrix, mapas[level]);
//					escribe_matriz_testing(matrix);
//					retardo(2);							// Se necesita este retardo para no detectar más de una pulsación.
//				}
//			}
//			else if (keysHeld() & KEY_B)	// si se pulsa 'B'
//			{
//				// reiniciar test actual.
//				copia_matriz(matrix, mapas[level]);
//				escribe_matriz_testing(matrix);
//			}
//			printf("\x1b[38m\x1b[5;19H            ");
//		}
//		else if (keysHeld() & KEY_A)// si se ha pulsado la tecla 'A'
//		{
//			ntest++;					// avanzar al siguiente test.
//			if ((ntest < NUMTESTS_F))
//			{
//				level = testing_maps[ntest];		// del número de mapa actual,
//				printf("\x1b[38m\x1b[1;8H %d", level); // cambiar el mapa actual
//				copia_matriz(matrix, mapas[level]);
//				escribe_matriz_testing(matrix);
//			}
//			retardo(2);					// si no se añade esta sincronización, se detectan varias As pulsadas.
//		}		
//	} while(ntest < NUMTESTS_F);
//	printf("\x1b[38m\x1b[5;19H (fin tests)");
//	do { swiWaitForVBlank(); } while(1);	// bucle infinito
//	return(0);
//}