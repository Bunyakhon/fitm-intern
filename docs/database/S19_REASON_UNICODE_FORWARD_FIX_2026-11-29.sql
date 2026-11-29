-- S19 follow-up: Unicode White_Space includes U+0085 (ECMAScript trim omits it).
-- Additive tightening only; preserve all rows, refuse incompatible prior definitions.
BEGIN;
SET LOCAL lock_timeout='5s'; SET LOCAL statement_timeout='60s';
DO $unicode_fix$
DECLARE actual text; before_rows bigint;
BEGIN
 IF current_database()<>'intern_system' OR current_setting('server_version_num')::int NOT BETWEEN 160000 AND 169999 THEN RAISE EXCEPTION 'Wrong local target'; END IF;
 LOCK TABLE public.company_recommendations IN ACCESS EXCLUSIVE MODE;
 SELECT pg_get_expr(conbin,conrelid) INTO actual FROM pg_constraint WHERE conrelid='public.company_recommendations'::regclass AND conname='recommendations_reason_check' AND contype='c' AND convalidated;
 IF actual IS DISTINCT FROM $expected_reason$((char_length(btrim(reason, '	
                  　﻿'::text)) > 0) AND (char_length(reason) <= 2000) AND (reason !~ '[\x01-\x08\x0B\x0C\x0E-\x1F\x7F]'::text))$expected_reason$ THEN RAISE EXCEPTION 'Reason baseline differs; inspect before forward fix'; END IF;
 IF EXISTS(SELECT 1 FROM public.company_recommendations WHERE (char_length(btrim(reason,U&'\0009\000A\000B\000C\000D\0020\0085\00A0\1680\2000\2001\2002\2003\2004\2005\2006\2007\2008\2009\200A\2028\2029\202F\205F\3000\FEFF')) > 0 AND char_length(reason) <= 2000 AND reason !~ '[\x01-\x08\x0B\x0C\x0E-\x1F\x7F]') IS NOT TRUE) THEN RAISE EXCEPTION 'Existing reason needs review; never delete or rewrite opinions to apply constraint'; END IF;
 SELECT count(*) INTO before_rows FROM public.company_recommendations;
 ALTER TABLE public.company_recommendations DROP CONSTRAINT recommendations_reason_check;
 ALTER TABLE public.company_recommendations ADD CONSTRAINT recommendations_reason_check CHECK (char_length(btrim(reason,U&'\0009\000A\000B\000C\000D\0020\0085\00A0\1680\2000\2001\2002\2003\2004\2005\2006\2007\2008\2009\200A\2028\2029\202F\205F\3000\FEFF')) > 0 AND char_length(reason) <= 2000 AND reason !~ '[\x01-\x08\x0B\x0C\x0E-\x1F\x7F]');
 IF (SELECT count(*) FROM public.company_recommendations)<>before_rows THEN RAISE EXCEPTION 'Opinion count changed'; END IF;
END;
$unicode_fix$;
COMMIT;
