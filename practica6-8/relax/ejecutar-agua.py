from pathlib import Path
import os
import csv
import hashlib
import zipfile
import tempfile
import psycopg

ROOT=Path(__file__).resolve().parents[1]
DATA=ROOT/'agua-datos'
TABLES={
'dim_municipio':'cve_mun char(5) PRIMARY KEY,nom_mun text,nom_ent text,en_zm_ciudad_mexico boolean',
'dim_tiempo':'id_tiempo integer PRIMARY KEY,fecha date',
'dim_categoria_sequia':'id_categoria integer PRIMARY KEY,severidad integer',
'fact_sequia_municipio':'cve_mun char(5) REFERENCES dim_municipio, id_tiempo integer REFERENCES dim_tiempo,id_categoria integer REFERENCES dim_categoria_sequia, PRIMARY KEY(cve_mun,id_tiempo)',
'dim_sitio_calidad':'id_sitio integer PRIMARY KEY,clave_sitio text,tipo_agua text,nombre text,municipio text,latitud numeric,longitud numeric,periodo text,semaforo text,contaminantes text,cve_mun char(5) REFERENCES dim_municipio',
'puente_municipio_vecino':'cve_mun char(5) REFERENCES dim_municipio,cve_vecino char(5) REFERENCES dim_municipio,frontera_km numeric,PRIMARY KEY(cve_mun,cve_vecino)'
}
QUERIES=[
('09_sequia_zm',27531,'¿Qué severidad de sequía se registró por municipio y fecha?','π s.cve_mun,t.fecha,c.severidad (σ m.en_zm_ciudad_mexico=true (((s ⋈ s.id_tiempo=t.id_tiempo t) ⋈ s.id_categoria=c.id_categoria c) ⋈ s.cve_mun=m.cve_mun m))'),
('10_calidad_zm',133,'¿Qué sitios de calidad del agua tienen latitud conocida?','π s.id_sitio,s.clave_sitio,s.tipo_agua,s.nombre,s.municipio,s.latitud,s.longitud,s.periodo,s.semaforo,s.contaminantes (σ m.en_zm_ciudad_mexico=true ∧ s.latitud IS NOT NULL (s ⋈ s.cve_mun=m.cve_mun m))'),
('14_vecinos_municipio',326,'¿Qué municipios comparten frontera?','π v.cve_mun,m.nom_mun,m.nom_ent,v.cve_vecino,n.nom_mun→vecino,n.nom_ent→entidad_vecino,v.frontera_km ((v ⋈ v.cve_mun=m.cve_mun m) ⋈ v.cve_vecino=n.cve_mun n)')
]
def main():
    global DATA
    archive=DATA/'agua-datos.zip'
    temp=None
    if archive.exists():
        temp=tempfile.TemporaryDirectory()
        with zipfile.ZipFile(archive) as z:
            names=set(z.namelist())
            expected={t+'.csv' for t in TABLES}|{'SHA256SUMS.txt'}
            if names!=expected:
                raise RuntimeError('Unexpected ZIP members: '+str(names))
            for name in expected:
                (Path(temp.name)/name).write_bytes(z.read(name))
        DATA=Path(temp.name)
    if not all((DATA/(t+'.csv')).exists() for t in TABLES):
        print('PENDIENTE AGUA: ejecutar exportar-agua.ps1 sobre la base anterior; no se inventan resultados.')
        if os.environ.get('P68_REQUIRE_AGUA')=='1':
            raise SystemExit(1)
        return
    hashes={name:digest for digest,name in (line.strip().split(maxsplit=1) for line in (DATA/'SHA256SUMS.txt').read_text().splitlines() if line.strip())}
    for t in TABLES:
        file=DATA/(t+'.csv')
        if hashlib.sha256(file.read_bytes()).hexdigest()!=hashes[file.name]:
            raise RuntimeError('Hash distinto: '+file.name)
    with psycopg.connect(os.environ['DATABASE_URL'],autocommit=True) as c:
        if not c.execute("SELECT 1 FROM pg_database WHERE datname='agua_practica68'").fetchone():
            c.execute('CREATE DATABASE agua_practica68')
    out=ROOT/'evidencias'/'agua'
    out.mkdir(parents=True,exist_ok=True)
    with psycopg.connect(os.environ['DATABASE_URL'],dbname='agua_practica68',autocommit=True) as c:
        for t,ddl in TABLES.items():
            c.execute(f'CREATE TEMP TABLE {t} ({ddl})')
            with c.cursor() as cur, (DATA/(t+'.csv')).open('rb') as f:
                with cur.copy(f'COPY {t} FROM STDIN WITH CSV HEADER') as cp:
                    while data:=f.read(65536):
                        cp.write(data)
        for name,expected,question,algebra in QUERIES:
            q=(Path('/agua')/'consultas'/(name+'.sql')).read_text(encoding='utf-8')
            cur=c.execute(q); rows=cur.fetchall()
            header=[d.name for d in cur.description]
            print(question+'\n'+algebra)
            print('Total:',len(rows),'filas. Primeras tres:',rows[:3])
            with (out/(name+'.csv')).open('w',encoding='utf-8',newline='') as f:
                w=csv.writer(f); w.writerow(header); w.writerows(rows)
            if len(rows)!=expected:
                raise RuntimeError(f'{name}: {len(rows)} vs {expected} filas de la ejecución anterior')
    print('Las tres consultas de Agua coinciden en conteo con la ejecución anterior.')
if __name__=='__main__':
    main()
