-- Provision Gitea database and role on PostgreSQL.
--
-- Run as a Postgres superuser:
--   psql -U postgres -h db.example.com \
--        -v gitea_password="'changeme'" \
--        -f setup.sql
--
-- Note the double quoting on -v: outer "" for shell, inner '' for SQL literal.

\set ON_ERROR_STOP on

CREATE ROLE gitea WITH LOGIN PASSWORD :gitea_password;

CREATE DATABASE gitea
    WITH OWNER     = gitea
         ENCODING  = 'UTF8'
         LC_COLLATE = 'C'
         LC_CTYPE   = 'C'
         TEMPLATE   = template0;

GRANT ALL PRIVILEGES ON DATABASE gitea TO gitea;

\connect gitea
GRANT ALL ON SCHEMA public TO gitea;
ALTER SCHEMA public OWNER TO gitea;
