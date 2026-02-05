-- Update vitals schema to store validated plaintext data
ALTER TABLE public.vitals
ADD COLUMN IF NOT EXISTS data JSONB;

-- Backfill existing rows if any legacy encrypted data exists
UPDATE public.vitals
SET data = CASE
  WHEN data IS NOT NULL THEN data
  WHEN encrypted_data IS NULL THEN NULL
  WHEN encrypted_data LIKE '{%' THEN encrypted_data::jsonb
  ELSE jsonb_build_object('raw', encrypted_data)
END
WHERE data IS NULL;

-- Ensure the new column is not null moving forward
ALTER TABLE public.vitals
ALTER COLUMN data SET NOT NULL;

-- Drop deprecated columns no longer used in the new pipeline
ALTER TABLE public.vitals
DROP COLUMN IF EXISTS encrypted_data,
DROP COLUMN IF EXISTS data_hash,
DROP COLUMN IF EXISTS is_tampered;




