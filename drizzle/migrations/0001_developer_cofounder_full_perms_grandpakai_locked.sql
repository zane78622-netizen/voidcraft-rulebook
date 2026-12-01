UPDATE public.ranks SET permissions = ARRAY['*'] WHERE system_key IN ('developer','co-founder');

CREATE OR REPLACE FUNCTION public.grant_initial_founder() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE d uuid;
BEGIN
  IF lower(NEW.minecraft_username) = 'grandpakai' THEN
    SELECT id INTO d FROM ranks WHERE system_key = 'developer';
    INSERT INTO user_roles(user_id, rank_id) VALUES (NEW.id, d)
    ON CONFLICT (user_id) DO UPDATE SET rank_id = EXCLUDED.rank_id;
  END IF;
  RETURN NEW;
END $$;

CREATE OR REPLACE FUNCTION public.set_member_rank(target uuid, new_rank uuid) RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE me uuid := auth.uid(); my_w int; tw int; nw int;
BEGIN
  IF me IS NULL OR NOT public.has_perm(me, 'staff') THEN RAISE EXCEPTION 'Permission denied'; END IF;
  IF target = me THEN RAISE EXCEPTION 'You cannot change your own rank'; END IF;
  IF EXISTS (SELECT 1 FROM profiles WHERE id = target AND lower(minecraft_username) = 'grandpakai') THEN
    RAISE EXCEPTION 'Rangul lui GrandpaKai nu poate fi schimbat';
  END IF;
  my_w := public.rank_weight(me);
  tw := public.rank_weight(target);
  IF tw >= my_w THEN RAISE EXCEPTION 'You can only manage members below your rank'; END IF;
  IF new_rank IS NULL THEN DELETE FROM user_roles WHERE user_id = target; RETURN; END IF;
  SELECT weight INTO nw FROM ranks WHERE id = new_rank;
  IF nw IS NULL THEN RAISE EXCEPTION 'Rank not found'; END IF;
  IF nw >= my_w THEN RAISE EXCEPTION 'You can only give ranks below your own'; END IF;
  INSERT INTO user_roles(user_id, rank_id) VALUES (target, new_rank)
  ON CONFLICT (user_id) DO UPDATE SET rank_id = EXCLUDED.rank_id, assigned_at = now();
END $$;

INSERT INTO public.user_roles(user_id, rank_id)
SELECT p.id, r.id FROM public.profiles p, public.ranks r
WHERE lower(p.minecraft_username) = 'grandpakai' AND r.system_key = 'developer'
ON CONFLICT (user_id) DO UPDATE SET rank_id = EXCLUDED.rank_id;