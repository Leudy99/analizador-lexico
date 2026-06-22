#include <stdio.h>
#include <string.h>
#include "semantica.h"

/* ===================== Tabla de simbolos (esquema fijo) ===================== */
/* Esquema academico, sin base de datos real. */

typedef struct {
    const char *nombre;
    const char *columnas[8];
    int n_columnas;
} Tabla;

static const Tabla ESQUEMA[] = {
    { "clientes",  { "id", "nombre", "edad", "correo" },          4 },
    { "productos", { "id", "nombre", "precio" },                  3 },
    { "ventas",    { "id", "id_cliente", "id_producto", "cantidad" }, 4 },
};
static const int N_TABLAS = sizeof(ESQUEMA) / sizeof(ESQUEMA[0]);

/* ===================== Estado del error semantico ===================== */

int  sem_hay_error = 0;
char sem_mensaje[256] = "";

/* Guarda solo el PRIMER error encontrado */
static void sem_error(const char *fmt, const char *a, const char *b) {
    if (sem_hay_error) return;
    sem_hay_error = 1;
    snprintf(sem_mensaje, sizeof(sem_mensaje), fmt, a, b);
}

/* ===================== Estado de la consulta actual ===================== */

static char c_tabla[64];
static char c_cols[32][64];
static int  c_ncols;
static int  c_nvals;

void sem_reset(void) {
    c_tabla[0] = '\0';
    c_ncols = 0;
    c_nvals = 0;
}

void sem_set_tabla(const char *tabla) {
    strncpy(c_tabla, tabla, sizeof(c_tabla) - 1);
    c_tabla[sizeof(c_tabla) - 1] = '\0';
}

void sem_add_columna(const char *columna) {
    if (c_ncols >= 32) return;
    strncpy(c_cols[c_ncols], columna, 63);
    c_cols[c_ncols][63] = '\0';
    c_ncols++;
}

void sem_inc_valor(void) {
    c_nvals++;
}

/* ===================== Busquedas en el esquema ===================== */

/* Devuelve el indice de la tabla, o -1 si no existe. */
static int buscar_tabla(const char *tabla) {
    for (int i = 0; i < N_TABLAS; i++)
        if (strcasecmp(ESQUEMA[i].nombre, tabla) == 0)
            return i;
    return -1;
}

/* 1 si la columna existe en la tabla indicada, 0 si no. */
static int columna_existe(int ti, const char *col) {
    for (int i = 0; i < ESQUEMA[ti].n_columnas; i++)
        if (strcasecmp(ESQUEMA[ti].columnas[i], col) == 0)
            return 1;
    return 0;
}

/* ===================== Validaciones ===================== */

/* Comun a SELECT / UPDATE / DELETE: tabla existe + todas las columnas existen */
void sem_validar(void) {
    int ti = buscar_tabla(c_tabla);
    if (ti < 0) {
        sem_error("la tabla '%s' no existe", c_tabla, NULL);
        return;
    }
    for (int i = 0; i < c_ncols; i++) {
        if (!columna_existe(ti, c_cols[i])) {
            sem_error("la columna '%s' no existe en la tabla '%s'",
                      c_cols[i], c_tabla);
            return;
        }
    }
}

/* INSERT: tabla + columnas existen + numero de columnas == numero de valores */
void sem_validar_insert(void) {
    int ti = buscar_tabla(c_tabla);
    if (ti < 0) {
        sem_error("la tabla '%s' no existe", c_tabla, NULL);
        return;
    }
    for (int i = 0; i < c_ncols; i++) {
        if (!columna_existe(ti, c_cols[i])) {
            sem_error("la columna '%s' no existe en la tabla '%s'",
                      c_cols[i], c_tabla);
            return;
        }
    }
    if (c_ncols != c_nvals) {
        sem_error("cantidad de columnas y valores no coincide", NULL, NULL);
        return;
    }
}
