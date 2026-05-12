-- Remove Gitea database and role. Destroys all Gitea data.
--
-- Run as a Postgres superuser:
--   psql -U postgres -h db.example.com -f teardown.sql

\set ON_ERROR_STOP on

REVOKE CONNECT ON DATABASE gitea FROM PUBLIC;
SELECT pg_terminate_backend(pid)
  FROM pg_stat_activity
 WHERE datname = 'gitea' AND pid <> pg_backend_pid();

DROP DATABASE IF EXISTS gitea;
DROP ROLE     IF EXISTS gitea;
