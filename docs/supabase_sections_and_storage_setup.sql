-- ============================================================
-- Travixo — إعداد جداول الأقسام المخصصة والتحكم بالإضافة وحاويات الصور
-- شغّل هذا الملف مرة واحدة في Supabase -> SQL Editor
-- ============================================================

-- 1. جدول الأقسام المخصصة (app_sections)
CREATE TABLE IF NOT EXISTS public.app_sections (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name_ar      TEXT NOT NULL,
  name_en      TEXT DEFAULT '',
  description  TEXT DEFAULT '',
  icon_key     TEXT DEFAULT 'category',
  color_hex    TEXT DEFAULT '#F97316',
  is_active    BOOLEAN DEFAULT TRUE,
  allow_adding BOOLEAN DEFAULT TRUE,
  sort_order   INT DEFAULT 0,
  created_at   TIMESTAMPTZ DEFAULT NOW()
);

-- 2. جدول عناصر الأقسام المخصصة (section_items)
CREATE TABLE IF NOT EXISTS public.section_items (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  section_id  UUID NOT NULL REFERENCES public.app_sections(id) ON DELETE CASCADE,
  title       TEXT NOT NULL,
  city        TEXT DEFAULT '',
  description TEXT DEFAULT '',
  price_yer   NUMERIC(12,2) DEFAULT 0,
  image_url   TEXT DEFAULT '',
  phone       TEXT DEFAULT '',
  is_active   BOOLEAN DEFAULT TRUE,
  is_featured BOOLEAN DEFAULT FALSE,
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_section_items_section_id
  ON public.section_items(section_id);

-- 3. جدول الإعدادات العامة (للتحكم بالإضافة)
CREATE TABLE IF NOT EXISTS public.app_settings (
  key        TEXT PRIMARY KEY,
  value      JSONB NOT NULL DEFAULT '{}'::jsonb,
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- سياسات الوصول (RLS) المفتوحة للتطبيق
ALTER TABLE public.app_sections  ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.section_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.app_settings  ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "allow_all_app_sections"  ON public.app_sections;
DROP POLICY IF EXISTS "allow_all_section_items" ON public.section_items;
DROP POLICY IF EXISTS "allow_all_app_settings"  ON public.app_settings;

CREATE POLICY "allow_all_app_sections"  ON public.app_sections  FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "allow_all_section_items" ON public.section_items FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "allow_all_app_settings"  ON public.app_settings  FOR ALL USING (true) WITH CHECK (true);

-- 4. إنشاء حاويات الصور العامة (Storage Buckets) لحل مشاكل فشل الرفع
INSERT INTO storage.buckets (id, name, public)
VALUES
  ('avatars', 'avatars', true),
  ('resort-images', 'resort-images', true),
  ('section-images', 'section-images', true)
ON CONFLICT (id) DO UPDATE SET public = true;

-- سياسات القراءة والرفع لحاويات الصور
DROP POLICY IF EXISTS "travixo_public_read"   ON storage.objects;
DROP POLICY IF EXISTS "travixo_public_insert" ON storage.objects;
DROP POLICY IF EXISTS "travixo_public_update" ON storage.objects;
DROP POLICY IF EXISTS "travixo_public_delete" ON storage.objects;

CREATE POLICY "travixo_public_read" ON storage.objects
  FOR SELECT USING (bucket_id IN ('avatars', 'resort-images', 'section-images'));

CREATE POLICY "travixo_public_insert" ON storage.objects
  FOR INSERT WITH CHECK (bucket_id IN ('avatars', 'resort-images', 'section-images'));

CREATE POLICY "travixo_public_update" ON storage.objects
  FOR UPDATE USING (bucket_id IN ('avatars', 'resort-images', 'section-images'));

CREATE POLICY "travixo_public_delete" ON storage.objects
  FOR DELETE USING (bucket_id IN ('avatars', 'resort-images', 'section-images'));
