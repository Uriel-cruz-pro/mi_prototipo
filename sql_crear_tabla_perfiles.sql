-- ============================================
-- 📋 TABLA: perfiles
-- Ejecutar este SQL en Supabase → SQL Editor
-- ============================================

CREATE TABLE IF NOT EXISTS perfiles (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  telefono text DEFAULT '',
  direccion text DEFAULT '',
  puesto text DEFAULT '',
  bio text DEFAULT '',
  foto_url text,
  actualizado_en timestamptz DEFAULT now()
);

-- Habilitar RLS (Row Level Security)
ALTER TABLE perfiles ENABLE ROW LEVEL SECURITY;

-- Política: Todos pueden leer perfiles (necesario para admin)
CREATE POLICY "Lectura pública de perfiles"
  ON perfiles FOR SELECT
  USING (true);

-- Política: Usuarios pueden insertar su propio perfil
CREATE POLICY "Insertar perfil propio"
  ON perfiles FOR INSERT
  WITH CHECK (auth.uid() = id);

-- Política: Usuarios pueden actualizar su propio perfil
CREATE POLICY "Actualizar perfil propio"
  ON perfiles FOR UPDATE
  USING (auth.uid() = id);

-- Política: Usuarios pueden eliminar su propio perfil
CREATE POLICY "Eliminar perfil propio"
  ON perfiles FOR DELETE
  USING (auth.uid() = id);

-- ============================================
-- 📦 BUCKET: avatars (para fotos de perfil)
-- Si NO existe, crear en Supabase → Storage
-- ============================================
-- Ir a Storage → New Bucket → Nombre: "avatars" → Public: ON

-- ============================================
-- 🔧 VERIFICAR que tabla usuarios tenga RLS permisivo
-- (si no puedes leer/escribir usuarios, ejecuta esto)
-- ============================================

-- Política para que todos puedan leer usuarios
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies WHERE tablename = 'usuarios' AND policyname = 'Lectura pública usuarios'
  ) THEN
    CREATE POLICY "Lectura pública usuarios"
      ON usuarios FOR SELECT
      USING (true);
  END IF;
END $$;

-- Política para que todos puedan insertar en usuarios
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies WHERE tablename = 'usuarios' AND policyname = 'Insertar usuarios'
  ) THEN
    CREATE POLICY "Insertar usuarios"
      ON usuarios FOR INSERT
      WITH CHECK (true);
  END IF;
END $$;

-- Política para que todos puedan actualizar usuarios
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies WHERE tablename = 'usuarios' AND policyname = 'Actualizar usuarios'
  ) THEN
    CREATE POLICY "Actualizar usuarios"
      ON usuarios FOR UPDATE
      USING (true);
  END IF;
END $$;

-- Política para que todos puedan eliminar usuarios
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies WHERE tablename = 'usuarios' AND policyname = 'Eliminar usuarios'
  ) THEN
    CREATE POLICY "Eliminar usuarios"
      ON usuarios FOR DELETE
      USING (true);
  END IF;
END $$;
