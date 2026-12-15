-- Alpha.14: atividade com entrega por link feita em nome do grupo.
-- Aplicar somente após o SQL de tema alpha.14; requer alpha.13 instalada.
begin;
do $$ begin
 if to_regprocedure('public.impulso_theme(text,text)') is null or to_regprocedure('public.impulso_mural_post(text,uuid,uuid,text)') is null then raise exception 'Pré-requisitos alpha.13/14 ausentes.'; end if;
 if to_regprocedure('public.impulso_learning_before_link_submission(text,jsonb)') is not null or exists(select 1 from information_schema.columns where table_schema='impulso_private' and table_name='learning_activities' and column_name='submission_type') then raise exception 'Atualização já aplicada; não execute novamente.'; end if;
 if not exists(select 1 from pg_proc p where p.oid=to_regprocedure('public.impulso_learning(text,jsonb)') and md5(replace(p.prosrc,chr(13)||chr(10),chr(10)))='d2588421cf475d904642f0f445fcdefc' and p.prosecdef and p.provolatile='v' and p.proconfig=array['search_path=pg_catalog, impulso_private, auth']::text[] and has_function_privilege('authenticated',p.oid,'EXECUTE') and not has_function_privilege('anon',p.oid,'EXECUTE')) then raise exception 'Função de atividades diferente da alpha.13 esperada. Pare e peça orientação.'; end if;
end $$;
alter table impulso_private.learning_activities add column submission_type text not null default 'standard' check(submission_type in ('standard','link'));
alter function public.impulso_learning(text,jsonb) rename to impulso_learning_before_link_submission;
revoke all on function public.impulso_learning_before_link_submission(text,jsonb) from public,anon,authenticated;
create function public.impulso_learning(op text,data jsonb default '{}'::jsonb) returns jsonb
language plpgsql security definer set search_path=pg_catalog,impulso_private,auth as $$
declare result jsonb; who jsonb; aid uuid; kind text; rowx impulso_private.learning_activities%rowtype; items jsonb; dest text;
begin
 if op in ('save_activity','save_progress') then
  who:=public.impulso('load','{}'::jsonb);
  if coalesce((who->>'password_change_required')::boolean,false) then raise exception 'Troque sua senha inicial antes de continuar.'; end if;
  if coalesce(who->>'role','') not in ('professor','aluno') then raise exception 'Conta não autorizada.'; end if;
 end if;
 if op='save_activity' then
  if who->>'role'<>'professor' then raise exception 'Somente a professora pode criar ou editar atividades.'; end if;
  aid:=nullif(data->>'id','')::uuid;
  if aid is not null then
   select * into rowx from impulso_private.learning_activities where id=aid and teacher_id=auth.uid() for update;
   if not found then raise exception 'Atividade não encontrada.'; end if;
   kind:=coalesce(data->>'submission_type',rowx.submission_type);
   if kind is distinct from rowx.submission_type then raise exception 'O tipo de entrega não pode ser alterado após criar a atividade.'; end if;
  else kind:=coalesce(data->>'submission_type','standard');end if;
  if kind not in ('standard','link') then raise exception 'Escolha um tipo de atividade válido.'; end if;
  if kind='link' and coalesce(data->>'delivery_mode','group')<>'group' then raise exception 'A entrega por link deve ser feita por grupo.'; end if;
  result:=public.impulso_learning_before_link_submission(op,data);
  update impulso_private.learning_activities set submission_type=kind where id=(result->>'id')::uuid and teacher_id=auth.uid();
  return result;
 elsif op='save_progress' then
  aid:=nullif(data->>'activity_id','')::uuid;
  select a.* into rowx from impulso_private.learning_activities a join impulso_private.teams t on t.teacher_id=a.teacher_id and (a.team_id is null or a.team_id=t.id) where a.id=aid and t.id=nullif(data->>'team_id','')::uuid and (a.teacher_id=auth.uid() or exists(select 1 from impulso_private.students s join impulso_private.members m on m.student_id=s.id where s.user_id=auth.uid() and s.teacher_id=a.teacher_id and m.team_id=t.id)) for update of a;
  if not found then raise exception 'Atividade ou grupo não encontrado.'; end if;
  if rowx.submission_type='link' then
   dest:=trim(coalesce(data->>'link',''));
   if length(dest)>2048 or (dest<>'' and dest !~ '^https://[^[:space:]/?#@]+([/?#][^[:space:]]*)?$') or (data->>'status'='delivered' and dest='') then raise exception 'Para entregar, informe um link HTTPS válido.'; end if;
  end if;
  return public.impulso_learning_before_link_submission(op,data);
 end if;
 result:=public.impulso_learning_before_link_submission(op,data);
 if op='load' then
  select coalesce(jsonb_agg(z.item||jsonb_build_object('submission_type',a.submission_type) order by z.ord),'[]'::jsonb) into items from jsonb_array_elements(result->'definitions') with ordinality z(item,ord) join impulso_private.learning_activities a on a.id=(z.item->>'id')::uuid;
  result:=jsonb_set(result,'{definitions}',items);
  select coalesce(jsonb_agg(z.item||jsonb_build_object('submission_type',a.submission_type) order by z.ord),'[]'::jsonb) into items from jsonb_array_elements(result->'activities') with ordinality z(item,ord) join impulso_private.learning_activities a on a.id=(z.item->>'id')::uuid;
  result:=jsonb_set(result,'{activities}',items);
  result:=result||jsonb_build_object('link_submission_supported',true);
 end if;
 return result;
end $$;
revoke all on function public.impulso_learning(text,jsonb) from public,anon,authenticated;
grant execute on function public.impulso_learning(text,jsonb) to authenticated;
commit;
notify pgrst,'reload schema';
