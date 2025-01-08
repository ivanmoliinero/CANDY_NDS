/*------------------------------------------------------------------------------

	$ candy2_main.c $

	Programa principal para la práctica de Computadores: candy-crash para NDS
	(2º curso de Grado de Ingeniería Informática - ETSE - URV)
	
	Analista-programador: santiago.romani@urv.cat
	Programador 1: javimejias.mejias@estudiants.urv.cat
	Programador 2: eric.garcia@estudiants.urv.cat
	Programador 3: ivan.molinero@estudiants.urv.cat

------------------------------------------------------------------------------*/
#include <nds.h>
#include <stdio.h>
#include <time.h>
#include "candy2_incl.h"

/**
 * Para las variables
 * const u8 soundbank_bin_end[];
 * const u8 soundbank_bin[];
 * const u32 soundbank_bin_size;
 */
#include "soundbank_bin.h"
#include "soundbank.h"


/* definiciones del programa */
						// definiciones para el estado actual del juego
#define E_INIT		0		// inicializar nivel actual del juego
#define E_PLAY		1		// interacción con el usuario
#define E_BREAK		2		// romper secuencias y gelatinas
#define E_FALL		3		// caída de los elementos
#define E_CHECK		4		// comprobar condiciones de fin de nivel

						// definiciones para la función procesa_caida()
#define PC_FALLING	0		// todavía estan cayendo elementos
#define PC_ENDNOSQ	1		// ya no hay caídas y no se ha generado ninguna secuencia
#define PC_ENDSEQ	2		// ya no hay caídas y se han generado nuevas secuencias

						// definiciones para la función comprueba_jugada()
#define CJ_CONT		0		// no ha pasado nada especial, seguir jugando en el mismo nivel
#define	CJ_LEVEL	1		// el nivel se ha superado o no, hay que iniciar siguiente nivel o reiniciar nivel actual
#define	CJ_RCOMB	2		// se ha producido una recombinación y se han generado nuevas combinaciones
#define	CJ_RNOCMB	3		// se ha producido una recombinación pero no hay nuevas combinaciones

						// definiciones para la gestión de sugerencias
#define T_INACT		192		// tiempo de inactividad del usuario (3 seg. aprox.)
#define T_MOSUG		64		// tiempo entre mostrar sugerencias (1 seg. aprox.)

#define SAMPLE_FREQ 16000
#define SAMPLE_FREQ_INCREASE_PER_LEVEL 700

// sound variables (start) +++++++++++++
u32 sound_sizes[] = {87716, 58668, 194264, 1285008};
u32 sound_real_sizes[] = {88716, 58668, 195264, 1285008};
u32 sound_freqs[] = {44100, 44100, 44100, 16000};
SoundFormat sound_codification[] = {SoundFormat_16Bit, SoundFormat_16Bit, SoundFormat_16Bit, SoundFormat_8Bit};

u8 vol = 127;
u8 pan = 64;

int channel_megalovania = -1;

unsigned char megalovania_state = 1;
// sound variables (end)   -------------

/* variables globales */
char matrix[ROWS][COLUMNS];		// matriz global de juego
char mat_mar[ROWS][COLUMNS];	// matriz de marcas
unsigned char pos_sug[6];		// posiciones de una sugerencia de combinación

unsigned int seed32;			// semilla de números aleatorios

unsigned char lastButtonY = 0, lastButtonX = 0;	// estado del botón 'Y' en la última iteración

#define MAXBACKUP	36			// memoria para el 'backup' de la evolución del
char b_mat[MAXBACKUP][ROWS][COLUMNS];	// tablero más la información de juego
unsigned int b_info[MAXBACKUP];			// (puntos, movimientos, gelatinas)
unsigned short b_last, b_num;			// último índice y número de backups


/* guarda_backup(*mat,p,m,g): guarda una copia de la matriz que se pasa por
	parámetro, junto con los valores de información del juego (puntos, 
	movimientos restantes, gelatinas); utiliza las variables globales b_mat y
	b_info, incrementando el valor de b_last como índice de la última entrada
	de b_mat e incrementa el número de momentos registrados en b_num, hasta
	un máximo establecido con MAXBACKUP.
*/
void guarda_backup(char mat[][COLUMNS], short p, unsigned char m,
													unsigned char g)
{
	b_last = (b_last + 1) % MAXBACKUP;		// incremento circular último índice
	copia_matriz(b_mat[b_last], mat);
	b_info[b_last] = (p << 16) | (m << 8) | g;
	if (b_num < MAXBACKUP) b_num++;	// aumentar número backups (hasta MAXBACKUP)
}



/* actualizar_contadores_backup(p,m,g): escribe la información de juego que
	se pasa por parámetro, utilizando un color diferente del habitual (amarillo)
	para dar la sensación al usuario que está visualizando un momento anterior
	del juego.
*/
void actualiza_contadores_backup(short p, unsigned char m, unsigned char g)
{
	printf("\x1b[43m\x1b[2;8H %d  ", p);
	printf("\x1b[43m\x1b[1;28H %d ", m);
	printf("\x1b[43m\x1b[2;28H %d ", g);
}



/* muestra_recuadro(modo): permite mostrar un recuadro al tablero de juego para
	dar la sensación al usuario de que está en modo backup; el paràmetro de modo
	servirá para canviar el color del recuadro (o borrarlo):
		modo = 0	-> ocultar recuadro (negro)
		modo = 1	-> recuadro de momentos genéricos (amarillo oscuro)
		modo = 2	-> recuadro de interacción con usuario (verde)
		modo = 3	-> recuadro del último momento disponible (rojo oscuro)
*/
void muestra_recuadro(unsigned char modo)
{
	unsigned char i;
	unsigned char colors[] = {30, 33, 42, 31};
	
	for (i = 0; i < ROWS*2-1; i++)		// límites verticales
	{
		printf("\x1b[%dm\x1b[%d;0H|", colors[modo], DFIL+i);
		printf("\x1b[%dm\x1b[%d;%dH|", colors[modo], DFIL+i, COLUMNS*2);
	}
	for (i = 0; i < COLUMNS-1; i++)		// límites horizontales
	{
		printf("\x1b[%dm\x1b[%d;%dH--", colors[modo], DFIL-1, i*2+1);
		printf("\x1b[%dm\x1b[23;%dH--", colors[modo], i*2+1);
	}
	printf("\x1b[%dm\x1b[%d;0H+", colors[modo], DFIL-1);		// esquinas
	printf("\x1b[%dm\x1b[%d;%dH-+", colors[modo], DFIL-1, COLUMNS*2-1);
	printf("\x1b[%dm\x1b[23;0H+", colors[modo]);
	printf("\x1b[%dm\x1b[23;%dH-+", colors[modo], COLUMNS*2-1);
}


/* actualiza_contadores(lev,p,m,g): actualiza los contadores que se indican con
	los parámetros correspondientes:
		lev:	nivel (level)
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
	TIMER0_CR = 0x00;  		// inicialmente los timers no generan interrupciones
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


void* getDataPtrSound(int i) {
	u32 acum = 0;

	for (int j = 0; j < i; j++) {
		acum += sound_real_sizes[j];
	}

	return (void*)(soundbank_bin + acum);
}


/* inicializa_nivel(mat,lev,*p,*m,*g): inicializa un nivel de juego a partir
	del parámetro lev (level), modificando la matriz y la información de juego
	(puntos, movimientos, gelatinas) que se pasan por referencia.
*/
void inicializa_nivel(char mat[][COLUMNS], unsigned char lev,
							short *p, unsigned char *m, unsigned char *g)
{
	inicializa_matriz(mat, lev);
	genera_sprites(mat);
	genera_mapa1(mat);
	genera_mapa2(mat);
	*p = pun_obj[lev];
	*m = max_mov[lev];
	*g = cuenta_gelatinas(mat);
	actualiza_contadores(lev, *p, *m, *g);
	borra_puntuaciones();
	retardo(3);			// tiempo para ver matriz inicial
}



/* procesa_pulsacion(mat,p,*m,g): procesa la pulsación de la pantalla táctil
	y, en caso de que se genere alguna secuencia, decrementa el número de
	movimientos y retorna un código diferente de cero.
*/
unsigned char procesa_pulsacion(char mat[][COLUMNS], 
							short p, unsigned char *m, unsigned char g)
{
	unsigned char mX, mY, dX, dY;	// variables de posiciones de intercambio
	unsigned char result = 0;
	
	soundPlaySample(getDataPtrSound(SFX_REDUCED_808_COWBELL),
					sound_codification[SFX_REDUCED_808_COWBELL],
					sound_sizes[SFX_REDUCED_808_COWBELL],
					sound_freqs[SFX_REDUCED_808_COWBELL], vol, pan, false, 0);

	if (procesa_touchscreen(mat, &mX, &mY, &dX, &dY))
	{
		intercambia_posiciones(mat, mX, mY, dX, dY);
		if (hay_secuencia(mat))
		{
			(*m)--;				// un movimiento utilizado
			borra_puntuaciones();
			result = 1;			// notifica que hay secuencia
		}
		else			// si no se genera secuencia,		
		{				// deshace el cambio
			intercambia_posiciones(mat, mX, mY, dX, dY);
		}
	}
	while (keysHeld() & KEY_TOUCH)	// espera liberación
	{	swiWaitForVBlank();			// pantalla táctil
		scanKeys();
	}
	return(result);
}





/* procesa_rotura(mat,lev,*p,m,*g): procesa la eliminación de secuencias y
	actualiza el nuevo valor de puntos y gelatinas (parámetros pasados por
	referencia); utiliza la variable globla mat_mar[][]; también se pasan
	los parámetros lev (level) y m (moves) con el fin de llamar a la función
	de actualización de contadores.
*/
void procesa_rotura(char mat[][COLUMNS], unsigned char lev,
								short *p, unsigned char m, unsigned char *g)
{
	elimina_secuencias(mat, mat_mar);
	soundPlaySample(soundbank_bin, sound_codification[SFX_LEGOBREAKING_CUTTED],
		sound_sizes[SFX_LEGOBREAKING_CUTTED], sound_freqs[SFX_LEGOBREAKING_CUTTED],
		vol, pan, false, 0);
	*p += calcula_puntuaciones(mat_mar);
	if (*g > 0) *g = cuenta_gelatinas(matrix);
	actualiza_contadores(lev, *p, m, *g);
}



/* procesa_caida(mat,p,m,g): procesa la caída de elementos; la función devuelve
	un código que representa las siguientes situaciones:
		PC_FALLING (0):	ha habido caída de algún elemento
		PC_ENDNOSQ (1):	no ha habido caída y no se han formado nuevas secuencias
		PC_ENDSEQ  (2):	no ha habido caída y se han formado nuevas secuencias
*/
unsigned char procesa_caida(unsigned char f_init, char mat[][COLUMNS],
								short p, unsigned char m, unsigned char g)
{
	unsigned char result = PC_FALLING;

	if (baja_elementos(mat))
	{
		activa_timer0(f_init);		// activar timer de movimientos
		while (timer0_on) swiWaitForIRQ();	// espera final, no hace falta esperar a VBlank para salir de este modo.
	}
	else
	{						// cuando ya no hay más bajadas
		if (hay_secuencia(matrix))
		{
			retardo(3);		// tiempo para ver la secuencia
			result = PC_ENDSEQ;
		}
		else result = PC_ENDNOSQ;
	}
	return(result);
}

/* comprueba_jugada(mat,*lev,p,m,g): comprueba las posibles situaciones que se
	pueden generar después de una jugada; la función devuelve un código que
	representa dichas situaciones:
		CJ_CONT   (0):	no ha pasado nada especial, seguir jugando en el mismo nivel
		CJ_LEVEL  (1):	el nivel se ha superado o no, hay que reiniciar nivel actual o siguiente
		CJ_RCOMB  (2):	se ha producido una recombinación y se han generado nuevas combinaciones
		CJ_RNOCMB (3):	se ha producido una recombinación pero no hay nuevas combinaciones
*/
unsigned char comprueba_jugada(char mat[][COLUMNS], unsigned char *lev,
								short p, unsigned char m, unsigned char g)
{
	unsigned char result = CJ_CONT;
	
	if (((p >= 0) && (g == 0)) || (m == 0) || !hay_combinacion(mat))
	{
		if ((p >= 0) && (g == 0)) 	printf("\x1b[39m\x1b[6;20H _SUPERADO_");
		else if (m == 0)			printf("\x1b[39m\x1b[6;20H _REPETIR_");
		else						printf("\x1b[39m\x1b[6;20H _BARAJAR_");
		
		printf("\x1b[39m\x1b[8;20H (pulse A)");
		while (!(keysHeld() & KEY_A))
		{	swiWaitForVBlank();
			scanKeys();						// espera pulsación 'A'
		}
		printf("\x1b[6;20H           ");
		printf("\x1b[8;20H           "); 	// borra mensajes
		borra_puntuaciones();
		if (((p >= 0) && (g == 0)) || (m == 0))
		{
			if ((p >= 0) && (g == 0))  			// si nivel superado
				*lev =	(*lev + 1) % MAXLEVEL;	 	// incrementa nivel
			printf("\x1b[2;8H      ");				// borra puntos anteriores
			result = CJ_LEVEL;
		}
		else					// si no hay combinaciones
		{
			recombina_elementos(mat);
			activa_timer0(1);		// activar timer de movimientos
			while (timer0_on) swiWaitForIRQ();	// espera final
			if (!hay_combinacion(mat))  result = CJ_RNOCMB;
			else						result = CJ_RCOMB;
		}
	}
	return(result);
}

/* procesa_sugerencia(mat,lap): según el valor del parámetro lap (número de
	vertical blanks esperando a que el usuario realice un movimiento), esta
	función calcula una posible combinación guardando las coordenadas de los
	elementos involucrados sobre el vector global pos_sug[6]; además, cada
	cierto tiempo efectúa una visualización momentánea de caracteres '_' en
	dichas posiciones.
*/
void procesa_sugerencia(char mat[][COLUMNS], unsigned short lap)
{
	if (lap == T_INACT) 
	{				// activa el cálculo de posiciones de una combinación
		sugiere_combinacion(mat, pos_sug);
		borra_puntuaciones();
	}
	if ((lap % T_MOSUG) == 0)
	{							// activa mostrar elementos sugeridos
		oculta_elementos(mat, pos_sug);
		muestra_elementos(mat, pos_sug);
	}
}



/* procesa_botonY(): comprueba la pulsación del botón 'Y' y activa o desactiva
	el desplazamiento del fondo gráfico. */
void procesa_botonY()
{

	if (keysHeld() & KEY_Y) {
		if (lastButtonY == 0) {
			swiWaitForVBlank();
			// el timer3 és el encargado de desplazar el fondo 3, si està activado, el fondo se estarà desplazando
			// invertimos el estado del timer3
			if (timer3_on) {
				desactiva_timer3();
				printf("\x1b[38m\x1b[3;24Hno");
			}

			else {
				activa_timer3();
				printf("\x1b[38m\x1b[3;24Hsi");
			}
			
			lastButtonY = 1;
		}
			
	}
	else 
	{
        lastButtonY = 0;
    }
}

void procesa_botonX()
{
	if (keysHeld() & KEY_X) {
		if (lastButtonX == 0) {
			swiWaitForVBlank();

			if (megalovania_state) {
				soundPause(channel_megalovania);
				printf("\x1b[38m\x1b[4;19Hno");
				megalovania_state = 0;
			}

			else {
				soundResume(channel_megalovania);
				printf("\x1b[38m\x1b[4;19Hsi");
				megalovania_state = 1;
			}
			
			lastButtonX = 1;
		}
			
	}
	else 
	{
        lastButtonX = 0;
    }
}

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

	u16 repro_freq = sound_freqs[1];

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
	printf("\x1b[38m\x1b[4;0H sonido (tecla X): si");

	soundEnable();

	channel_megalovania = soundPlaySample(getDataPtrSound(SFX_UNDERTALE_MEGALOVANIA_CUTTED), sound_codification[SFX_UNDERTALE_MEGALOVANIA_CUTTED],
		sound_sizes[SFX_UNDERTALE_MEGALOVANIA_CUTTED], sound_freqs[SFX_UNDERTALE_MEGALOVANIA_CUTTED], vol, pan, true, 0);

	do								// bucle principal del juego
	{
		swiWaitForVBlank();
		scanKeys();
		switch (state)
		{
			case E_INIT:		//////	ESTADO DE INICIALIZACIÓN	//////
						if (level == 0) {
							repro_freq = sound_freqs[SFX_UNDERTALE_MEGALOVANIA_CUTTED];
						}
						else {
							repro_freq += SAMPLE_FREQ_INCREASE_PER_LEVEL;
							
							soundPause(channel_megalovania);
							soundPlaySample(getDataPtrSound(SFX_SUPER_MARIO_BROS_CUTTED),
								sound_codification[SFX_SUPER_MARIO_BROS_CUTTED],
								sound_sizes[SFX_SUPER_MARIO_BROS_CUTTED],
								sound_freqs[SFX_SUPER_MARIO_BROS_CUTTED], vol, pan, false, 0);

								retardo(20);

							channel_megalovania = soundPlaySample(getDataPtrSound(SFX_UNDERTALE_MEGALOVANIA_CUTTED), sound_codification[SFX_UNDERTALE_MEGALOVANIA_CUTTED],
								sound_sizes[SFX_UNDERTALE_MEGALOVANIA_CUTTED], repro_freq, vol, pan, true, 0);

						}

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
						procesa_botonY();
						procesa_botonX();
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

