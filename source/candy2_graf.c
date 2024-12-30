/*------------------------------------------------------------------------------

	$ candy2_graf.c $

	Funciones de inicialización de gráficos (ver 'candy2_main.c')

	Analista-programador: santiago.romani@urv.cat
	Programador tarea 2A: ivan.molinero@estudiants.urv.cat
	Programador tarea 2B: eric.garcia@estudiants.urv.cat
	Programador tarea 2C: zzz.zzz@estudiants.urv.cat
	Programador tarea 2D: uuu.uuu@estudiants.urv.cat

------------------------------------------------------------------------------*/
#include <nds.h>
#include "candy2_incl.h"
#include "Graphics_data.h"
#include "Sprites_sopo.h"

extern int mod_random(int n);

// constants (start) +++++++++++++
#define MAP_PTR_BG1 (u16*)0x06000000	// Virtual_VRAM + 0*2 KB

#define GEL_MASK 0x07
#define ELEM_MASK 0x18
														
#define BLOQUE_SOLIDO 7
#define HUECO 15
#define GELATINA_SIMPLE 8
#define GELATINA_DOBLE 16

// metabaldosas
#define IND_META_BLOQUE_SOLIDO 16
#define IND_META_TRANSPARENTE 19
// constants (end)   -------------

// TODO: Trasladar a archivo incl.h al hacer el merge con los miembros del grupo (por ahora aquí para evitar posibles incompatibilidades por falta de coordinación).
// ##################### CONSTANTES ##################### 
#define GEL_MASK 0x07																// Filtra los bits que no indican el tipo de gelatina al aplicar una AND.
#define ELEM_MASK 0x18																// Filtra los bits que indican el tipo de gelatina al aplicar una AND.
// ##################### ---------- #####################

/* variables globales */
unsigned char n_sprites = 0;		// número total de sprites creados
elemento vect_elem[ROWS*COLUMNS];	// vector de elementos
gelatina mat_gel[ROWS][COLUMNS];	// matriz de gelatinas



// TAREA 2Ab
/* genera_sprites(): inicializar los sprites con prioridad 1, creando la
	estructura de datos y las entradas OAM de los sprites correspondiente a la
	representación de los elementos de las casillas de la matriz que se pasa
	por parámetro (independientemente de los códigos de gelatinas).*/
void genera_sprites(char mat[][COLUMNS])
{
	int i, j, vect_elem_len = ROWS*COLUMNS, num_sprites = -1;
	SPR_oculta_sprites(128); 														// Se ocultan todos los sprites.
	// SPR_actualiza_sprites(0x7000000, 128); 										// TODO: Preguntar si esta rutina debe ejecutarse aquí.
	for(i = 0; i < vect_elem_len; i++) 												// Para todos los elementos de vect_elem ...
	{		
		vect_elem[i].ii = -1; 														// ... desactivar sus entradas.
	}	
	for(i = 0; i < ROWS; i++) 
	{	
		for(j = 0; j < COLUMNS; j++) 												// Para todos los elementos de la matriz de juego ...
		{		
			if(((mat[i][j] & GEL_MASK) != 0) && ((~(mat[i][j]) & GEL_MASK) != 0))	// ... si no es un elemento vacío ni es un hueco o bloque sólido... 
			{
				num_sprites = crea_elemento((mat[i][j] & GEL_MASK) - 1, i, j, 1);	// ... crear dicho sprite y contabilizarlo (filtrando el elemento con ELEM_MASK se consigue el tipo), -1 para indexar tipo de elemento.
				// Como se han desactivado todos los elementos de vect_elem, el número de sprites creado será 
				// el último índice obtenido por crea_elemento() + 1. De esta manera, se evita realizar llamadas innecesarias
				// a la ALU por cada elemento creado para incrementar un contador.
				// Aún así, se inicializa la variable a -1 para al final poner 0 en n_sprites si no ha habido ningún
				// sprite inicializado (caso extraño, pero que podría pasar).
			}
		}
	}
	n_sprites = num_sprites + 1; 														// Actualizar número de sprites totales creados, según la lógica detallada en el comentario superior.
	// update_spr = 1;																
	// Por ahora se actualiza aquí para poder realizar las pruebas correctamente.
	swiWaitForVBlank();
	SPR_actualiza_sprites((u16*)0x7000000, 128);
}				


// TAREA 2Bb
/* genera_mapa2(*mat): generar un mapa de baldosas (en la segunda base para
	mapas de baldosas) como un tablero ajedrezado de metabaldosas de 32x32
	píxeles (4x4 baldosas), en las posiciones de la matriz donde haya que
	visualizar elementos con o sin gelatina, bloques sólidos o espacios vacíos
	sin elementos, excluyendo solo los huecos.*/
void genera_mapa2(char mat[][COLUMNS])
{
	int i, j, indice_baldosa;
	
	for (i = 0; i < ROWS; i++)
	{
		for (j = 0; j < COLUMNS; j++)
		{
			if(mat[i][j] != 15)													// HUECO?
			{
				indice_baldosa = ((i + j) % 2 == 0) ? 17 : 18;					// indice_baldose(AJEDREADO): PAR --> 17 (AZUL CLARO), IMPAR --> 18 (AZUL OSCURO)
				fija_metabaldosa((u16 *) 0x06000800, i, j, indice_baldosa);		// mapa_baldosas[i][j] --> indice_baldosa
			}
			else
			{
				fija_metabaldosa((u16 *) 0x06000800, i, j, 19);					// mapa_baldosas[i][j] --> baldosa_transparente
			}
		}
	}
}



// TAREA 2Cb
/* genera_mapa1(*mat): generar un mapa de baldosas (a partir del inicio de la
	memoria gráfica) correspondiente a la representación de las casillas de la
	matriz que se pasa por parámetro, utilizando metabaldosas de 32x32 píxeles
	(4x4 baldosas), visualizando las gelatinas simples y dobles, los bloques
	sólidos y los huecos con las metabaldosas correspondientes (para las
	gelatinas, elegir una metabaldosa aleatoria de la animación).*/
void genera_mapa1(char mat[][COLUMNS])
{
	unsigned char row, col;
	char element;
	unsigned char ind_meta_rand = 0;
	gelatina* gel;

	for (row = 0; row < ROWS; row++) {
		for (col = 0; col < COLUMNS; col++) {
			element = mat[row][col];
			gel = &mat_gel[row][col];
			
			if (element == BLOQUE_SOLIDO) {

				fija_metabaldosa(MAP_PTR_BG1, row, col, IND_META_BLOQUE_SOLIDO);
			}
			else if ((element == HUECO) || (element & ELEM_MASK) == 0) {
				fija_metabaldosa(MAP_PTR_BG1, row, col, IND_META_TRANSPARENTE);
				gel->ii = -1;
			}
			else {
				if (element & GELATINA_DOBLE) {
					ind_meta_rand = 8;
				}

				ind_meta_rand += (unsigned char)mod_random(8);

				fija_metabaldosa(MAP_PTR_BG1, row, col, ind_meta_rand);

				gel->ii = (char)mod_random(10) + 1;
				gel->im = ind_meta_rand;

				ind_meta_rand = 0;
			}
		}
	}

}



// TAREA 2Db
/* ajusta_imagen3(unsigned char ibg): rotar 90 grados a la derecha la imagen del
	fondo cuyo identificador se pasa por parámetro (fondo 3 del procesador
	gráfico principal) y desplazarla para que se visualize en vertical a partir
	del primer píxel de la pantalla. */
void ajusta_imagen3(unsigned char ibg)
{
	bgSetCenter(ibg,256,128);					// Centro de rotacion respecto al area: (0,0)-(512,256), disponible en Grit_config.txt
	bgSetRotate(ibg, degreesToAngle(-90));		// Centro = (ancho/2​,alto​/2) = (256,128)
	bgSetScroll(ibg, 128, 0);					// Tras la rotación, la imagen ahora tiene un nuevo tamaño rotado de 256x512
	bgUpdate();									// Ajustamos el ancho (inicialmente altura) en 128 para que se coloque la imagen en el primer pixel
}												// de la pantalla, mientras que el alto (inicialmente ancho) se deja en 0 ya que la imagen ya esta centrada




// TAREAS 2Aa,2Ba,2Ca,2Da
/* init_grafA(): inicializaciones generales del procesador gráfico principal,
				reserva de bancos de memoria y carga de información gráfica,
				generando el fondo 3 y fijando la transparencia entre fondos.*/
void init_grafA()
{
	int bg1A, bg2A, bg3A;

	videoSetMode(MODE_3_2D | DISPLAY_SPR_1D_LAYOUT | DISPLAY_SPR_ACTIVE);
	
// Tarea 2Aa:
	// reservar banco F para sprites, a partir de 0x06400000
	vramSetBankF(VRAM_F_MAIN_SPRITE);

// Tareas 2Ba y 2Ca:
	// reservar banco E para fondos 1 y 2, a partir de 0x06000000
	// reserva de memoria gráfica para los mapas y las baldosas de los fondos 1 y 2
	vramSetBankE(VRAM_E_MAIN_BG);
	/**
	 * layer -> 2 (fondo 2)
	 * type -> BgType_Text8bpp
	 * size -> BgSize_T_256x256
	 * mapBase -> 5		// 0x06000000 + 0 * 2 KB = 0x06000000
	 * tileBase -> 0	// 0x06000000 + 1 * 16 KB = 0x06006304
	 */

// Tarea 2Da:
	// reservar bancos A y B para fondo 3, a partir de 0x06020000
	vramSetBankA(VRAM_A_MAIN_BG_0x06020000);
	vramSetBankB(VRAM_B_MAIN_BG_0x06040000);


// Tarea 2Aa:
	// cargar las baldosas de la variable SpritesTiles[] a partir de la
	// dirección virtual de memoria gráfica para sprites, y cargar los colores
	// de paleta asociados contenidos en la variable SpritesPal[]

	// ##########################################
	// Aprovechamos el dispositivo hardware DMA (Direct Memory Access) para realizar el
	// copiado de datos de manera más rápida.
	dmaCopy(SpritesTiles, SPRITE_GFX, SpritesTilesLen);
	dmaCopy(SpritesPal, SPRITE_PALETTE, SpritesPalLen);
	// ##########################################

// Tarea 2Ba:
	// inicializar el fondo 2 con prioridad 2
	bg2A = bgInit(2, BgType_Text8bpp, BgSize_T_256x256, 1, 1);
	bgSetPriority(bg2A, 2);

// Tarea 2Ca:
	//inicializar el fondo 1 con prioridad 0 
	bg1A = bgInit(1, BgType_Text8bpp, BgSize_T_256x256, 0, 1);
	bgSetPriority(bg1A, 0);

// Tareas 2Ba y 2Ca:
	// descomprimir (y cargar) las baldosas de la variable BaldosasTiles[] a
	// partir de la dirección virtual correspondiente al primer bloque de
	// memoria gráfica (+16 Kbytes), cargar los colores de paleta asociados
	// contenidos en la variable BaldosasPal[]
	decompress(BaldosasTiles, bgGetGfxPtr(bg2A), LZ77Vram);
	dmaCopy(BaldosasPal, BG_PALETTE, sizeof(BaldosasPal));
	decompress(BaldosasTiles, bgGetGfxPtr(bg1A), LZ77Vram);
	dmaCopy(BaldosasPal, BG_PALETTE, sizeof(BaldosasPal));

	
// Tarea 2Da:
	// inicializar el fondo 3 con prioridad 3
	bg3A = bgInit(3, BgType_Bmp16, BgSize_B16_512x256, 8, 0);
	bgSetPriority(bg3A, 3);
	
	
	// descomprimir (y cargar) la imagen de la variable FondoBitmap[] a partir
	// de la dirección virtual de vídeo correspondiente al banco de vídeoRAM A
	decompress(FondoBitmap, bgGetGfxPtr(bg3A), LZ77Vram);
	ajusta_imagen3(3);


	lcdMainOnBottom();

	/* transparencia fondos:
		//	bit 1 = 1 		-> 	BG1 1st target pixel
		//	bit 2 = 1 		-> 	BG2 1st target pixel
		//	bits 7..6 = 01	->	Alpha Blending
		//	bit 11 = 1		->	BG3 2nd target pixel
		//	bit 12 = 1		->	OBJ 2nd target pixel
	*/
	*((u16 *) 0x04000050) = 0x1846;	// 0001100001000110
	/* factor de "blending" (mezcla):
		//	bits  4..0 = 01001	-> EVA coefficient (1st target)
		//	bits 12..8 = 00111	-> EVB coefficient (2nd target)
	*/
	*((u16 *) 0x04000052) = 0x0709;
}

