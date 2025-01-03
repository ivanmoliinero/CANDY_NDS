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
	unsigned char level = 0;		// nivel del juego (nivel inicial = 0)
	short points = 0;				// contador de puntos
	unsigned char moves = 0;		// número de movimientos restantes
	unsigned char gelees = 0;		// número de gelatinas restantes
	
	unsigned char state = E_INIT;	// estado actual del programa
	unsigned short lapse = 0;		// contador VBLs inactividad del usuario
	unsigned char ret;				// código de retorno de funciones auxiliares
	unsigned char fall_init = 1;	// código de inicio de caída

	seed32 = time(NULL);			// fija semilla inicial números aleatorios
	init_grafA();
	inicializa_interrupciones();

	consoleDemoInit();				// inicializa pantalla de texto
	printf("candyNDS (version 2: graficos)\n");
	printf("\x1b[38m\x1b[1;0H  nivel:");
	printf("\x1b[39m\x1b[2;0H puntos:");
	printf("\x1b[38m\x1b[1;15H movimientos:");
	printf("\x1b[37m\x1b[2;15H   gelatinas:");
	printf("\x1b[38m\x1b[3;0H despl.fondo (tecla Y): no");

	do								// bucle principal del juego
	{
		swiWaitForVBlank();
		scanKeys();
		switch (state)
		{
			case E_INIT:		//////	ESTADO DE INICIALIZACIÓN	//////
						inicializa_nivel(matrix, level, &points, &moves, &gelees);
						lapse = 0;
						if (hay_secuencia(matrix))	state = E_BREAK;
						else if (!hay_combinacion(matrix))	state = E_CHECK;
						else	state = E_PLAY;
						break;
			case E_PLAY:		//////	ESTADO DE INTERACCIÓN CON USUARIO //////
						if (keysHeld() & KEY_TOUCH)		// detecta pulsación en pantalla
						{
							lapse = 0;				// reinicia tiempo de inactividad
							if (procesa_pulsacion(matrix, points, &moves, gelees))
								state = E_BREAK;	// si hay secuencia, pasa a romperla
						}
						else
						{	lapse++;				// cuenta tiempo (VBLs) de inactividad
							if (lapse >= T_INACT)	// a partir de cierto tiempo de inactividad,
								procesa_sugerencia(matrix, lapse);
						}
#ifdef TRUCOS
						testing(&state, matrix, level, &points, &moves, &gelees);
#endif
						procesa_botonY();
						break;
			case E_BREAK:		//////	ESTADO DE ROMPER SECUENCIAS	//////
						procesa_rotura(matrix, level, &points, moves, &gelees);
						fall_init = 1;
						lapse = 0;
						state = E_FALL;
						break;
			case E_FALL:		//////	ESTADO DE CAÍDA DE ELEMENTOS	//////
						ret = procesa_caida(fall_init, matrix, points, moves, gelees);
											// cuando ya no haya más bajadas,
						if (ret == PC_ENDNOSQ)	state = E_CHECK;		// comprueba situación del juego
						else if (ret == PC_ENDSEQ)	state = E_BREAK;	// o rompe secuencia (si la hay)
						else		// si ha habido algún movimiento de caída, sigue en estado E_FALL,
							fall_init = 0;		// pero desactiva inicio caída para permitir la caída con aceleración
						break;
			case E_CHECK:		//////	ESTADO DE VERIFICACIÓN	//////
						ret = comprueba_jugada(matrix, &level, points, moves, gelees);
						if (ret == CJ_LEVEL)	state = E_INIT;			// nuevo nivel o reiniciar nivel
						else if ((ret == CJ_CONT) || (ret == CJ_RCOMB))	// si no ha pasado nada especial o ha habido recombinación con posible secuencia,
							state = E_PLAY;		//  sigue jugando
						// si ha habido recombinación sin nueva combinación, sigue en estado E_CHECK
						break;
		}
	} while (1);				// bucle infinito
	
	return(0);					// nunca retornará del main
}

