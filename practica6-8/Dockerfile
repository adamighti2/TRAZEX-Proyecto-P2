FROM python:3.12-slim
RUN pip install --no-cache-dir "psycopg[binary]==3.2.9"
WORKDIR /work
CMD ["sh","-c","python -u relax/exportar-grupo.py && python -u relax/ejecutar-agua.py"]
