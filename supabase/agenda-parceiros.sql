-- Agenda comercial e edição do cadastro de parceiros pelo painel.
-- Cole no SQL Editor do Supabase e clique em Run. Pode rodar de novo sem problema.

create table if not exists public.agenda (
  id           integer generated always as identity primary key,
  data         date not null,
  hora_inicio  time,
  hora_fim     time,
  titulo       text not null check (char_length(titulo) between 1 and 200),
  tipo         text,
  parceiro     text,
  responsavel  text,
  local        text,
  descricao    text,
  concluido    boolean not null default false,
  criado_em    timestamptz not null default now()
);
create index if not exists agenda_data on public.agenda (data);

alter table public.agenda enable row level security;
revoke all on public.agenda from anon, authenticated;
grant select, insert, update, delete on public.agenda to authenticated;
grant insert, update, delete on public.parceiros, public.notas to authenticated;

do $$
declare t text;
begin
  foreach t in array array['agenda', 'parceiros', 'notas'] loop
    execute format('drop policy if exists leitura on public.%I', t);
    execute format('drop policy if exists escrita_insere on public.%I', t);
    execute format('drop policy if exists escrita_altera on public.%I', t);
    execute format('drop policy if exists escrita_apaga  on public.%I', t);
    execute format($p$create policy leitura on public.%I for select to authenticated
      using ((select auth.jwt() ->> 'email') = 'painel@lacliso.app')$p$, t);
    execute format($p$create policy escrita_insere on public.%I for insert to authenticated
      with check ((select auth.jwt() ->> 'email') = 'painel@lacliso.app')$p$, t);
    execute format($p$create policy escrita_altera on public.%I for update to authenticated
      using ((select auth.jwt() ->> 'email') = 'painel@lacliso.app')
      with check ((select auth.jwt() ->> 'email') = 'painel@lacliso.app')$p$, t);
    execute format($p$create policy escrita_apaga on public.%I for delete to authenticated
      using ((select auth.jwt() ->> 'email') = 'painel@lacliso.app')$p$, t);
  end loop;
end $$;
