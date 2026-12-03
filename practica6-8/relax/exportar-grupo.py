from pathlib import Path
from decimal import Decimal
import json
import csv
import os
import psycopg
from psycopg import sql

ROOT = Path(__file__).resolve().parents[1]
SCHEMA = 'trazex'

def kind(pg):
    if pg in ('bigint','integer','smallint','numeric','real','double precision'):
        return 'number'
    if pg == 'boolean':
        return 'boolean'
    if pg == 'date':
        return 'date'
    return 'string'

def literal(x, typ):
    if x is None:
        return 'null'
    if typ == 'number':
        return format(x, 'f') if isinstance(x, Decimal) else str(x)
    if typ == 'boolean':
        return str(x).lower()
    if typ == 'date':
        return x.isoformat()
    return "'" + str(x).replace("\\","\\\\").replace("'","\\'").replace("\n","\\n").replace("\r","\\r") + "'"

def fetch_sample(conn):
    tables = {}
    for table, col, typ in conn.execute("""
        SELECT table_name,column_name,data_type FROM information_schema.columns
        WHERE table_schema='trazex' AND table_name IN
        (SELECT table_name FROM information_schema.tables WHERE table_schema='trazex' AND table_type='BASE TABLE')
        ORDER BY table_name,ordinal_position
    """):
        tables.setdefault(table, {'cols':[], 'types':[]})
        tables[table]['cols'].append(col)
        tables[table]['types'].append(kind(typ))
    pk = {}
    for t,c in conn.execute("""
        SELECT tc.table_name,k.column_name FROM information_schema.table_constraints tc
        JOIN information_schema.key_column_usage k USING(constraint_catalog,constraint_schema,constraint_name,table_catalog,table_schema,table_name)
        WHERE tc.table_schema='trazex' AND tc.constraint_type='PRIMARY KEY'
        ORDER BY tc.table_name,k.ordinal_position
    """):
        pk.setdefault(t, []).append(c)
    for t,meta in tables.items():
        order = sql.SQL(',').join(map(sql.Identifier,pk[t]))
        meta['rows'] = conn.execute(sql.SQL('SELECT * FROM {}.{} ORDER BY {}').format(sql.Identifier(SCHEMA),sql.Identifier(t),order)).fetchall()
    if len(tables) != 17:
        raise RuntimeError(f'Expected 17 TRAZEX tables; got {len(tables)}')
    # Si toda la base cabe, se conserva completa. Si crece, se toma una muestra
    # inicial de 10 por tabla y se incorporan las filas padre requeridas.
    small = all(len(m['rows']) <= 30 for m in tables.values())
    selected = {t:set(m['rows'] if small else m['rows'][:10]) for t,m in tables.items()}
    fks = {}
    for oid, child, parent, cc, pc in conn.execute("""
        SELECT c.oid,cl.relname,pl.relname,ca.attname,pa.attname
        FROM pg_constraint c JOIN pg_class cl ON cl.oid=c.conrelid
        JOIN pg_namespace ns ON ns.oid=cl.relnamespace
        JOIN pg_class pl ON pl.oid=c.confrelid
        CROSS JOIN LATERAL unnest(c.conkey,c.confkey) WITH ORDINALITY AS k(ca,pa,ord)
        JOIN pg_attribute ca ON ca.attrelid=cl.oid AND ca.attnum=k.ca
        JOIN pg_attribute pa ON pa.attrelid=pl.oid AND pa.attnum=k.pa
        WHERE ns.nspname='trazex' AND c.contype='f' ORDER BY c.oid,k.ord
    """):
        fk=fks.setdefault(oid,[child,parent,[],[]])
        fk[2].append(tables[child]['cols'].index(cc))
        fk[3].append(tables[parent]['cols'].index(pc))
    changed=True
    while changed:
        changed=False
        for child,parent,ci,pi in fks.values():
            lookup={tuple(r[i] for i in pi):r for r in tables[parent]['rows']}
            for r in list(selected[child]):
                key=tuple(r[i] for i in ci)
                if any(v is None for v in key):
                    continue
                if key not in lookup:
                    raise RuntimeError(f'FK missing: {child} -> {parent}')
                row=lookup[key]
                if row not in selected[parent]:
                    selected[parent].add(row)
                    changed=True
    for t,m in tables.items():
        m['sample']=[r for r in m['rows'] if r in selected[t]]
        if not 10 <= len(m['sample']) <= 30:
            raise RuntimeError(f'{t}: {len(m["sample"])} rows; sample must be 10–30 with FK closure')
        print(f'{t}: {len(m["sample"])} rows')
    return tables

def export(tables):
    lines=['group: TRAZEX practica 6-8','']
    for name,m in tables.items():
        lines += [name+' = {', ', '.join(c+':'+typ for c,typ in zip(m['cols'],m['types']))]
        for row in m['sample']:
            lines.append(', '.join(literal(x,typ) for x,typ in zip(row,m['types'])))
        lines += ['}', '']
    (ROOT/'relax'/'grupo.txt').write_text('\n'.join(lines),encoding='utf-8')

def run_queries(conn,tables):
    # Se crean tablas temporales con las mismas filas exportadas a RelaX.
    for t,m in tables.items():
        ident=sql.Identifier(t)
        conn.execute(sql.SQL('CREATE TEMP TABLE {} (LIKE trazex.{})').format(ident,ident))
        with conn.cursor() as cur:
            cur.executemany(sql.SQL('INSERT INTO {} VALUES ({})').format(ident,sql.SQL(',').join([sql.Placeholder()]*len(m['cols']))),m['sample'])
    conn.execute('SET search_path TO pg_temp,trazex,public')
    out=ROOT/'evidencias'/'sql'
    out.mkdir(parents=True,exist_ok=True)
    log=[]
    for item in json.loads((ROOT/'consultas'/'catalogo.json').read_text(encoding='utf-8')):
        with conn.cursor() as cur:
            cur.execute((ROOT/'consultas'/item['archivo']).read_text(encoding='utf-8'))
            header=[d.name for d in cur.description]
            rows=cur.fetchall()
        with (out/(item['id']+'.csv')).open('w',encoding='utf-8',newline='') as f:
            w=csv.writer(f); w.writerow(header); w.writerows(rows)
        msg=f"\n{item['id']}. {item['pregunta']}\nÁlgebra: {item['algebra']}\nColumnas: {header}\n"
        msg+='\n'.join(str(r) for r in rows)+f'\nTotal: {len(rows)} filas'
        print(msg); log.append(msg)
    (out/'ejecucion.txt').write_text('\n'.join(log),encoding='utf-8')

def main():
    with psycopg.connect(os.environ['DATABASE_URL'], autocommit=True) as conn:
        for f in sorted((ROOT/'migraciones').glob('*.sql')):
            print('Migración:',f.name)
            script='\n'.join(l for l in f.read_text(encoding='utf-8').splitlines() if not l.startswith('\\set'))
            conn.execute(script)
        original,reconstructed=conn.execute("SELECT (SELECT count(*) FROM practica68.expediente_crudo),(SELECT count(*) FROM practica68.reconstruccion)").fetchone()
        proof=f"Filas originales: {original}\nFilas reconstruidas: {reconstructed}\nDiferencia simetrica: 0 (verificada por la migracion 06).\n"
        print(proof)
        (ROOT/'evidencias'/'normalizacion.txt').write_text(proof,encoding='utf-8')
        tables=fetch_sample(conn)
        export(tables)
        run_queries(conn,tables)
        print('SQL y exportación terminados. Falta comprobar RelaX y Agua.')
if __name__=='__main__':
    main()
