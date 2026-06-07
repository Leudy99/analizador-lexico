"""
Servidor del Analizador Lexico.

Hace dos cosas:
  1. Sirve la pagina HTML.
  2. Cuando el navegador envia codigo a /analizar, ejecuta el
     lexer.exe (generado por FLEX) y devuelve los tokens en JSON.
"""
import json
import subprocess
import tempfile
import webbrowser
from http.server import HTTPServer, BaseHTTPRequestHandler
from pathlib import Path

DIR = Path(__file__).parent.resolve()
LEXER = DIR / ("lexer.exe" if (DIR / "lexer.exe").exists() else "lexer")
PUERTO = 8000


def analizar(codigo):
    """Ejecuta el lexer con el codigo dado. Devuelve (tokens, errores)."""
    with tempfile.NamedTemporaryFile(mode="w", suffix=".sql",
                                     delete=False, encoding="utf-8") as f:
        f.write(codigo)
        ruta = f.name

    resultado = subprocess.run([str(LEXER), ruta],
                               capture_output=True, text=True,
                               encoding="utf-8")
    Path(ruta).unlink()

    # La salida del lexer es una linea por token: TIPO\tLEXEMA\tLINEA\tCOLUMNA
    tokens, errores = [], []
    for linea in resultado.stdout.strip().split("\n"):
        if not linea:
            continue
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

    return tokens, errores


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
        tokens, errores = analizar(datos["codigo"])

        respuesta = json.dumps({"tokens": tokens, "errores": errores})
        self._enviar(respuesta.encode("utf-8"), "application/json; charset=utf-8")

    def _enviar(self, contenido, mime):
        self.send_response(200)
        self.send_header("Content-Type", mime)
        self.send_header("Content-Length", str(len(contenido)))
        self.end_headers()
        self.wfile.write(contenido)


if __name__ == "__main__":
    if not LEXER.exists():
        print(f"No se encontro el lexer en {LEXER}")
        print("Compilalo primero. En Windows:")
        print("  flex -o src/lex.yy.c src/lexer.l")
        print("  gcc -o lexer.exe src/lex.yy.c")
        exit(1)

    url = f"http://localhost:{PUERTO}"
    print(f"Servidor corriendo en {url}")
    print("Presiona Ctrl+C para detener")
    webbrowser.open(url)
    HTTPServer(("localhost", PUERTO), Servidor).serve_forever()
