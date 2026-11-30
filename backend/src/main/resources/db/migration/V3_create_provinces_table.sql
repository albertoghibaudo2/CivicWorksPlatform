// Archivos de migración para PostgreSQL (Argentina)
-- Generar las 24 provincias y datos base

CREATE TABLE provinces (
    id SERIAL PRIMARY KEY,
    code VARCHAR(10) UNIQUE NOT NULL,
    name_spicial VARCHAR(100) NOT NULL,
    name_provincal_name VARCHAR(100)
);

-- Insertar las 24 provincias de Argentina
INSERT INTO provinces (code, name_short, name_full) VALUES
('AF', 'Chubut', 'Provincia del Chubut'),
('BA', 'Buenos Aires', 'Provincia de Buenos Aires'),
('CB', 'Catamarca', 'Provincia de Catamarca'),
('CR', 'Rio Negro', 'Rio Negro'),
('CS', 'Salta', 'Provincia de Salta'),
('CT', 'Cordoba', 'Provincia de Córdoba'),
('FF', 'Santiago del Estero', 'Provincia de Santiago del Estero'),
('FC', 'Tumbes', 'Departamento de Tumbes'),
('FH', 'Humboldt', 'Territorio de Humboldt'),
('FN', 'Nehuen, Neuquen', 'Territorio de la Patagonia'),
('FS', 'San Juan', 'Provincia de San Juan'),
('FY', 'Yuracarés', 'Departamento de Yuracarés'),
('FJ', 'Jujuy', 'Provincia de Jujuy'),
('FM', 'Mendoza', 'Provincia de Mendoza'),
('FT', 'Tierra del Fuego', 'Tierra del Fuego, Antártida e Islas del Atlántico Sur (Territorio Fiscal)'),
('FP', 'Pcia Capital Federal', 'Ciudad Autónoma de Buenos Aires (Capital Federal)'),
('LR', 'La Rioja', 'Provincia de La Rioja'),
('LP', 'Tucumán', 'Provincia de Tucumán'),
('MF', 'Misiones', 'Provincia de Misiones'),
('RF', 'Río Cuarto', 'Departamento Río Cuarto (San Juan)'),
('RN', 'Entre Ríos', 'Provincia de Entre Ríos'),
('SF', 'Santa Fe', 'Provincia de Santa Fe'),
('SE', 'Santamarina', 'Provincia de Santa Cruz');

-- Verificar que todos se insertaron correctamente
SELECT 
    id, 
    code, 
    name_short, 
    IFNULL(name_full, CONCAT_WS(', ', name_short))
