-- Execute este arquivo no SQL Editor do seu projeto Supabase.
create table if not exists public.draw_picks (
  user_id uuid primary key references auth.users(id) on delete cascade,
  number integer not null unique check (number between 1 and 10),
  created_at timestamptz not null default now()
);

alter table public.draw_picks enable row level security;

drop policy if exists "Anyone can view reserved numbers" on public.draw_picks;
create policy "Anyone can view reserved numbers"
on public.draw_picks for select
to anon, authenticated
using (true);

create or replace function public.reserve_draw_number(chosen_number integer)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is null then
    raise exception 'Você precisa entrar para participar.';
  end if;

  if chosen_number < 1 or chosen_number > 10 then
    raise exception 'Número inválido.';
  end if;

  insert into public.draw_picks (user_id, number)
  values (auth.uid(), chosen_number);
end;
$$;

revoke all on function public.reserve_draw_number(integer) from public, anon;
grant execute on function public.reserve_draw_number(integer) to authenticated;
grant select on public.draw_picks to anon, authenticated;
