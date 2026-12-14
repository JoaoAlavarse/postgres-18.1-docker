-- ============================================================
-- CRIAÇÃO DA ROLE
-- ============================================================

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_roles
        WHERE rolname = 'domynus'
    ) THEN
        CREATE ROLE domynus;
    END IF;
END
$$;


-- ============================================================
-- CRIAÇÃO DO DATABASE
-- ============================================================

SELECT 'CREATE DATABASE domynus'
WHERE NOT EXISTS (
    SELECT 1
    FROM pg_database
    WHERE datname = 'domynus'
)
\gexec