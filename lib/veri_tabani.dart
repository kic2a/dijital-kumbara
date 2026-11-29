-- ============================================================
-- DIJITAL KUMBARA UYGULAMASI
-- SUPABASE DATABASE SCHEMA
-- VERSION 2.1
-- ============================================================


-- ============================================================
-- 1. KUMBARA HEDEFLERI TABLOSU
-- ============================================================

CREATE TABLE IF NOT EXISTS public.kumbaralar (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL
        REFERENCES auth.users(id) ON DELETE CASCADE,
    baslik TEXT NOT NULL
        CHECK (char_length(trim(baslik)) > 0),
    mevcut_miktar NUMERIC(18,6) NOT NULL DEFAULT 0
        CHECK (mevcut_miktar >= 0),
    hedef_miktar NUMERIC(18,6) NOT NULL
        CHECK (hedef_miktar > 0),
    birim TEXT NOT NULL DEFAULT 'TRY'
        CHECK (birim IN (
            'TRY',
            'USD',
            'EUR',
            'XAU_GRAM',
            'XAU_CEYREK'
        )),
    etiketler TEXT[] NOT NULL DEFAULT '{}',
    ikon_index INTEGER NOT NULL DEFAULT 3
        CHECK (ikon_index >= 0),
    is_deleted BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (id, user_id)
);


-- ============================================================
-- 2. KUMBARA HAREKET GECMISI
-- ============================================================

CREATE TABLE IF NOT EXISTS public.kumbara_hareketleri (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    kumbara_id UUID NOT NULL,
    user_id UUID NOT NULL
        REFERENCES auth.users(id) ON DELETE CASCADE,
    -- Pozitif deger: para ekleme
    -- Negatif deger: para cekme
    tutar_miktar NUMERIC(18,6) NOT NULL
        CHECK (tutar_miktar <> 0),
    not_metni TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    FOREIGN KEY (kumbara_id, user_id)
        REFERENCES public.kumbaralar(id, user_id)
        ON DELETE CASCADE
);


-- ============================================================
-- 3. TOPLAM VARLIKLAR TABLOSU
-- ============================================================

CREATE TABLE IF NOT EXISTS public.toplam_varliklar (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL
        REFERENCES auth.users(id) ON DELETE CASCADE,
    varlik_kodu TEXT NOT NULL
        CHECK (varlik_kodu IN (
            'TRY',
            'USD',
            'EUR',
            'XAU_GRAM',
            'XAU_CEYREK'
        )),
    miktar NUMERIC(18,6) NOT NULL DEFAULT 0
        CHECK (miktar >= 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, varlik_kodu)
);


-- ============================================================
-- 4. VARLIK HAREKET GECMISI
-- ============================================================

CREATE TABLE IF NOT EXISTS public.varlik_hareketleri (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL
        REFERENCES auth.users(id) ON DELETE CASCADE,
    varlik_kodu TEXT NOT NULL
        CHECK (varlik_kodu IN (
            'TRY',
            'USD',
            'EUR',
            'XAU_GRAM',
            'XAU_CEYREK'
        )),
    -- EKLE: miktar ekle
    -- CIKAR: miktar cikar
    -- SET: toplam varlik miktarini dogrudan girilen degere esitle
    islem_turu TEXT NOT NULL
        CHECK (islem_turu IN ('EKLE', 'CIKAR', 'SET')),
    miktar NUMERIC(18,6) NOT NULL
        CHECK (miktar >= 0),
    not_metni TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);


-- ============================================================
-- 5. INDEKSLER
-- ============================================================

CREATE INDEX IF NOT EXISTS idx_kumbaralar_user_id
ON public.kumbaralar(user_id);

CREATE INDEX IF NOT EXISTS idx_kumbara_hareketleri_kumbara_id
ON public.kumbara_hareketleri(kumbara_id);

CREATE INDEX IF NOT EXISTS idx_kumbara_hareketleri_user_id
ON public.kumbara_hareketleri(user_id);

CREATE INDEX IF NOT EXISTS idx_varliklar_user_id
ON public.toplam_varliklar(user_id);

CREATE INDEX IF NOT EXISTS idx_varlik_hareketleri_user_id
ON public.varlik_hareketleri(user_id);

CREATE INDEX IF NOT EXISTS idx_varlik_hareketleri_created_at
ON public.varlik_hareketleri(user_id, created_at DESC);


-- ============================================================
-- 6. UPDATED_AT FONKSIYONU
-- ============================================================

CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = public
AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_kumbaralar_updated_at
ON public.kumbaralar;

CREATE TRIGGER trg_kumbaralar_updated_at
BEFORE UPDATE ON public.kumbaralar
FOR EACH ROW
EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS trg_varliklar_updated_at
ON public.toplam_varliklar;

CREATE TRIGGER trg_varliklar_updated_at
BEFORE UPDATE ON public.toplam_varliklar
FOR EACH ROW
EXECUTE FUNCTION public.set_updated_at();


-- ============================================================
-- 7. KUMBARA BAKIYESI GUNCELLEME FONKSIYONU
-- ============================================================

CREATE OR REPLACE FUNCTION public.kumbara_bakiye_guncelle()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    IF auth.uid() IS NOT NULL
       AND auth.uid() <> NEW.user_id THEN
        RAISE EXCEPTION 'Kullanici yetkisi gecersiz.';
    END IF;

    UPDATE public.kumbaralar
    SET mevcut_miktar = mevcut_miktar + NEW.tutar_miktar
    WHERE id = NEW.kumbara_id
      AND user_id = NEW.user_id
      AND is_deleted = FALSE
      AND mevcut_miktar + NEW.tutar_miktar >= 0;

    IF NOT FOUND THEN
        RAISE EXCEPTION
        'Kumbara bulunamadi veya bakiye yetersiz.';
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_kumbara_bakiye_guncelle
ON public.kumbara_hareketleri;

CREATE TRIGGER trg_kumbara_bakiye_guncelle
AFTER INSERT ON public.kumbara_hareketleri
FOR EACH ROW
EXECUTE FUNCTION public.kumbara_bakiye_guncelle();


-- ============================================================
-- 8. VARLIK BAKIYESI GUNCELLEME FONKSIYONU
-- ============================================================

CREATE OR REPLACE FUNCTION public.varlik_bakiye_guncelle()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    IF auth.uid() IS NOT NULL
       AND auth.uid() <> NEW.user_id THEN
        RAISE EXCEPTION 'Kullanici yetkisi gecersiz.';
    END IF;

    IF NEW.islem_turu = 'EKLE' THEN
        IF NEW.miktar <= 0 THEN
            RAISE EXCEPTION 'EKLE islemi icin miktar sifirdan buyuk olmalidir.';
        END IF;

        INSERT INTO public.toplam_varliklar (
            user_id,
            varlik_kodu,
            miktar
        )
        VALUES (
            NEW.user_id,
            NEW.varlik_kodu,
            NEW.miktar
        )
        ON CONFLICT (user_id, varlik_kodu)
        DO UPDATE SET
            miktar = public.toplam_varliklar.miktar + EXCLUDED.miktar;

    ELSIF NEW.islem_turu = 'CIKAR' THEN
        IF NEW.miktar <= 0 THEN
            RAISE EXCEPTION 'CIKAR islemi icin miktar sifirdan buyuk olmalidir.';
        END IF;

        UPDATE public.toplam_varliklar
        SET miktar = miktar - NEW.miktar
        WHERE user_id = NEW.user_id
          AND varlik_kodu = NEW.varlik_kodu
          AND miktar >= NEW.miktar;

        IF NOT FOUND THEN
            RAISE EXCEPTION
            'Varlik bulunamadi veya miktar yetersiz.';
        END IF;

    ELSIF NEW.islem_turu = 'SET' THEN
        INSERT INTO public.toplam_varliklar (
            user_id,
            varlik_kodu,
            miktar
        )
        VALUES (
            NEW.user_id,
            NEW.varlik_kodu,
            NEW.miktar
        )
        ON CONFLICT (user_id, varlik_kodu)
        DO UPDATE SET
            miktar = EXCLUDED.miktar;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_varlik_bakiye_guncelle
ON public.varlik_hareketleri;

CREATE TRIGGER trg_varlik_bakiye_guncelle
AFTER INSERT ON public.varlik_hareketleri
FOR EACH ROW
EXECUTE FUNCTION public.varlik_bakiye_guncelle();


-- ============================================================
-- 9. ROW LEVEL SECURITY AKTIFLESTIRME
-- ============================================================

ALTER TABLE public.kumbaralar ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.kumbara_hareketleri ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.toplam_varliklar ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.varlik_hareketleri ENABLE ROW LEVEL SECURITY;


-- ============================================================
-- 10. ONCEKI POLITIKALARI TEMIZLEME
-- ============================================================

DROP POLICY IF EXISTS "kumbaralar_select_own" ON public.kumbaralar;
DROP POLICY IF EXISTS "kumbaralar_insert_own" ON public.kumbaralar;
DROP POLICY IF EXISTS "kumbaralar_update_own" ON public.kumbaralar;
DROP POLICY IF EXISTS "hareketler_select_own" ON public.kumbara_hareketleri;
DROP POLICY IF EXISTS "hareketler_insert_own" ON public.kumbara_hareketleri;
DROP POLICY IF EXISTS "varliklar_select_own" ON public.toplam_varliklar;
DROP POLICY IF EXISTS "varlik_hareketleri_select_own" ON public.varlik_hareketleri;
DROP POLICY IF EXISTS "varlik_hareketleri_insert_own" ON public.varlik_hareketleri;


-- ============================================================
-- 11. KUMBARA GUVENLIK POLITIKALARI
-- ============================================================

CREATE POLICY "kumbaralar_select_own"
ON public.kumbaralar
FOR SELECT
TO authenticated
USING (auth.uid() = user_id);

CREATE POLICY "kumbaralar_insert_own"
ON public.kumbaralar
FOR INSERT
TO authenticated
WITH CHECK (
    auth.uid() = user_id
    AND mevcut_miktar = 0
);

CREATE POLICY "kumbaralar_update_own"
ON public.kumbaralar
FOR UPDATE
TO authenticated
USING (auth.uid() = user_id)
WITH CHECK (auth.uid() = user_id);


-- ============================================================
-- 12. KUMBARA HAREKETLERI GUVENLIK POLITIKALARI
-- ============================================================

CREATE POLICY "hareketler_select_own"
ON public.kumbara_hareketleri
FOR SELECT
TO authenticated
USING (auth.uid() = user_id);

CREATE POLICY "hareketler_insert_own"
ON public.kumbara_hareketleri
FOR INSERT
TO authenticated
WITH CHECK (
    auth.uid() = user_id
    AND EXISTS (
        SELECT 1
        FROM public.kumbaralar k
        WHERE k.id = kumbara_id
          AND k.user_id = auth.uid()
          AND k.is_deleted = FALSE
    )
);


-- ============================================================
-- 13. TOPLAM VARLIKLAR GUVENLIK POLITIKASI
-- ============================================================

CREATE POLICY "varliklar_select_own"
ON public.toplam_varliklar
FOR SELECT
TO authenticated
USING (auth.uid() = user_id);


-- ============================================================
-- 14. VARLIK HAREKETLERI GUVENLIK POLITIKALARI
-- ============================================================

CREATE POLICY "varlik_hareketleri_select_own"
ON public.varlik_hareketleri
FOR SELECT
TO authenticated
USING (auth.uid() = user_id);

CREATE POLICY "varlik_hareketleri_insert_own"
ON public.varlik_hareketleri
FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = user_id);


-- ============================================================
-- 15. TABLO ERISIM IZINLERI
-- ============================================================

REVOKE ALL ON TABLE public.kumbaralar FROM anon, authenticated;
REVOKE ALL ON TABLE public.kumbara_hareketleri FROM anon, authenticated;
REVOKE ALL ON TABLE public.toplam_varliklar FROM anon, authenticated;
REVOKE ALL ON TABLE public.varlik_hareketleri FROM anon, authenticated;

GRANT SELECT ON public.kumbaralar TO authenticated;

GRANT INSERT (
    user_id,
    baslik,
    mevcut_miktar,
    hedef_miktar,
    birim,
    etiketler,
    ikon_index
)
ON public.kumbaralar
TO authenticated;

GRANT UPDATE (
    baslik,
    hedef_miktar,
    etiketler,
    ikon_index,
    is_deleted
)
ON public.kumbaralar
TO authenticated;

GRANT SELECT, INSERT ON public.kumbara_hareketleri TO authenticated;
GRANT SELECT ON public.toplam_varliklar TO authenticated;
GRANT SELECT, INSERT ON public.varlik_hareketleri TO authenticated;
