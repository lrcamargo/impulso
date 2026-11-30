-- Impulso alpha.14: preferência de tema por conta.
-- Pré-requisito: alpha.13 (links por atividade e canais do mural) instalada.
-- Altera somente um novo objeto privado e uma nova função; executar uma vez.
begin;
do $$ begin
 if to_regprocedure('public.impulso_mural_post(text,uuid,uuid,text)') is null or not exists(select 1 from information_schema.columns where table_schema='impulso_private' and table_name='learning_activities' and column_name='delivery_destination_mode') then
  raise exception 'A alpha.13 não foi identificada. Interrompa e peça orientação.';
 end if;
 if to_regclass('impulso_private.user_theme_preferences') is not null or to_regprocedure('public.impulso_theme(text,text)') is not null then
  raise exception 'A atualização de tema já existe. Não execute novamente.';
 end if;
end $$;
create table impulso_private.user_theme_preferences(
 user_id uuid primary key references auth.users(id) on delete cascade,
 theme text not null default 'light' check(theme in ('light','dark'))
);
alter table impulso_private.user_theme_preferences enable row level security;
revoke all on impulso_private.user_theme_preferences from public,anon,authenticated;
create function public.impulso_theme(p_op text,p_theme text default null) returns jsonb
language plpgsql security definer set search_path=pg_catalog,impulso_private,auth as $$
declare who jsonb; u uuid:=auth.uid();
begin
 who:=public.impulso('load','{}'::jsonb);
 if coalesce((who->>'password_change_required')::boolean,false) then raise exception 'Troque sua senha inicial antes de continuar.'; end if;
 if u is null or coalesce(who->>'role','') not in ('professor','aluno') then raise exception 'Conta não autorizada.'; end if;
 if p_op='load' then
  return jsonb_build_object('theme',coalesce((select p.theme from impulso_private.user_theme_preferences p where p.user_id=u),'light'));
 elsif p_op='save' then
  if p_theme is null or p_theme not in ('light','dark') then raise exception 'Tema inválido.'; end if;
  insert into impulso_private.user_theme_preferences(user_id,theme) values(u,p_theme) on conflict(user_id) do update set theme=excluded.theme;
  return jsonb_build_object('theme',p_theme);
 end if;
 raise exception 'Operação desconhecida.';
end $$;
revoke all on function public.impulso_theme(text,text) from public,anon,authenticated;
grant execute on function public.impulso_theme(text,text) to authenticated;
commit;
notify pgrst,'reload schema';
