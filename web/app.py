import os,json,re
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import psycopg
from psycopg.rows import dict_row

def connect():
    return psycopg.connect(host=os.environ['DB_HOST'],dbname=os.environ['DB_NAME'],user=os.environ['DB_USER'],password=os.environ['DB_PASSWORD'],connect_timeout=5,row_factory=dict_row)
class Handler(BaseHTTPRequestHandler):
    def send(self,body,status=200,mime='application/json; charset=utf-8'):
        if not isinstance(body,bytes): body=json.dumps(body,ensure_ascii=False).encode()
        self.send_response(status); self.send_header('Content-Type',mime); self.send_header('Content-Length',str(len(body))); self.send_header('Cache-Control','no-store');self.end_headers();self.wfile.write(body)
    def do_GET(self):
        if self.path=='/': return self.send(Path('index.html').read_bytes(),mime='text/html; charset=utf-8')
        if self.path=='/api/clientes':
            try:
                with connect() as c: rows=c.execute('SELECT id_cliente,rfc,razon_social,correo FROM trazex.cliente ORDER BY id_cliente DESC LIMIT 30').fetchall()
                return self.send(rows)
            except psycopg.Error: return self.send({'error':'No se pudo consultar PostgreSQL'},503)
        return self.send({'error':'Ruta inexistente'},404)
    def do_POST(self):
        if self.path!='/api/clientes': return self.send({'error':'Ruta inexistente'},404)
        try:
            length=int(self.headers.get('Content-Length','0'))
            if not 0<length<=10000: raise ValueError()
            d=json.loads(self.rfile.read(length)); rfc=d['rfc'].strip().upper(); razon=d['razon_social'].strip(); correo=d.get('correo','').strip().lower()
            if not re.fullmatch(r'[A-ZÑ&]{3,4}[0-9]{6}[A-Z0-9]{3}',rfc) or not razon or len(razon)>200 or len(correo)>254: raise ValueError()
        except (ValueError,KeyError,TypeError,AttributeError): return self.send({'error':'Verifica RFC y razón social.'},400)
        try:
            with connect() as c: row=c.execute('SELECT trazex.registrar_cliente(%s,%s,%s) AS id_cliente',(rfc,razon,correo)).fetchone()
            return self.send({'id_cliente':row['id_cliente'],'rfc':rfc,'razon_social':razon,'correo':correo or None},201)
        except psycopg.errors.UniqueViolation: return self.send({'error':'El RFC ya está registrado.'},409)
        except psycopg.Error: return self.send({'error':'PostgreSQL rechazó el registro o no está disponible.'},400)
ThreadingHTTPServer(('0.0.0.0',8000),Handler).serve_forever()
