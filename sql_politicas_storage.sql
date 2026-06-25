-- ============================================
-- 📦 POLÍTICAS PARA BUCKET "perfiles" (Storage)
-- Ejecutar en Supabase → SQL Editor
-- ============================================

-- 1. Permitir a usuarios autenticados SUBIR archivos
CREATE POLICY "Usuarios pueden subir fotos de perfil"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (bucket_id = 'perfiles');

-- 2. Permitir a todos VER las fotos (son públicas)
CREATE POLICY "Fotos de perfil publicas"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'perfiles');

-- 3. Permitir a usuarios autenticados ACTUALIZAR sus fotos
CREATE POLICY "Usuarios pueden actualizar fotos"
ON storage.objects FOR UPDATE
TO authenticated
USING (bucket_id = 'perfiles');

-- 4. Permitir a usuarios autenticados ELIMINAR fotos
CREATE POLICY "Usuarios pueden eliminar fotos"
ON storage.objects FOR DELETE
TO authenticated
USING (bucket_id = 'perfiles');


-- ============================================
-- 📦 POLÍTICAS PARA BUCKET "monitoreo" (si no las tiene)
-- ============================================

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE tablename = 'objects' AND policyname = 'Subir fotos monitoreo'
  ) THEN
    CREATE POLICY "Subir fotos monitoreo"
    ON storage.objects FOR INSERT
    TO authenticated
    WITH CHECK (bucket_id = 'monitoreo');
  END IF;
END $$;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE tablename = 'objects' AND policyname = 'Ver fotos monitoreo'
  ) THEN
    CREATE POLICY "Ver fotos monitoreo"
    ON storage.objects FOR SELECT
    TO public
    USING (bucket_id = 'monitoreo');
  END IF;
END $$;
