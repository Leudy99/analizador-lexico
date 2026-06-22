# Análisis Semántico

Después de validar la **sintaxis** (BISON), el analizador ejecuta un
**análisis semántico** básico. Su objetivo es comprobar que la consulta tenga
sentido contra un esquema de base de datos, **sin usar una base de datos real**.

La lógica está en [../src/semantica.c](../src/semantica.c) y se apoya en una
**tabla de símbolos fija** (el esquema).

## Esquema fijo (tabla de símbolos)

| Tabla       | Columnas                                  |
|-------------|-------------------------------------------|
| `clientes`  | `id`, `nombre`, `edad`, `correo`          |
| `productos` | `id`, `nombre`, `precio`                  |
| `ventas`    | `id`, `id_cliente`, `id_producto`, `cantidad` |

Los nombres se comparan **sin distinguir mayúsculas/minúsculas**.

## Reglas semánticas

1. **La tabla debe existir** en el esquema.
2. **Las columnas usadas deben existir** en esa tabla.
3. **SELECT** — valida las columnas listadas (`SELECT *` no valida columnas).
4. **WHERE** — valida las columnas usadas en las condiciones.
5. **INSERT** — valida las columnas indicadas entre paréntesis.
6. **INSERT** — el número de columnas debe coincidir con el número de valores.
7. **UPDATE** — valida las columnas del `SET` (y del `WHERE` si lo hay).
8. **DELETE** — valida las columnas del `WHERE`.
9. Se muestra el **primer error** semántico encontrado, con un mensaje claro.

## Cómo funciona

Durante el análisis sintáctico, el parser va registrando la información de la
consulta mediante funciones simples:

- `sem_reset()` — reinicia el estado al empezar cada sentencia.
- `sem_set_tabla(nombre)` — guarda la tabla de la consulta.
- `sem_add_columna(nombre)` — registra una columna referenciada.
- `sem_inc_valor()` — cuenta los valores (para `INSERT`).

Al reducir cada sentencia se llama a:

- `sem_validar()` — para `SELECT`, `UPDATE`, `DELETE`.
- `sem_validar_insert()` — para `INSERT` (incluye el conteo columnas/valores).

El resultado se imprime al final:

- `@@SEM_OK` — semántica válida.
- `@@SEM_ERROR\tMENSAJE` — error semántico.

El análisis semántico **solo se ejecuta si la sintaxis es válida**.

## Ejemplos válidos

```sql
SELECT nombre, edad FROM clientes;
SELECT * FROM clientes;
SELECT nombre FROM clientes WHERE edad >= 18;
INSERT INTO clientes (nombre, edad, correo) VALUES ('Juan', 25, 'juan@mail.com');
UPDATE clientes SET edad = 26 WHERE nombre = 'Juan';
DELETE FROM clientes WHERE edad < 18;
```

## Ejemplos inválidos

| Consulta                                              | Error semántico                                         |
|-------------------------------------------------------|---------------------------------------------------------|
| `SELECT salario FROM clientes;`                       | la columna 'salario' no existe en la tabla 'clientes'   |
| `SELECT nombre FROM empleados;`                       | la tabla 'empleados' no existe                          |
| `INSERT INTO clientes (nombre, edad) VALUES ('Juan');`| cantidad de columnas y valores no coincide              |
| `UPDATE clientes SET salario = 5000 WHERE id = 1;`    | la columna 'salario' no existe en la tabla 'clientes'   |
| `DELETE FROM productos WHERE edad > 18;`              | la columna 'edad' no existe en la tabla 'productos'     |

## Nota

El esquema es fijo y está escrito directamente en el código (`ESQUEMA` en
`src/semantica.c`). Para agregar o cambiar tablas, edita ese arreglo y
recompila. No hay validación de tipos de datos: eso sería una extensión futura.
