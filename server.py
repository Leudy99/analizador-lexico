"""
Servidor del Analizador Lexico y Sintactico.

Hace dos cosas:
  1. Sirve la pagina HTML.
  2. Cuando el navegador envia codigo a /analizar, ejecuta el
     parser.exe (generado por FLEX + BISON) y devuelve, en JSON:
       - los tokens encontrados (analisis lexico),
       - los errores lexicos,
       - el resultado sintactico (valido o con error).
"""
import json
import subprocess
import tempfile
import webbrowser
from http.server import HTTPServer, BaseHTTPRequestHandler
from pathlib import Path

DIR = Path(__file__).parent.resolve()
PARSER = DIR / ("parser.exe" if (DIR / "parser.exe").exists() else "parser")
PUERTO = 8000


def analizar(codigo):
    """Ejecuta el parser con el codigo dado.

    Devuelve (tokens, errores, sintactico, semantico) donde:
      - tokens:     lista de tokens del analisis lexico.
      - errores:    lista de errores lexicos.
      - sintactico: dict con el resultado del analisis sintactico.
      - semantico:  dict con el resultado del analisis semantico.
    """
    with tempfile.NamedTemporaryFile(mode="w", suffix=".sql",
                                     delete=False, encoding="utf-8") as f:
        f.write(codigo)
        ruta = f.name

    resultado = subprocess.run([str(PARSER), ruta],
                               capture_output=True, text=True,
                               encoding="utf-8")
    Path(ruta).unlink()

    # La salida del parser tiene varios tipos de lineas:
    #   - Tokens:    TIPO\tLEXEMA\tLINEA\tCOLUMNA
    #   - Sintaxis:  @@OK   o   @@ERROR\tMENSAJE\tLINEA
    #   - Semantica: @@SEM_OK   o   @@SEM_ERROR\tMENSAJE
    tokens, errores = [], []
    sintactico = {"valido": False, "mensaje": "Sin resultado", "linea": 0}
    semantico = {"valido": None, "mensaje": "No evaluado"}

    for linea in resultado.stdout.strip().split("\n"):
        if not linea:
            continue

        # Resultado semantico
        if linea.startswith("@@SEM_"):
            partes = linea.split("\t")
            if partes[0] == "@@SEM_OK":
                semantico = {"valido": True, "mensaje": "Semantica valida"}
            else:  # @@SEM_ERROR
                semantico = {
                    "valido": False,
                    "mensaje": partes[1] if len(partes) > 1 else "Error semantico",
                }
            continue

        # Resultado sintactico
        if linea.startswith("@@"):
            partes = linea.split("\t")
            if partes[0] == "@@OK":
                sintactico = {"valido": True,
                              "mensaje": "Consulta valida", "linea": 0}
            else:  # @@ERROR
                sintactico = {
                    "valido": False,
                    "mensaje": partes[1] if len(partes) > 1 else "Error de sintaxis",
                    "linea": int(partes[2]) if len(partes) > 2 else 0,
                }
            continue

        # Tokens / errores lexicos
        partes = linea.split("\t")
        if len(partes) != 4:
            continue
        item = {
            "tipo": partes[0],
            "lexema": partes[1],
            "linea": int(partes[2]),
            "columna": int(partes[3]),
        }
        if partes[0] == "ERROR":
            errores.append(item)
        else:
            tokens.append(item)

    return tokens, errores, sintactico, semantico


class Servidor(BaseHTTPRequestHandler):

    def log_message(self, *args):
        pass  # silenciar los logs por defecto

    def do_GET(self):
        ruta = self.path.lstrip("/") or "index.html"
        archivo = DIR / ruta
        if archivo.exists() and archivo.is_file():
            return self._enviar(archivo.read_bytes(), "text/html; charset=utf-8")
        self.send_error(404)

    def do_POST(self):
        if self.path != "/analizar":
            return self.send_error(404)

        longitud = int(self.headers["Content-Length"])
        datos = json.loads(self.rfile.read(longitud))
        tokens, errores, sintactico, semantico = analizar(datos["codigo"])

        respuesta = json.dumps({"tokens": tokens, "errores": errores,
                                "sintactico": sintactico,
                                "semantico": semantico})
        self._enviar(respuesta.encode("utf-8"), "application/json; charset=utf-8")

    def _enviar(self, contenido, mime):
        self.send_response(200)
        self.send_header("Content-Type", mime)
        self.send_header("Content-Length", str(len(contenido)))
        self.end_headers()
        self.wfile.write(contenido)


if __name__ == "__main__":
    if not PARSER.exists():
        print(f"No se encontro el parser en {PARSER}")
        print("Compilalo primero. En Windows:")
        print("  bison -d src/parser.y -o src/parser.tab.c")
        print("  flex -o src/lex.yy.c src/lexer.l")
        print("  gcc src/parser.tab.c src/lex.yy.c -o parser.exe")
        exit(1)

    url = f"http://localhost:{PUERTO}"
    print(f"Servidor corriendo en {url}")
    print("Presiona Ctrl+C para detener")
    webbrowser.open(url)
    HTTPServer(("localhost", PUERTO), Servidor).serve_forever()
