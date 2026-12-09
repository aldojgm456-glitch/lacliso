-- Libera o painel para editar o plano de ação. Cole no SQL Editor do Supabase e clique em Run.
grant insert, update, delete on public.plano_acao to authenticated;
drop policy if exists escrita_insere on public.plano_acao;
drop policy if exists escrita_altera on public.plano_acao;
drop policy if exists escrita_apaga  on public.plano_acao;
create policy escrita_insere on public.plano_acao for insert to authenticated
  with check ((select auth.jwt() ->> 'email') = 'painel@lacliso.app');
create policy escrita_altera on public.plano_acao for update to authenticated
  using ((select auth.jwt() ->> 'email') = 'painel@lacliso.app')
  with check ((select auth.jwt() ->> 'email') = 'painel@lacliso.app');
create policy escrita_apaga on public.plano_acao for delete to authenticated
  using ((select auth.jwt() ->> 'email') = 'painel@lacliso.app');
