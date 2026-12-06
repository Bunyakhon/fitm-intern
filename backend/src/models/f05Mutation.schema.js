// F05-013 additive contract. Runtime never applies DDL.
module.exports = {
  "checks": {
    "f05_mutation_audits": {
      "f05_audit_actor_check": "num_nonnulls(department_staff_id, super_admin_id) = 1",
      "f05_audit_action_check": "action = ANY (ARRAY['COMPANY_CREATE'::text, 'COMPANY_UPDATE'::text, 'COMPANY_DELETE'::text, 'JOB_POSTING_CREATE'::text, 'JOB_POSTING_UPDATE'::text, 'JOB_POSTING_PUBLISH'::text, 'JOB_POSTING_DELETE'::text, 'JOB_POSTING_WITHDRAW'::text])",
      "f05_audit_target_check": "(action = ANY (ARRAY['COMPANY_CREATE'::text, 'COMPANY_UPDATE'::text, 'COMPANY_DELETE'::text]) AND target_type = 'company'::text) OR (action = ANY (ARRAY['JOB_POSTING_CREATE'::text, 'JOB_POSTING_UPDATE'::text, 'JOB_POSTING_PUBLISH'::text, 'JOB_POSTING_DELETE'::text, 'JOB_POSTING_WITHDRAW'::text]) AND target_type = 'job_posting'::text)",
      "f05_audit_text_check": "char_length(btrim(resource_name)) > 0 AND char_length(resource_name) <= 255 AND char_length(btrim(reason)) > 0 AND char_length(reason) <= 2000",
      "f05_audit_snapshot_check": "jsonb_typeof(before_snapshot) = 'object'::text AND jsonb_typeof(after_snapshot) = 'object'::text"
    },
    "f05_staff_permissions": {
      "f05_staff_scope_check": "scope = 'directory'::text AND version > 0",
      "f05_staff_permissions_check": "jsonb_typeof(permissions) = 'array'::text AND permissions <@ '[\"companies.delete\",\"job-postings.delete\",\"job-postings.withdraw\"]'::jsonb"
    }
  },
  "references": [
    {
      "table": "f05_mutation_audits",
      "field": "department_staff_id",
      "target": "department_staffs",
      "key": "id",
      "onDelete": "RESTRICT",
      "onUpdate": "CASCADE"
    },
    {
      "table": "f05_mutation_audits",
      "field": "super_admin_id",
      "target": "super_admins",
      "key": "id",
      "onDelete": "RESTRICT",
      "onUpdate": "CASCADE"
    },
    {
      "table": "f05_staff_permissions",
      "field": "department_staff_id",
      "target": "department_staffs",
      "key": "id",
      "onDelete": "RESTRICT",
      "onUpdate": "CASCADE"
    },
    {
      "table": "f05_staff_permissions",
      "field": "granted_by",
      "target": "super_admins",
      "key": "id",
      "onDelete": "RESTRICT",
      "onUpdate": "CASCADE"
    }
  ],
  "indexes": [
    {
      "table_name": "f05_mutation_audits",
      "name": "f05_audit_target_idx",
      "fields": [
        "target_type",
        "target_id",
        "created_at"
      ],
      "unique": false
    },
    {
      "table_name": "f05_mutation_audits",
      "name": "f05_audit_request_unique",
      "fields": [
        "request_id"
      ],
      "unique": true
    }
  ],
  "functions": [
    {
      "name": "f05_audit_immutable",
      "body": "BEGIN RAISE EXCEPTION 'F05 mutation audit is append-only' USING ERRCODE='23514'; END;",
      "definition": "CREATE OR REPLACE FUNCTION public.f05_audit_immutable() RETURNS trigger LANGUAGE plpgsql SET search_path=pg_catalog,public AS $f05$ BEGIN RAISE EXCEPTION 'F05 mutation audit is append-only' USING ERRCODE='23514'; END; $f05$"
    },
    {
      "name": "f05_resource_delete_guard",
      "body": "DECLARE ref record; found_ref boolean; target uuid := OLD.id;\nBEGIN\n  -- The service removes operational children first. Preserve every remaining FK reference.\n  -- Audit targets have no resource FK and remain after hard delete.\n  FOR ref IN\n    SELECT n.nspname,c.relname,c.relrowsecurity,k.convalidated,k.confdeltype,k.conkey,k.confkey,a.attname,b.attname target_column\n    FROM pg_constraint k JOIN pg_class c ON c.oid=k.conrelid JOIN pg_namespace n ON n.oid=c.relnamespace\n    LEFT JOIN pg_attribute a ON a.attrelid=k.conrelid AND a.attnum=k.conkey[1]\n    LEFT JOIN pg_attribute b ON b.attrelid=k.confrelid AND b.attnum=k.confkey[1]\n    WHERE k.contype='f' AND k.confrelid=TG_RELID\n  LOOP\n    IF NOT ref.convalidated OR ref.relrowsecurity OR cardinality(ref.conkey)<>1 OR cardinality(ref.confkey)<>1 OR ref.target_column<>'id' THEN\n      RAISE EXCEPTION 'Reference schema requires archive' USING ERRCODE='23503';\n    END IF;\n    IF TG_TABLE_NAME='job_postings' AND ref.nspname='public' AND ref.relname='job_posting_work_modes' AND ref.attname='job_posting_id' AND ref.confdeltype='c' THEN CONTINUE; END IF;\n    EXECUTE format('SELECT EXISTS(SELECT 1 FROM %I.%I WHERE %I=$1)',ref.nspname,ref.relname,ref.attname) INTO found_ref USING target;\n    IF found_ref THEN RAISE EXCEPTION 'Resource has retained references; archive instead' USING ERRCODE='23503'; END IF;\n  END LOOP;\n  RETURN OLD;\nEND;",
      "definition": "CREATE OR REPLACE FUNCTION public.f05_resource_delete_guard() RETURNS trigger LANGUAGE plpgsql SET search_path=pg_catalog,public AS $f05$ DECLARE ref record; found_ref boolean; target uuid := OLD.id;\nBEGIN\n  -- The service removes operational children first. Preserve every remaining FK reference.\n  -- Audit targets have no resource FK and remain after hard delete.\n  FOR ref IN\n    SELECT n.nspname,c.relname,c.relrowsecurity,k.convalidated,k.confdeltype,k.conkey,k.confkey,a.attname,b.attname target_column\n    FROM pg_constraint k JOIN pg_class c ON c.oid=k.conrelid JOIN pg_namespace n ON n.oid=c.relnamespace\n    LEFT JOIN pg_attribute a ON a.attrelid=k.conrelid AND a.attnum=k.conkey[1]\n    LEFT JOIN pg_attribute b ON b.attrelid=k.confrelid AND b.attnum=k.confkey[1]\n    WHERE k.contype='f' AND k.confrelid=TG_RELID\n  LOOP\n    IF NOT ref.convalidated OR ref.relrowsecurity OR cardinality(ref.conkey)<>1 OR cardinality(ref.confkey)<>1 OR ref.target_column<>'id' THEN\n      RAISE EXCEPTION 'Reference schema requires archive' USING ERRCODE='23503';\n    END IF;\n    IF TG_TABLE_NAME='job_postings' AND ref.nspname='public' AND ref.relname='job_posting_work_modes' AND ref.attname='job_posting_id' AND ref.confdeltype='c' THEN CONTINUE; END IF;\n    EXECUTE format('SELECT EXISTS(SELECT 1 FROM %I.%I WHERE %I=$1)',ref.nspname,ref.relname,ref.attname) INTO found_ref USING target;\n    IF found_ref THEN RAISE EXCEPTION 'Resource has retained references; archive instead' USING ERRCODE='23503'; END IF;\n  END LOOP;\n  RETURN OLD;\nEND; $f05$"
    }
  ],
  "triggers": [
    {
      "table_name": "f05_mutation_audits",
      "name": "f05_audit_immutable_rows",
      "fn": "f05_audit_immutable",
      "type": 27,
      "definition": "CREATE TRIGGER f05_audit_immutable_rows BEFORE UPDATE OR DELETE ON public.f05_mutation_audits FOR EACH ROW EXECUTE FUNCTION public.f05_audit_immutable()"
    },
    {
      "table_name": "f05_mutation_audits",
      "name": "f05_audit_immutable_truncate",
      "fn": "f05_audit_immutable",
      "type": 34,
      "definition": "CREATE TRIGGER f05_audit_immutable_truncate BEFORE TRUNCATE ON public.f05_mutation_audits FOR EACH STATEMENT EXECUTE FUNCTION public.f05_audit_immutable()"
    },
    {
      "table_name": "companies",
      "name": "f05_company_delete_guard",
      "fn": "f05_resource_delete_guard",
      "type": 11,
      "definition": "CREATE TRIGGER f05_company_delete_guard BEFORE DELETE ON public.companies FOR EACH ROW EXECUTE FUNCTION public.f05_resource_delete_guard()"
    },
    {
      "table_name": "job_postings",
      "name": "f05_job_delete_guard",
      "fn": "f05_resource_delete_guard",
      "type": 11,
      "definition": "CREATE TRIGGER f05_job_delete_guard BEFORE DELETE ON public.job_postings FOR EACH ROW EXECUTE FUNCTION public.f05_resource_delete_guard()"
    }
  ]
};
