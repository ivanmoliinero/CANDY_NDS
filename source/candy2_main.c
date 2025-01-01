/*------------------------------------------------------------------------------

	$ candy2_main.c $

	Programa principal para la práctica de Computadores: candy-crash para NDS
	(2º curso de Grado de Ingeniería Informática - ETSE - URV)
	
	Analista-programador: santiago.romani@urv.cat
	Programador 1: xxx.xxx@estudiants.urv.cat
	Programador 2: eric.garcia@estudiants.urv.cat
	Programador 3: zzz.zzz@estudiants.urv.cat
	Programador 4: uuu.uuu@estudiants.urv.cat

------------------------------------------------------------------------------*/
#include <nds.h>
#include <stdio.h>
#include <time.h>
#include "candy2_incl.h"
#include "Sprites_sopo.h"


/* ATENCIÓN: cuando el programa se considere terminado, hay que comentar la
			 línea '#define TRUCOS' y volver a compilar, con el fin de generar
			 un fichero ejecutable libre del código de trucos.
*/
// #define TRUCOS		// si se define este símbolo se generará un ejectuable con
					// los trucos que permiten controlar el juego para testear
					// su funcionamiento, pulsando los siguientes botones:
					//	'B' 	 ->	pasa al siguiente nivel
					//	'START'	 ->	reinicia el nivel actual
					//	'<' 	 ->	pasa a modo backup, donde se puede ver
					//				el contenido del tablero y la información
					//				de juego (puntos, movimientos restantes,
					//				gelatinas) de momentos anteriores del juego,
					//				con los botones de flecha izquierda/derecha:
					//				 '<'	 ->	ver momento anterior
					//				 '>'	 ->	ver momento siguiente


/* variables globales */
char matrix[ROWS][COLUMNS];		// matriz global de juego
char mat_mar[ROWS][COLUMNS];	// matriz de marcas
unsigned char pos_sug[6];		// posiciones de una sugerencia de combinación

unsigned int seed32;			// semilla de números aleatorios


#ifdef TRUCOS

#define MAXBACKUP	36			// memoria para el 'backup' de la evolución del
char b_mat[MAXBACKUP][ROWS][COLUMNS];	// tablero más la información de juego
unsigned int b_info[MAXBACKUP];			// (puntos, movimientos, gelatinas)
unsigned short b_last, b_num;			// último índice y número de backups

#endif

/* actualiza_contadores(lev,p,m,g): actualiza los contadores que se indican con
	los parámetros correspondientes:
		lev:	nivel (test)
		p:	puntos
		m:	movimientos
		g:	gelatinas
*/
void actualiza_contadores(unsigned char lev, short p, unsigned char m,
											unsigned char g)
{
	printf("\x1b[38m\x1b[1;8H %d", lev);
	printf("\x1b[39m\x1b[2;8H %d  ", p);
	printf("\x1b[38m\x1b[1;28H %d ", m);
	printf("\x1b[37m\x1b[2;28H %d ", g);
}


/* inicializa_interrupciones(): configura las direcciones de las RSI y los bits
	de habilitación (enable) del controlador de interrupciones para que se
	puedan generar las interrupciones requeridas.*/ 
void inicializa_interrupciones()
{
	irqSet(IRQ_VBLANK, rsi_vblank);
	TIMER0_CR = 0x00;  					// inicialmente los timers no generan interrupciones
	irqSet(IRQ_TIMER0, rsi_timer0);		// cargar direcciones de las RSI
	irqEnable(IRQ_TIMER0);				// habilitar la IRQ correspondiente
	TIMER1_CR = 0x00;
	irqSet(IRQ_TIMER1, rsi_timer1);
	irqEnable(IRQ_TIMER1);
	TIMER2_CR = 0x00;
	irqSet(IRQ_TIMER2, rsi_timer2);
	irqEnable(IRQ_TIMER2);
	TIMER3_CR = 0x00;
	irqSet(IRQ_TIMER3, rsi_timer3);
	irqEnable(IRQ_TIMER3);
}

/* inicializa_nivel(mat,lev,*p,*m,*g): inicializa un nivel de juego a partir
	del parámetro lev (test), modificando la matriz y la información de juego
	(puntos, movimientos, gelatinas) que se pasan por referencia.
*/
void inicializa_nivel(char mat[][COLUMNS], unsigned char lev,
							short *p, unsigned char *m, unsigned char *g)
{
	inicializa_matriz(mat, lev);
	genera_sprites(mat);
	genera_mapa1(mat);
	genera_mapa2(mat);
	escribe_matriz(mat);
	*p = pun_obj[lev];
	*m = max_mov[lev];
	*g = cuenta_gelatinas(mat);
	actualiza_contadores(lev, *p, *m, *g);
	borra_puntuaciones();
	retardo(3);			// tiempo para ver matriz inicial
#ifdef TRUCOS
	b_last = MAXBACKUP-1; b_num = 0;
	guarda_backup(mat, *p, *m, *g);
#endif
}

/* procesa_botonY(): comprueba la pulsación del botón 'Y' y activa o desactiva
	el desplazamiento del fondo gráfico. */
void procesa_botonY()
{
	/* código extra para que funcionen las tareas 2H */
	
	// QUESTION: Se debe realizar otro scanKeys()?
	// Ya que esta función se invoca desde el main en teoria ya se han leido las últimas pulsacions con un retraso máximo de
	// 1/60 Hz^-1 = 16.6666 ms
	// QUESTION: Se debe añadir una variable global para añadir un control sobre los flancos ascendentes, de forma que solo se invierte el
	// estado en un flanco ascendente?
	if (keysHeld() & KEY_Y) {

		// el timer3 és el encargado de desplazar el fondo 3, si està activado, el fondo se estarà desplazando
		// invertimos el estado del timer3
		if (timer3_on) 		
			desactiva_timer3();	
		
		else
			activa_timer3();
	}

}

// tests (start) ++++++++++++++++++++++++++++++++
typedef struct {
	unsigned char tipo;
	unsigned char fila;
	unsigned char col;
	unsigned char prio;
} Ja_test_t;

Ja_test_t Ja_tests[] = 
{
	{0, 0, 0, 1},
	{1, 1, 0, 1},
	{2, 2, 0, 1},
	{3, 3, 0, 1},
	{4, 4, 0, 1},
	{5, 5, 0, 1},

	{0, 0, 1, 1},
	{1, 1, 1, 1},
	{2, 2, 1, 1},
	{3, 3, 1, 1},
	{4, 4, 1, 1},
	{5, 5, 1, 1},

	{0, 0, 2, 1},
	{1, 1, 2, 1},
	{2, 2, 2, 1},
	{3, 3, 2, 1},
	{4, 4, 2, 1},
	{5, 5, 2, 1},

	{0, 0, 3, 1},
	{1, 1, 3, 1},
	{2, 2, 3, 1},
	{3, 3, 3, 1},
	{4, 4, 3, 1},
	{5, 5, 3, 1},

	{0, 0, 4, 1},
	{1, 1, 4, 1},
	{2, 2, 4, 1},
	{3, 3, 4, 1},
	{4, 4, 4, 1},
	{5, 5, 4, 1},

	{0, 0, 5, 1},
	{1, 1, 5, 1},
	{2, 2, 5, 1},
	{3, 3, 5, 1},
	{4, 4, 5, 1},
	{5, 5, 5, 1},

	{0, 0, 6, 1},
	{1, 1, 6, 1},
	{2, 2, 6, 1},
	{3, 3, 6, 1},
	{4, 4, 6, 1},
	{5, 5, 6, 1},

	{0, 0, 7, 1},
	{1, 1, 7, 1},
	{2, 2, 7, 1},
	{3, 3, 7, 1},
	{4, 4, 7, 1},
	{5, 5, 7, 1},
	
};

void print_Ja_test(Ja_test_t* test) {
	printf("\n\ttipo: %d\n\tfila: %d\n\tcol: %d\n\tprio: %d", test->tipo, test->fila, test->col, test->prio);
}
// tests (end)   --------------------------------


/* Programa principal: control general del juego */
int main(void)
{
	unsigned char test = 0;		// nivel del juego (nivel inicial = 0)

	short points = 0;				// contador de puntos
	unsigned char moves = 0;		// número de movimientos restantes
	unsigned char gelees = 0;		// número de gelatinas restantes

	unsigned char initLevel = 1;

	seed32 = time(NULL);			// fija semilla inicial números aleatorios
	init_grafA();
	inicializa_interrupciones();

	consoleDemoInit();				// inicializa pantalla de texto
	printf("candyNDS - prog1 tests");
	printf("\x1b[38m\x1b[3;0Htests tarea Ia");

	do
	{
		swiWaitForVBlank();
		if (initLevel) {
			printf("\x1b[38m\x1b[4;0H  test: %02d", test);
			inicializa_nivel(matrix, test, &points, &moves, &gelees);

			initLevel = 0;
		}

		scanKeys();

		int keys = keysHeld();

		if (keys == KEY_A) {
			if (test < (MAXLEVEL - 1)) test++;
			else test = 0;
			initLevel = 1;
		}
		else if (keys == KEY_B) {
			if (test > 0) test--;
			else test = MAXLEVEL - 1;
			initLevel = 1;
		}
		else if (keys == KEY_X) {
			recombina_elementos(matrix);	
			escribe_matriz_testing(matrix);
			retardo(7);							// se debe esperar a que se acaben de posicionar los sprites después de recombinar
		}
		else if (keys == KEY_Y) {
			procesa_botonY();
		}
		else if (keys == KEY_START) {
			break;	// Saltar al test de crea_elemento
		}

	} while (true);

	initLevel = 1;
	test = 0;
	unsigned char totalTests = sizeof(Ja_tests) / sizeof(Ja_test_t);

	swiWaitForVBlank();
	printf("\x1b[38m\x1b[3;0H                 ");
	printf("\x1b[38m\x1b[3;0Htests tarea Ja");
	printf("\x1b[38m\x1b[4;0H                 ");

	// vacia la matriz
	for (int y = 0; y < ROWS; y++) {
		for (int x = 0; x < COLUMNS; x++) {
			matrix[y][x] = 0;
		}
	}

	genera_sprites(matrix);
	genera_mapa1(matrix);
	genera_mapa2(matrix);
	escribe_matriz_testing(matrix);

	do
	{
		swiWaitForVBlank();
		if (initLevel) {
			printf("\x1b[38m\x1b[4;0H test %02d", test);
			printf("\x1b[38m\x1b[5;0H siguiente elemento:");
			print_Ja_test(&Ja_tests[test]);			

			initLevel = 0;
		}

		scanKeys();

		int keys = keysHeld();

		if (keys == KEY_A) {

			if (test < totalTests) {
				Ja_test_t Ja_test = Ja_tests[test];
				int ret = crea_elemento(Ja_test.tipo, Ja_test.fila, Ja_test.col, Ja_test.prio);
				SPR_actualiza_sprites((u16*)0x7000000, test + 1);
				
				printf("\x1b[38m\x1b[10;0H return %02d", ret);

				initLevel = 1;

			}
			test++;

			retardo(1);
		}
	} while (true);
	
	return(0);					// nunca retornará del main
}

