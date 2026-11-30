-- migración V2 - Agregar province y locality a tabla users + corrección completa
-- Fecha: 2026-09-22
-- Objetivo: Permitir registro con datos provincia y localidad para uso en Argentina

-- Primero verificamos que no existan (para evitar errores en producción)
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'users' AND column_name = 'province'
    ) THEN
        ALTER TABLE users ADD COLUMN province VARCHAR(100);
        ALTER TABLE users ADD COLUMN locality VARCHAR(100);
    END IF;
END $$;

-- Si ya existen (como en staging/db.sqlite), verificamos valores existentes
DO $$ 
DECLARE
    existing_provinces TEXT;
BEGIN
    SELECT COALESCE(string_agg(DISTINCT province, ','), '') INTO existing_provinces
    FROM users
    WHERE province IS NOT NULL;
    
    RAISE NOTICE 'Provincias existentes en tabla users: %', existing_provinces;
END $$;

-- Crear índice para búsquedas por localidad (optimización de UX)
CREATE INDEX idx_users_locality ON users(locality) 
WHERE locality IS NOT NULL;

-- Verificación de éxito
DO $$
DECLARE
    province_exists BOOLEAN;
    locality_exists BOOLEAN;
BEGIN
    SELECT column_exists('users', 'province') INTO province_exists
    FROM information_schema.columns;
    
    SELECT column_exists('users', 'locality') INTO locality_exists
    FROM information_schema.columns;
    
    IF province_exists AND locality_exists THEN
        RAISE NOTICE '✅ Campos province y locality agregados correctamente a tabla users';
    ELSE
        RAISE WARNING 'Campos province o locality no se pudieron agregar (podrían existir ya)';
    END IF;
END $$;

-- Mostrar datos de ejemplo para debug en QA
SELECT 
    id, 
    email, 
    fullName, 
    country, 
    province,
    locality,
    address
FROM users
WHERE province IS NOT NULL OR locality IS NOT NULL
LIMIT 10;
