@;=== candy1_incl.i: definiciones comunes para ficheros en ensamblador  ===

@; Rango de los números de filas y de columnas -> mínimo: 3, máximo: 11
ROWS = 6
COLUMNS = 8

GEL_MASK = 0x07																	@; Filtra los bits que no indican el tipo de gelatina al aplicar una AND.
ELEM_MASK = 0x18																@; Filtra los bits que indican el tipo de gelatina al aplicar una AND.

ELEMENTOS_MATRIZ = ROWS*COLUMNS

BLOQUE_SOLIDO = 7
HUECO = 15
GELATINA_SIMPLE = 8
GELATINA_DOBLE = 16

INI_HORIZ_IZQ = 0
INI_HORIZ_DER = 1
INI_VERT_ARRIBA = 2
INI_VERT_ABAJO = 3	

NORTE = 3
OESTE = 2
SUR = 1
ESTE = 0
