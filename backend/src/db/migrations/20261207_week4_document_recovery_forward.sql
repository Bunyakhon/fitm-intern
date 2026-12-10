-- Source synchronized with user-activated Week 4 schema (7 Dec 2026). Do not reapply to that database.
BEGIN;
SET LOCAL lock_timeout='5s';
SET LOCAL statement_timeout='60s';
DO $$ BEGIN
 IF current_database()<>'intern_system' OR current_setting('server_version_num')::int / 10000 <> 16 THEN RAISE EXCEPTION 'Target must be PostgreSQL 16 / intern_system'; END IF;
 IF to_regclass('public.coop_documents') IS NULL OR to_regclass('public.coop_document_revisions') IS NULL THEN RAISE EXCEPTION 'Document tables are required'; END IF;
END $$;
ALTER TABLE public.coop_document_revisions ADD COLUMN IF NOT EXISTS reason varchar(2000);
DO $$ BEGIN IF (SELECT format_type(a.atttypid,a.atttypmod) FROM pg_attribute a WHERE a.attrelid='public.coop_document_revisions'::regclass AND a.attname='reason' AND NOT a.attisdropped)<>'character varying(2000)' THEN RAISE EXCEPTION 'Unexpected reason column type'; END IF; END $$;
ALTER TABLE public.coop_documents DROP CONSTRAINT IF EXISTS coop_documents_state_check;
ALTER TABLE public.coop_documents ADD CONSTRAINT coop_documents_state_check CHECK ((status='draft' AND generated_at IS NULL AND rendered_html IS NULL AND content_sha256 IS NULL) OR (status='generated' AND generated_at IS NOT NULL AND rendered_html IS NOT NULL AND length(rendered_html)>0 AND content_sha256 IS NOT NULL AND content_sha256 ~ '^[0-9a-f]{64}$') OR (status='cancelled' AND ((generated_at IS NULL AND rendered_html IS NULL AND content_sha256 IS NULL) OR (generated_at IS NOT NULL AND rendered_html IS NOT NULL AND length(rendered_html)>0 AND content_sha256 IS NOT NULL AND content_sha256 ~ '^[0-9a-f]{64}$')))) NOT VALID;
ALTER TABLE public.coop_documents VALIDATE CONSTRAINT coop_documents_state_check;
ALTER TABLE public.coop_document_revisions DROP CONSTRAINT IF EXISTS coop_document_revisions_state_check;
ALTER TABLE public.coop_document_revisions ADD CONSTRAINT coop_document_revisions_state_check CHECK ((status='draft' AND action IN ('create','edit') AND rendered_html IS NULL AND content_sha256 IS NULL) OR (status='generated' AND action IN ('generate','regenerate') AND rendered_html IS NOT NULL AND length(rendered_html)>0 AND content_sha256 IS NOT NULL AND content_sha256 ~ '^[0-9a-f]{64}$') OR (status='cancelled' AND action='cancel' AND ((rendered_html IS NULL AND content_sha256 IS NULL) OR (rendered_html IS NOT NULL AND length(rendered_html)>0 AND content_sha256 IS NOT NULL AND content_sha256 ~ '^[0-9a-f]{64}$')))) NOT VALID;
ALTER TABLE public.coop_document_revisions VALIDATE CONSTRAINT coop_document_revisions_state_check;
ALTER TABLE public.coop_document_revisions DROP CONSTRAINT IF EXISTS coop_document_revisions_action_check;
ALTER TABLE public.coop_document_revisions ADD CONSTRAINT coop_document_revisions_action_check CHECK (version >= 1 AND action IN ('create','edit','generate','regenerate','cancel')) NOT VALID;
ALTER TABLE public.coop_document_revisions VALIDATE CONSTRAINT coop_document_revisions_action_check;
ALTER TABLE public.coop_document_revisions DROP CONSTRAINT IF EXISTS coop_document_revisions_recovery_reason_check;
ALTER TABLE public.coop_document_revisions ADD CONSTRAINT coop_document_revisions_recovery_reason_check CHECK ((action='cancel' AND status='cancelled' AND reason IS NOT NULL AND length(btrim(reason)) BETWEEN 1 AND 2000) OR (action<>'cancel' AND reason IS NULL)) NOT VALID;
ALTER TABLE public.coop_document_revisions VALIDATE CONSTRAINT coop_document_revisions_recovery_reason_check;
COMMIT;
