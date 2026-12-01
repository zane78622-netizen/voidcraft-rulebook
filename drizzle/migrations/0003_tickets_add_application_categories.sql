ALTER TABLE public.tickets DROP CONSTRAINT tickets_category_check;

ALTER TABLE public.tickets ADD CONSTRAINT tickets_category_check CHECK (category = ANY (ARRAY['General','BoxPvP','Survival Earth','Report','Appeal','Staff apply','Media apply','Complaint','Unban']));

COMMENT ON TABLE public.applications IS 'DEPRECATED: aplicațiile staff și media se fac acum ca tichete, cu categoriile Staff apply și Media apply. Tabelul nu mai este folosit de aplicație.';