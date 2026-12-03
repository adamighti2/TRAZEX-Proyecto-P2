FROM python:3.12-slim
RUN pip install --no-cache-dir "psycopg[binary]==3.2.9"
WORKDIR /work
CMD ["python","-u","relax/exportar-grupo.py"]
