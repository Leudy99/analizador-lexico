#ifndef SEMANTICA_H
#define SEMANTICA_H

/*
 * Analizador semantico simple para SQL.
 *
 * Usa una tabla de simbolos fija (sin base de datos real). El parser va
 * "alimentando" la informacion de cada consulta (tabla, columnas, numero de
 * valores) y al terminar cada sentencia se ejecuta la validacion.
 *
 * Si alguna validacion falla, se guarda el PRIMER error en sem_mensaje y se
 * marca sem_hay_error. El resultado final lo imprime main() en parser.y.
 */

/* Estado del error semantico (acumulado entre sentencias) */
extern int  sem_hay_error;
extern char sem_mensaje[256];

/* Reinicia el estado de la consulta actual (NO borra sem_hay_error) */
void sem_reset(void);

/* Registra datos de la consulta actual */
void sem_set_tabla(const char *tabla);
void sem_add_columna(const char *columna);
void sem_inc_valor(void);

/* Validaciones (al reducir cada sentencia) */
void sem_validar(void);         /* SELECT / UPDATE / DELETE */
void sem_validar_insert(void);  /* INSERT (incluye conteo columnas vs valores) */

#endif
