-- Migration: create noticias and noticia_imagenes
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'noticia_tipo') THEN
    CREATE TYPE noticia_tipo AS ENUM ('promocion', 'descuentos', 'lanzamientos', 'testimonios');
  END IF;
END$$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'noticia_estado') THEN
    CREATE TYPE noticia_estado AS ENUM ('ACTIVE', 'INACTIVE');
  END IF;
END$$;

CREATE TABLE IF NOT EXISTS noticias (
  id BIGSERIAL PRIMARY KEY,
  titulo VARCHAR(255) NOT NULL,
  slug VARCHAR(255) UNIQUE,
  resumen VARCHAR(512),
  contenido TEXT,
  tipo noticia_tipo NOT NULL,
  estado noticia_estado NOT NULL DEFAULT 'ACTIVE',
  publish_at TIMESTAMPTZ NULL,
  orden_prioridad INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NULL
);

CREATE INDEX IF NOT EXISTS idx_noticias_tipo ON noticias(tipo);
CREATE INDEX IF NOT EXISTS idx_noticias_estado ON noticias(estado);
CREATE INDEX IF NOT EXISTS idx_noticias_publish_at ON noticias(publish_at);

CREATE TABLE IF NOT EXISTS noticia_imagen (
  id BIGSERIAL PRIMARY KEY,
  noticia_id BIGINT NOT NULL REFERENCES noticias(id) ON DELETE CASCADE,
  file_name VARCHAR(255) NOT NULL,
  content_type VARCHAR(100),
  data BYTEA NOT NULL,
  file_size BIGINT,
  orden INTEGER NOT NULL DEFAULT 0,
  is_cover BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_noticia_imagen_noticia ON noticia_imagen(noticia_id, orden);

-- Hino Connect Database Schema (coherente con el backend actual)

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'vehicle_type') THEN
    CREATE TYPE vehicle_type AS ENUM ('camion', 'bus');
  END IF;
END$$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'vehicle_status') THEN
    CREATE TYPE vehicle_status AS ENUM ('disponible', 'reservado', 'vendido');
  END IF;
END$$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'user_role') THEN
    CREATE TYPE user_role AS ENUM ('asesor', 'admin', 'mecanico', 'supervisor');
  END IF;
END$$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'user_status') THEN
    CREATE TYPE user_status AS ENUM ('activo', 'inactivo');
  END IF;
END$$;

CREATE TABLE IF NOT EXISTS vehicles (
    id SERIAL PRIMARY KEY,
    modelo VARCHAR(255) NOT NULL,
    tipo vehicle_type NOT NULL,
    categoria VARCHAR(100) NOT NULL,
    precio DECIMAL(12, 2) NOT NULL,
    capacidad VARCHAR(100) NOT NULL,
    motor VARCHAR(100) NOT NULL,
    anio INTEGER NOT NULL,
    estado vehicle_status NOT NULL DEFAULT 'disponible',
    stock INTEGER NOT NULL DEFAULT 1,
    imagen_url VARCHAR(500),
    descripcion TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_vehicles_tipo ON vehicles(tipo);
CREATE INDEX IF NOT EXISTS idx_vehicles_estado ON vehicles(estado);
CREATE INDEX IF NOT EXISTS idx_vehicles_categoria ON vehicles(categoria);

CREATE TABLE IF NOT EXISTS users (
    id BIGSERIAL PRIMARY KEY,
    nombre VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    telefono VARCHAR(20),
    rol user_role NOT NULL,
    especialidad VARCHAR(100),
    estado user_status NOT NULL DEFAULT 'activo',
    ventas INTEGER NOT NULL DEFAULT 0,
    fecha_ingreso DATE NOT NULL DEFAULT CURRENT_DATE,
    avatar_url VARCHAR(500),
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_users_rol ON users(rol);
CREATE INDEX IF NOT EXISTS idx_users_estado ON users(estado);
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);

CREATE TABLE IF NOT EXISTS maintenance (
    id SERIAL PRIMARY KEY,
    vehicle_id INTEGER,
    user_id INTEGER,
    tipo VARCHAR(100),
    descripcion TEXT,
    fecha_programada DATE,
    fecha_realizada DATE,
    costo DECIMAL(12, 2),
    estado VARCHAR(50) NOT NULL DEFAULT 'pendiente',
    observaciones TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT maintenance_vehicle_fkey FOREIGN KEY (vehicle_id) REFERENCES vehicles(id),
    CONSTRAINT maintenance_user_fkey FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE INDEX IF NOT EXISTS idx_maintenance_vehicle_id ON maintenance(vehicle_id);
CREATE INDEX IF NOT EXISTS idx_maintenance_user_id ON maintenance(user_id);
CREATE INDEX IF NOT EXISTS idx_maintenance_estado ON maintenance(estado);
CREATE INDEX IF NOT EXISTS idx_maintenance_fecha_programada ON maintenance(fecha_programada);

CREATE TABLE IF NOT EXISTS cotizaciones (
    id SERIAL PRIMARY KEY,
    cliente_nombre VARCHAR(255),
    cliente_email VARCHAR(255),
    cliente_telefono VARCHAR(50),
    empresa VARCHAR(255),
    estado VARCHAR(50) NOT NULL DEFAULT 'pendiente',
    prioridad VARCHAR(50) NOT NULL DEFAULT 'media',
    status VARCHAR(50) NOT NULL DEFAULT 'activo',
    asesor_asignado_id INTEGER,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT cotizaciones_asesor_fkey FOREIGN KEY (asesor_asignado_id) REFERENCES users(id)
);

CREATE INDEX IF NOT EXISTS idx_cotizaciones_estado ON cotizaciones(estado);
CREATE INDEX IF NOT EXISTS idx_cotizaciones_prioridad ON cotizaciones(prioridad);
CREATE INDEX IF NOT EXISTS idx_cotizaciones_asesor ON cotizaciones(asesor_asignado_id);

CREATE TABLE IF NOT EXISTS cotizacion_detalle (
    id SERIAL PRIMARY KEY,
    cotizacion_id INTEGER NOT NULL,
    vehiculo_id INTEGER,
    cantidad INTEGER NOT NULL DEFAULT 1,
    precio_unitario DECIMAL(12, 2) NOT NULL DEFAULT 0,
    notas TEXT,
    subtotal DECIMAL(12, 2) GENERATED ALWAYS AS (cantidad * precio_unitario) STORED,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT cotizacion_detalle_cotizacion_fkey FOREIGN KEY (cotizacion_id) REFERENCES cotizaciones(id) ON DELETE CASCADE,
    CONSTRAINT cotizacion_detalle_vehiculo_fkey FOREIGN KEY (vehiculo_id) REFERENCES vehicles(id)
);

CREATE INDEX IF NOT EXISTS idx_cotizacion_detalle_cotizacion_id ON cotizacion_detalle(cotizacion_id);
CREATE INDEX IF NOT EXISTS idx_cotizacion_detalle_vehiculo_id ON cotizacion_detalle(vehiculo_id);

CREATE TABLE IF NOT EXISTS contact_messages (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL,
    phone VARCHAR(50) NOT NULL,
    subject VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    status VARCHAR(50) NOT NULL DEFAULT 'PENDING',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_contact_messages_status ON contact_messages(status);
CREATE INDEX IF NOT EXISTS idx_contact_messages_created_at ON contact_messages(created_at);

CREATE TABLE IF NOT EXISTS notifications (
    id BIGSERIAL PRIMARY KEY,
    entity TEXT NOT NULL,
    entity_id BIGINT,
    action TEXT NOT NULL,
    description TEXT,
    actor_id BIGINT,
    actor_email TEXT,
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_notifications_entity_created_at ON notifications(entity, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_notifications_actor_id ON notifications(actor_id);
CREATE INDEX IF NOT EXISTS idx_notifications_is_read ON notifications(is_read);