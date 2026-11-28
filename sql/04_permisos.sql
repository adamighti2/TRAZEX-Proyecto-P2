\set ON_ERROR_STOP on
\getenv app_password TRAZEX_APP_PASSWORD
SELECT 'CREATE ROLE trazex_app LOGIN' WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='trazex_app') \gexec
ALTER ROLE trazex_app PASSWORD :'app_password';
GRANT CONNECT ON DATABASE trazex TO trazex_app;
GRANT USAGE ON SCHEMA trazex TO trazex_app;
GRANT SELECT ON trazex.cliente TO trazex_app;
GRANT EXECUTE ON FUNCTION trazex.registrar_cliente(text,text,text) TO trazex_app;
