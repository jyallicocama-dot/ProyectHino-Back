-- Seed data (Postgres / Neon)
-- Ejecuta este archivo DESPUÉS de Script.sql

-- =========================
-- VEHICLES
-- =========================
INSERT INTO vehicles (id, modelo, tipo, categoria, precio, capacidad, motor, anio, estado, stock, imagen_url, descripcion)
VALUES
  (1, 'HINO Serie 300', 'camion', 'Ligero', 45000.00, '3.5 - 5 toneladas', '4.0L Diesel', 2025, 'disponible', 8, '/hino-300-series-white-truck.jpg', 'Camión ligero para reparto urbano.'),
  (2, 'HINO Serie 500', 'camion', 'Mediano', 75000.00, '8 - 12 toneladas', '7.7L Diesel', 2025, 'disponible', 12, '/hino-500-series-red-truck.jpg', 'Camión mediano para carga general.'),
  (3, 'HINO Serie 700', 'camion', 'Pesado', 120000.00, '15 - 25 toneladas', '13.0L Diesel', 2025, 'disponible', 5, '/hino-700-series-heavy-duty-truck.jpg', 'Camión pesado para transporte de larga distancia.'),
  (4, 'HINO AK Bus Urbano', 'bus', 'Urbano', 95000.00, '40 - 50 pasajeros', '7.7L Diesel', 2025, 'disponible', 6, '/hino-urban-bus-white.jpg', 'Bus urbano para transporte público.'),
  (5, 'HINO FC Bus Interurbano', 'bus', 'Interurbano', 135000.00, '45 - 55 pasajeros', '8.9L Diesel', 2025, 'reservado', 3, '/hino-intercity-bus-red.jpg', 'Bus interurbano para rutas largas.')
ON CONFLICT (id) DO NOTHING;

-- =========================
-- USERS
-- Nota: password_hash aquí es un placeholder. Cambia los passwords desde tu UI o define tu hashing real.
-- =========================
INSERT INTO users (id, nombre, email, telefono, rol, especialidad, estado, ventas, fecha_ingreso, avatar_url, password_hash)
VALUES
  (1, 'Ana Torres', 'ana.torres@hino.com.pe', '+51 999 555 444', 'admin', 'Administración', 'activo', 0, '2019-08-05', NULL, 'AnaAdmin123'),
  (2, 'Luis Valle', 'luis.valle@hino.com.pe', '+51 999 444 333', 'admin', 'Gerencia de Ventas', 'activo', 0, '2018-05-12', NULL, 'LuisAdmin123'),
  (3, 'Carlos Mendoza', 'carlos.mendoza@hino.com.pe', '+51 999 888 777', 'asesor', 'Camiones Pesados', 'activo', 150, '2020-03-15', NULL, 'Carlos123'),
  (4, 'María González', 'maria.gonzalez@hino.com.pe', '+51 999 777 666', 'asesor', 'Buses Urbanos', 'activo', 120, '2021-06-20', NULL, 'Maria456'),
  (5, 'Roberto Silva', 'roberto.silva@hino.com.pe', '+51 999 666 555', 'asesor', 'Camiones Ligeros', 'activo', 95, '2022-01-10', NULL, 'Roberto789')
ON CONFLICT (id) DO NOTHING;

-- =========================
-- NOTICIAS
-- =========================
INSERT INTO noticias (id, titulo, slug, resumen, contenido, tipo, estado, publish_at, orden_prioridad)
VALUES
  (1, 'Nueva Serie 500', 'nueva-serie-500', 'Conoce la nueva Serie 500.', 'Contenido de ejemplo para la noticia de Serie 500.', 'lanzamientos', 'ACTIVE', NOW(), 10),
  (2, 'Promoción de mantenimiento', 'promo-mantenimiento', 'Promo por tiempo limitado.', 'Contenido de ejemplo para promoción de mantenimiento.', 'promocion', 'ACTIVE', NOW(), 5)
ON CONFLICT (id) DO NOTHING;

-- Imagen de ejemplo (data BYTEA no puede ser NULL)
INSERT INTO noticia_imagen (id, noticia_id, file_name, content_type, data, file_size, orden, is_cover)
VALUES
  (1, 1, 'cover.jpg', 'image/jpeg', decode('', 'hex'), 0, 0, TRUE)
ON CONFLICT (id) DO NOTHING;

-- =========================
-- COTIZACIONES
-- =========================
INSERT INTO cotizaciones (id, cliente_nombre, cliente_email, cliente_telefono, empresa, estado, prioridad, status, asesor_asignado_id)
VALUES
  (1, 'Juan Pérez', 'juan.perez@transportes.com', '+51 999 111 222', 'Transportes Lima SAC', 'pendiente', 'alta', 'activo', 3),
  (2, 'Ana Martínez', 'ana@transporte.com', '+51 999 444 555', 'Transporte Nacional', 'en-proceso', 'media', 'activo', 4)
ON CONFLICT (id) DO NOTHING;

INSERT INTO cotizacion_detalle (id, cotizacion_id, vehiculo_id, cantidad, precio_unitario, notas)
VALUES
  (1, 1, 3, 3, 120000.00, '3 unidades para carga pesada'),
  (2, 2, 4, 2, 95000.00, '2 buses urbanos')
ON CONFLICT (id) DO NOTHING;

-- =========================
-- MAINTENANCE
-- =========================
INSERT INTO maintenance (id, vehicle_id, user_id, tipo, descripcion, fecha_programada, fecha_realizada, costo, estado, observaciones)
VALUES
  (1, 2, 1, 'preventivo', 'Mantenimiento preventivo programado', CURRENT_DATE + INTERVAL '3 days', NULL, 0, 'pendiente', 'Revisar frenos y aceite'),
  (2, 5, 1, 'correctivo', 'Revisión de sistema eléctrico', CURRENT_DATE + INTERVAL '1 days', NULL, 0, 'en-proceso', 'Diagnóstico inicial')
ON CONFLICT (id) DO NOTHING;

-- =========================
-- CONTACT MESSAGES
-- =========================
INSERT INTO contact_messages (id, name, email, phone, subject, message, status)
VALUES
  (1, 'Cliente Demo', 'cliente.demo@email.com', '+51 900 000 000', 'Información', 'Quiero más información sobre la Serie 500.', 'PENDING')
ON CONFLICT (id) DO NOTHING;

-- =========================
-- NOTIFICATIONS (audit-log schema)
-- =========================
INSERT INTO notifications (id, entity, entity_id, action, description, actor_id, actor_email, is_read)
VALUES
  (1, 'vehicles', 1, 'CREATE', 'Vehículo creado: HINO Serie 300', 1, 'ana.torres@hino.com.pe', FALSE),
  (2, 'cotizaciones', 1, 'CREATE', 'Cotización creada: id=1', 3, 'carlos.mendoza@hino.com.pe', FALSE),
  (3, 'maintenance', 1, 'CREATE', 'Mantenimiento creado: Mantenimiento preventivo programado', 1, 'ana.torres@hino.com.pe', TRUE)
ON CONFLICT (id) DO NOTHING;

-- =========================
-- Ajustar secuencias a MAX(id) para evitar colisiones en próximos INSERT
-- =========================
SELECT setval(pg_get_serial_sequence('vehicles','id'), COALESCE((SELECT MAX(id) FROM vehicles), 1));
SELECT setval(pg_get_serial_sequence('users','id'), COALESCE((SELECT MAX(id) FROM users), 1));
SELECT setval(pg_get_serial_sequence('noticias','id'), COALESCE((SELECT MAX(id) FROM noticias), 1));
SELECT setval(pg_get_serial_sequence('noticia_imagen','id'), COALESCE((SELECT MAX(id) FROM noticia_imagen), 1));
SELECT setval(pg_get_serial_sequence('cotizaciones','id'), COALESCE((SELECT MAX(id) FROM cotizaciones), 1));
SELECT setval(pg_get_serial_sequence('cotizacion_detalle','id'), COALESCE((SELECT MAX(id) FROM cotizacion_detalle), 1));
SELECT setval(pg_get_serial_sequence('maintenance','id'), COALESCE((SELECT MAX(id) FROM maintenance), 1));
SELECT setval(pg_get_serial_sequence('contact_messages','id'), COALESCE((SELECT MAX(id) FROM contact_messages), 1));
SELECT setval(pg_get_serial_sequence('notifications','id'), COALESCE((SELECT MAX(id) FROM notifications), 1));
