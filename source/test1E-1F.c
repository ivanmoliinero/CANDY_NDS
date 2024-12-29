#include <nds.h>
#include <stdio.h>
#include <time.h>
#include "candy1_incl.h"

/* variables globales */
char matrix[ROWS][COLUMNS];		// matriz global de juego

/* ---------------------------------------------------------------- */
/* candy1_main.c : funci�n principal main() para test de tarea 1E 	*/
/* ---------------------------------------------------------------- */
#define NUMTESTS_E 32
// Estructura de organizaci�n de tests cambiada para poder a�adir comentarios sobre el objetivo de cada test (para mejor an�lisis).
typedef struct 
{
	short nmap; 										// N�mero del mapa a cargar para el test.
	short posX;											// Posici�n X del tablero a acceder (columna).
	short posY;											// Posici�n Y del tablero a acceder (fila).
	short cori;											// Orientaci�n para realizar la b�squeda.
	short resp;											// Respuesta esperada del test.
} testing_struct;

/* 
 * Para testear estas rutinas de la pr�ctica, se pretende emparejar todos los tipos posibles de elementos afectados con todas las direcciones, para comprobar que realiza correctamente
 * los filtros de m�scara necesarios y todas las comprobaciones de contabilizaci�n. Tambi�n se debe testear el tipo de final, si se devuelve m�s de un elemento, y si se cuentan elementos
 * iguales con misma gelatina (descritos como "diferentes" en los tests). Cada una de estas variables tiene dos valores, los cuales deben aparecer por lo menos una vez en todos los tests
 * en los tests de cada direcci�n (no hace falta combinar todos con todos, puesto que se estar�an probando las mismas funcionalidades de m�s y el n�mero de tests se puede llegar a disparar
 */
testing_struct tests[] =								/* ELEMENTO AFECTADO --------- DIRECCI�N ----- TIPO DE FINAL --------- OUT OF BOUNDS ------- RETURN > 1? ------ CONTADOS DIFERENTES? */
{
	{3, 4, 6, 3, 7},									// Sobre gelatina vac�a,	   hacia el norte, final por out of bounds (col < 0)		   (m�s de un elemento).				
	{4, 0, 2, 0, 1},									// Sobre gelatina simple, 	   hacia el este,  final por no repetici�n.
	{4, 0, 2, 1, 2},									// Sobre gelatina simple, 	   hacia el sur,   final por no repetici�n  				   (m�s de un elemento).
	{4, 0, 2, 2, 1},									// Sobre gelatina simple, 	   hacia el oeste, final por out of bounds (col < 0).
	{4, 0, 2, 3, 1},									// Sobre gelatina simple, 	   hacia el norte, final por no repetici�n.
	{4, 4, 4, 0, 2},									// Sobre elemento b�sico, 	   hacia el este,  final por no repetici�n 					   (m�s de un elemento).
	{4, 4, 4, 1, 1},									// Sobre elemento b�sico, 	   hacia el sur,   final por no repetici�n.
	{4, 4, 4, 2, 1},									// Sobre elemento b�sico,      hacia el oeste, final por no repetici�n.
	{4, 0, 4, 1, 1},									// Sobre gelatina doble,  	   hacia el sur,   final por no repetici�n
	{4, 5, 3, 3, 1},									// Sobre gelatina doble,	   hacia el norte, final por no repetici�n.
	{5, 0, 0, 0, 3},									// Sobre elemento b�sico,      hacia el este,  final por no repetici�n 					   (m�s de un elemento).
	{5, 0, 0, 3, 1},									// Sobre elemento b�sico, 	   hacia el norte, final por out of bounds (fila < 0).
	{5, 5, 0, 0, 3},									// Sobre elemento b�sico, 	   hacia el este,  final por no repetici�n 					   (m�s de un elemento).
	{5, 4, 4, 0, 5},									// Sobre elemento b�sico, 	   hacia el este,  final por out of bounds (col = COLUMNS)     (m�s de un elemento).
	{6, 1, 3, 1, 2},									// Sobre elemento b�sico, 	   hacia el sur,   final por no repetici�n 					   (m�s de un elemento).
	{6, 1, 3, 3, 4},									// Sobre elemento b�sico, 	   hacia el norte, final por out of bounds (fila < 0).
	{6, 2, 6, 1, 3},									// Sobre hueco, 		  	   hacia el sur,   final por out of bounds (fila = ROWS)	   (m�s de un elemento).
	{6, 1, 8, 3, 4},									// Sobre hueco,     		   hacia el norte, final por no repetici�n					   (m�s de un elemento)  (elementos diferentes).													
	{7, 6, 0, 1, 7},									// Sobre bloque s�lido,   	   hacia el sur,   final por no repetici�n 					   (m�s de un elemento)	 (elementos diferentes).
	{7, 0, 8, 0, 8},									// Sobre gelatina vac�a,       hacia el este,  final por no repetici�n					   (m�s de un elemento)  (elementos diferentes).
	{7, 6, 6, 3, 7},									// Sobre bloque s�lido, 	   hacia el norte, final por out of bounds (fila < 0)   	   (m�s de un elemento)  (elementos diferentes).
	{7, 7, 8, 3, 8},									// Sobre casilla vac�a, 	   hacia el norte, final por no repetici�n 					   (m�s de un elemento).
	{7, 7, 8, 2, 8},									// Sobre casilla vac�a,		   hacia el oeste, final por out of bounds (col < 0)		   (m�s de un elemento)  (elementos diferentes).
	{8, 1, 5, 0, 2},									// Sobre elemento b�sico, 	   hacia el este,  final por no repetici�n 					   (m�s de un elemento)  (elementos diferentes).
	{8, 0, 8, 1, 1},									// Sobre elemento b�sico, 	   hacia el sur,   final por out of bounds (fila = ROWS)	
	{8, 0, 0, 0, 9},									// Sobre hueco, 		       hacia el este,  final por out of bounds (fila = ROWS)	   (m�s de un elemento).
	{8, 5, 3, 0, 4},									// Sobre bloque s�lido,   	   hacia el este,  final por out of bounds (col = COLUMNS)	   (m�s de un elemento)	 (elementos diferentes).
	{8, 2, 0, 2, 3},									// Sobre hueco, 		  	   hacia el oeste, final por out of bounds (col < 0)     	   (m�s de un elemento)
	{8, 1, 8, 2, 2},									// Sobre bloque s�lido,        hacia el oeste, final por out of bounds (col < 0)   		   (m�s de un elemento).
	{9, 0, 0, 0, 9},									// Sobre gelatina doble,  	   hacia el este,  final por out of bounds (fila = ROWS) 	   (m�s de un elemento)  (elementos diferentes).
	{9, 4, 3, 2, 3},									// Sobre gelatina doble,  	   hacia el oeste, final por no repetici�n					   (m�s de un elemento)  (elementos diferentes).
	{9, 3, 8, 1, 1}										// Sobre gelatina doble vac�a, hacia el sur,   final por out of bounds (fila = ROWS).													
};

#define NUMTESTS_F 9
/* La generaci�n de elementos aleatorios, as� como la correcta bajada de elementos (manteniendo las gelatinas) se prueban en cada test,
 * no hace falta realizar tests espec�ficos para dichas operaciones.
 */
short testing_maps[] = {
	4, 								// Ca�da de elementos con gelatinas verticales y horizontales con huecos y bloques s�lidos.
	10, 							// Ca�da de elementos simples verticales y horizontales.
	27,								// Ca�da de elementos con huecos para que los elementos los sobrepasen.		
	28,								// Falsa ca�da de elementos en vertical con bloques s�lidos.
	29,								// Diferentes bloques s�lidos y huecos para testear su comportamiento correcto.
	30,								// Ca�da de elementos con bloques s�lidos arriba que imposibilitan la generaci�n de nuevos bloques.
	31,								// Testeo de cuando se debe realizar la ca�da lateral.
	32,								// Testeo de ca�das laterales con bloques s�lidos y huecos con elementos encima de estos).
	33								// Testeo de ca�das laterales consecutivas (simulando una especie de tobog�n).
};

// int main(void)
// {
// 	unsigned char level;			// nivel del juego
// 	unsigned char ntest = 0;		// n�mero de test
// 	unsigned char result;			// resultado de cuenta_repeticiones()
// 	unsigned char continua = 0;		// booleano para controlar la continuidad a las pruebas de 1F.

// 	consoleDemoInit();			// inicializaci�n de pantalla de texto
// 	printf("candyNDS (prueba tarea 1E)\n");
// 	level = tests[0].nmap;
// 	printf("\x1b[38m\x1b[1;0H  nivel: %d", level);
// 	copia_matriz(matrix, mapas_test[level]);
// 	escribe_matriz_testing(matrix);
// 	do							// bucle principal de pruebas
// 	{
// 		printf("\x1b[39m\x1b[2;0H test %d: posXY (%d, %d), c.ori %d",
// 									ntest, tests[ntest].posX, tests[ntest].posY, tests[ntest].cori);
// 		printf("\x1b[39m\x1b[3;0H resultado esperado: %d", tests[ntest].resp);
		
// 		result = cuenta_repeticiones(matrix, tests[ntest].posY, tests[ntest].posX, tests[ntest].cori);
		
// 		printf("\x1b[39m\x1b[4;0H resultado obtenido: %d", result);
// 		retardo(3);
// 		printf("\x1b[38m\x1b[5;18H (pulse A/B/X)");
// 		do
// 		{	swiWaitForVBlank();
// 			scanKeys();					// esperar pulsaci�n tecla 'A' o 'B' o 'X'
// 		} while (!(keysHeld() & (KEY_A | KEY_B | KEY_X)));
// 		printf("\x1b[2;0H                               ");
// 		printf("\x1b[3;0H                               ");
// 		printf("\x1b[4;0H                               ");
// 		printf("\x1b[38m\x1b[5;19H             ");
// 		retardo(3);
// 		if (keysHeld() & KEY_A)		// si pulsa 'A',
// 		{
// 			ntest++;				// siguiente test
// 			if ((ntest < NUMTESTS_E) && (tests[ntest].nmap != level))
// 			{				// si n�mero de mapa del siguiente test diferente
// 				level = tests[ntest].nmap;		// del n�mero de mapa actual,
// 				printf("\x1b[38m\x1b[1;8H %d", level); // cambiar el mapa actual
// 				copia_matriz(matrix, mapas_test[level]);
// 				escribe_matriz_testing(matrix);
// 			}
// 		}
// 		else if(keysHeld() & KEY_B) // si pulsa 'B'
// 		{
// 			if(ntest > 0) ntest--;  // test anterior (si no es el primero).
// 			if (tests[ntest].nmap != level) // En este caso no hace falta comprobar si el n�mero de tests es el �ltimo.
// 			{				// si n�mero de mapa del anterior test diferente
// 				level = tests[ntest].nmap;		// del n�mero de mapa actual,
// 				printf("\x1b[38m\x1b[1;8H %d", level); // cambiar el mapa actual
// 				copia_matriz(matrix, mapas_test[level]);
// 				escribe_matriz_testing(matrix);
// 			}
// 		}
// 		else if (keysHeld() & KEY_X) // si pulsa 'X'
// 			continua = 1;
			
// 	} while (ntest < NUMTESTS_E && !continua);		// bucle de pruebas
	
// 	consoleDemoInit();			// reinicializaci�n de pantalla de texto
// 	printf("candyNDS (prueba tarea 1F)\n");
// 	ntest = 0; 					// reinicializaci�n del n�mero de tests.
// 	level = testing_maps[ntest];			
// 	printf("\x1b[38m\x1b[1;0H  nivel: %d", level);
// 	copia_matriz(matrix, mapas_test[level]);
// 	escribe_matriz_testing(matrix);
// 	do
// 	{
// 		printf("\x1b[38m\x1b[3;15H A: Siguiente");
// 		printf("\x1b[38m\x1b[4;15H B: Ejecutar");

// 		do
// 		{	swiWaitForVBlank();
// 			scanKeys();					// esperar pulsaci�n tecla 'A' o 'B'
// 		} while (!(keysHeld() & (KEY_A | KEY_B)));
		
// 		if (keysHeld() & KEY_B) 			// si se pulsa B
// 		{								// se ejecuta el test.
// 			printf("\x1b[38m\x1b[3;15H             ");
// 			printf("\x1b[38m\x1b[4;15H            "); // Se borran los mensajes.
// 			do
// 			{
// 				retardo(10); 	// retardo para ver las bajadas correctamente. La ca�da es algo m�s lenta a comparaci�n a la velocidad del
// 								// programa final.
// 				continua = baja_elementos(matrix);
// 				if (continua) escribe_matriz_testing(matrix); // si se ha producido caida, reescribir matriz.
// 			} while(continua); // se continua mientras haya habido movimiento (simulaci�n del estado de grafos propuesto en el main).
			
// 			printf("\x1b[38m\x1b[5;19H (pulse A/B)");
// 			do
// 			{	swiWaitForVBlank();
// 				scanKeys();					// esperar pulsaci�n tecla 'A' o 'B'
// 			} while (!(keysHeld() & (KEY_A | KEY_B)));
			
// 			printf("\x1b[2;0H                               ");
// 			printf("\x1b[3;0H                               ");
// 			printf("\x1b[4;0H                               ");
// 			if (keysHeld() & KEY_A) 		// si se pulsa 'A'
// 			{
// 				ntest++;					// avanzar al siguiente test.
// 				if ((ntest < NUMTESTS_F))
// 				{
// 					level = testing_maps[ntest];		// del n�mero de mapa actual,
// 					printf("\x1b[38m\x1b[1;8H %d", level); // cambiar el mapa actual
// 					copia_matriz(matrix, mapas_test[level]);
// 					escribe_matriz_testing(matrix);
// 					retardo(2);							// Se necesita este retardo para no detectar m�s de una pulsaci�n.
// 				}
// 			}
// 			else if (keysHeld() & KEY_B)	// si se pulsa 'B'
// 			{
// 				// reiniciar test actual.
// 				copia_matriz(matrix, mapas_test[level]);
// 				escribe_matriz_testing(matrix);
// 			}
// 			printf("\x1b[38m\x1b[5;19H            ");
// 		}
// 		else if (keysHeld() & KEY_A)// si se ha pulsado la tecla 'A'
// 		{
// 			ntest++;					// avanzar al siguiente test.
// 			if ((ntest < NUMTESTS_F))
// 			{
// 				level = testing_maps[ntest];		// del n�mero de mapa actual,
// 				printf("\x1b[38m\x1b[1;8H %d", level); // cambiar el mapa actual
// 				copia_matriz(matrix, mapas_test[level]);
// 				escribe_matriz_testing(matrix);
// 			}
// 			retardo(2);					// si no se a�ade esta sincronizaci�n, se detectan varias As pulsadas.
// 		}		
// 	} while(ntest < NUMTESTS_F);
// 	printf("\x1b[38m\x1b[5;19H (fin tests)");
// 	do { swiWaitForVBlank(); } while(1);	// bucle infinito
// 	return(0);
// }