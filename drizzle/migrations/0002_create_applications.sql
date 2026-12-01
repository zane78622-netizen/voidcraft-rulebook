CREATE TABLE public.applications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id UUID NOT NULL DEFAULT auth.uid() REFERENCES public.profiles(id) ON DELETE CASCADE,
  type TEXT NOT NULL CHECK (type IN ('staff','media')),
  rank_applied TEXT,
  about TEXT NOT NULL,
  experience TEXT,
  availability TEXT,
  links TEXT,
  status TEXT NOT NULL DEFAULT 'Open' CHECK (status IN ('Open','In progress','Closed')),
  answer TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

GRANT SELECT, INSERT, UPDATE ON public.applications TO authenticated;
GRANT ALL ON public.applications TO service_role;

ALTER TABLE public.applications ENABLE ROW LEVEL SECURITY;

CREATE INDEX applications_owner_id_idx ON public.applications (owner_id);

CREATE UNIQUE INDEX applications_one_active_per_type_idx ON public.applications (owner_id, type) WHERE status <> 'Closed';

CREATE POLICY "applications_select_owner_or_staff" ON public.applications FOR SELECT TO authenticated
  USING ((owner_id = (SELECT auth.uid())) OR (SELECT public.has_perm((SELECT auth.uid()), 'applications')));

CREATE POLICY "applications_insert_owner" ON public.applications FOR INSERT TO authenticated
  WITH CHECK ((owner_id = (SELECT auth.uid())) AND (status = 'Open'));

CREATE POLICY "applications_update_staff" ON public.applications FOR UPDATE TO authenticated
  USING ((SELECT public.has_perm((SELECT auth.uid()), 'applications')))
  WITH CHECK ((SELECT public.has_perm((SELECT auth.uid()), 'applications')));

CREATE POLICY "applications_delete_owner" ON public.applications FOR DELETE TO authenticated
  USING ((owner_id = (SELECT auth.uid())) AND (status = 'Open'));