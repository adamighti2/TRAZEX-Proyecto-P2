from pathlib import Path
from datetime import datetime, timezone
import os
import re
import csv

ROOT=Path(__file__).resolve().parents[1]
SQL=ROOT/'evidencias'/'sql'
RELAX=ROOT/'evidencias'/'relax'
comp=RELAX/'comparacion.txt'
status={}
if comp.exists():
    for line in comp.read_text(encoding='utf-8').splitlines():
        if ': OK' in line:
            status[line.split(':')[0]]=line
for path in [ROOT/'algebra.md', ROOT/'integrantes'/'adan-esparza.md']:
    md=path.read_text(encoding='utf-8')
    prefix='../' if path.parent.name=='integrantes' else ''
    for id in [f'{i:02d}' for i in range(1,17)]:
        f=SQL/(id+'.csv')
        if f.exists():
            with f.open(encoding='utf-8',newline='') as fd:
                count=max(0,sum(1 for _ in csv.reader(fd))-1)
            md=re.sub(r'Resultado PostgreSQL: \[CSV\]\([^\n]*?/'+id+r'\.csv\)[^\n]*',f'Resultado PostgreSQL: [CSV]({prefix}evidencias/sql/{id}.csv), {count} filas.',md)
        if id in status and (RELAX/(id+'.png')).exists():
            md=re.sub(r'Captura de RelaX:[^\n]*Guardar como '+id+r'\.png[^\n]*',f'Captura de RelaX: [árbol y resultado]({prefix}evidencias/relax/{id}.png). Cotejo: {status[id]}',md)
    path.write_text(md,encoding='utf-8')
agua=ROOT/'evidencias'/'agua'
water=all((agua/(x+'.csv')).exists() for x in ['09_sequia_zm','10_calidad_zm','14_vecinos_municipio'])
readme=ROOT.parent/'README.md'
s=readme.read_text(encoding='utf-8')
s=re.sub(r'\*\*Verification status:\*\*[^\n]*',f'**Verification status:** clean-clone GitHub Actions execution of the PostgreSQL migrations, 16 TRAZEX queries and RelaX export succeeded on {datetime.now(timezone.utc).isoformat(timespec="seconds")} (tested commit {os.environ.get("GITHUB_SHA","unknown")}, [run](https://github.com/adamighti2/TRAZEX-Proyecto-P2/actions/runs/{os.environ.get("GITHUB_RUN_ID","")})). {len(status)}/16 queries verified in RelaX. Water reproduction: {"passed" if water else "pending source snapshot"}. This is an individual project; independent human review, external team comparison, and multi-day contribution requirements are not claimed as met. ChatGPT was used substantially to prepare code and documentation; only actual executions count as evidence.',s)
readme.write_text(s,encoding='utf-8')
