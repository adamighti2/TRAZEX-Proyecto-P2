"""Captura y cotejo con el navegador real de RelaX. No simula su interfaz."""
from pathlib import Path
from collections import Counter
from decimal import Decimal, InvalidOperation
import csv
import json
import re
import sys
from playwright.sync_api import sync_playwright

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'evidencias'/'relax'
OUT.mkdir(parents=True,exist_ok=True)
URL='https://relax.mad.uom.gr/calc.htm?lang=en'

def norm(value):
    v=value.strip()
    if v.lower() in ('null','none',''):
        return ''
    try:
        return str(Decimal(v).normalize())
    except InvalidOperation:
        return v

def counter(rows):
    return Counter(tuple(norm(x) for x in r) for r in rows)

def click_text(page, pattern):
    elements=page.get_by_text(re.compile(pattern,re.I)).filter(visible=True)
    elements.first.wait_for(timeout=15000)
    elements.first.click()

def edit(page,value):
    editor=page.locator('.CodeMirror:visible').first
    editor.wait_for(timeout=15000)
    editor.evaluate('(el,value)=>{el.CodeMirror.setValue(value);el.CodeMirror.refresh();}',value)

def candidates(page,expected,width):
    items=[]
    for t in page.locator('table:visible').all():
        rows=[]
        for tr in t.locator('tbody tr:visible').all():
            cells=tr.locator('td:visible').all_inner_texts()
            if len(cells)==width:
                rows.append(cells)
        c=counter(rows)
        if c and not c-expected:
            items.append((len(rows),c,t))
    return max(items,key=lambda x:x[0]) if items else None

def main():
    group=(ROOT/'relax'/'grupo.txt').read_text(encoding='utf-8')
    items=json.loads((ROOT/'consultas'/'catalogo.json').read_text(encoding='utf-8'))
    status=[]
    with sync_playwright() as pw:
        browser=pw.chromium.launch(headless=True)
        page=browser.new_page(viewport={'width':1600,'height':1250},accept_downloads=True)
        try:
            page.goto(URL,wait_until='networkidle',timeout=60000)
            page.wait_for_timeout(2500)
            if page.get_by_text('End tour',exact=True).count():
                page.get_by_text('End tour',exact=True).click()
            click_text(page,r'^Group Editor
            edit(page,group)
            click_text(page,r'\bpreview\b')
            click_text(page,r'Use group in editor')
            # Depending on the build, loading the group switches tabs automatically.
            click_text(page,r'^Relational Algebra$')
        except Exception as e:
            page.screenshot(path=str(OUT/'error-grupo.png'),full_page=True)
            (OUT/'error-dom.html').write_text(page.content(),encoding='utf-8')
            (OUT/'error-grupo.txt').write_text(page.locator('body').inner_text()+'\n'+str(e),encoding='utf-8')
            raise
        for item in items:
            id=item['id']
            with (ROOT/'evidencias'/'sql'/(id+'.csv')).open(encoding='utf-8',newline='') as f:
                rd=csv.reader(f); header=next(rd); expected=counter(list(rd))
            try:
                edit(page,item['algebra'])
                click_text(page,r'\bexecute query\b')
                page.wait_for_timeout(700)
                match=candidates(page,expected,len(header))
                if not match:
                    raise RuntimeError('No se encontro una tabla compatible con el resultado SQL.')
                _,seen,table=match
                page.screenshot(path=str(OUT/(id+'.png')),full_page=True)
                # The older UI paginates large results. Capture and compare each additional page.
                page_no=1
                while seen!=expected:
                    next_page=page.locator('.pagination:visible a:visible').filter(has_text=re.compile(r'^'+str(page_no+1)+r'$'))
                    if not next_page.count():
                        next_page=page.locator('.pagination:visible li:not(.disabled) a:visible').filter(has_text=re.compile(r'^(»|›|Next)$',re.I))
                    if not next_page.count() or page_no>=10:
                        raise RuntimeError('Faltan filas; no se encontró la página siguiente.')
                    next_page.first.click()
                    page.wait_for_timeout(400)
                    match=candidates(page,expected,len(header))
                    if not match:
                        raise RuntimeError('La pagina siguiente no coincide.')
                    _,rows,_=match
                    seen+=rows;page_no+=1
                    if seen-expected:
                        raise RuntimeError('Filas repetidas o diferentes a SQL.')
                    page.screenshot(path=str(OUT/(id+'-p'+str(page_no)+'.png')),full_page=True)
                status.append(f'{id}: OK, {sum(seen.values())} filas iguales a PostgreSQL.')
                print(status[-1],flush=True)
            except Exception as e:
                page.screenshot(path=str(OUT/('error-'+id+'.png')),full_page=True)
                (OUT/('error-'+id+'.txt')).write_text(str(e)+'\n'+page.locator('body').inner_text(),encoding='utf-8')
                status.append(f'{id}: PENDIENTE — {e}')
                print(status[-1],flush=True)
        browser.close()
    (OUT/'comparacion.txt').write_text('\n'.join(status)+'\n',encoding='utf-8')
    return 0 if all(': OK' in s for s in status) else 1
if __name__=='__main__':
    sys.exit(main())
)
            edit(page,group)
            click_text(page,r'^Preview(?: group)?$')
            click_text(page,r'Use group in editor')
            # Depending on the build, loading the group switches tabs automatically.
            click_text(page,r'^Relational Algebra$')
        except Exception as e:
            page.screenshot(path=str(OUT/'error-grupo.png'),full_page=True)
            (OUT/'error-grupo.txt').write_text(page.locator('body').inner_text()+'\n'+str(e),encoding='utf-8')
            raise
        for item in items:
            id=item['id']
            with (ROOT/'evidencias'/'sql'/(id+'.csv')).open(encoding='utf-8',newline='') as f:
                rd=csv.reader(f); header=next(rd); expected=counter(list(rd))
            try:
                edit(page,item['algebra'])
                click_text(page,r'^Execute query$')
                page.wait_for_timeout(700)
                match=candidates(page,expected,len(header))
                if not match:
                    raise RuntimeError('No se encontro una tabla compatible con el resultado SQL.')
                _,seen,table=match
                page.screenshot(path=str(OUT/(id+'.png')),full_page=True)
                # The older UI paginates large results. Capture and compare each additional page.
                page_no=1
                while seen!=expected:
                    next_page=page.locator('.pagination:visible a:visible').filter(has_text=re.compile(r'^'+str(page_no+1)+r'$'))
                    if not next_page.count():
                        next_page=page.locator('.pagination:visible li:not(.disabled) a:visible').filter(has_text=re.compile(r'^(»|›|Next)$',re.I))
                    if not next_page.count() or page_no>=10:
                        raise RuntimeError('Faltan filas; no se encontró la página siguiente.')
                    next_page.first.click()
                    page.wait_for_timeout(400)
                    match=candidates(page,expected,len(header))
                    if not match:
                        raise RuntimeError('La pagina siguiente no coincide.')
                    _,rows,_=match
                    seen+=rows;page_no+=1
                    if seen-expected:
                        raise RuntimeError('Filas repetidas o diferentes a SQL.')
                    page.screenshot(path=str(OUT/(id+'-p'+str(page_no)+'.png')),full_page=True)
                status.append(f'{id}: OK, {sum(seen.values())} filas iguales a PostgreSQL.')
                print(status[-1],flush=True)
            except Exception as e:
                page.screenshot(path=str(OUT/('error-'+id+'.png')),full_page=True)
                (OUT/('error-'+id+'.txt')).write_text(str(e)+'\n'+page.locator('body').inner_text(),encoding='utf-8')
                status.append(f'{id}: PENDIENTE — {e}')
                print(status[-1],flush=True)
        browser.close()
    (OUT/'comparacion.txt').write_text('\n'.join(status)+'\n',encoding='utf-8')
    return 0 if all(': OK' in s for s in status) else 1
if __name__=='__main__':
    sys.exit(main())
