@;=== candy1_incl.i: definiciones comunes para ficheros en ensamblador  ===

@; Rango de los números de filas y de columnas -> mínimo: 3, máximo: 11
ROWS = 9
COLUMNS = 9
MAX_ELEM = ROWS * COLUMNS

HORIZONTAL_ZONE = ROWS - 2
VERTICAL_ZONE = COLUMNS - 2

BLOCK_MASK = 0x07
GEL_MASK = 0x10
GELATINA = 0x08

NORTE = 3
SUR = 1
ESTE = 0
OESTE = 2

SECUENCIA_MIN = 3
