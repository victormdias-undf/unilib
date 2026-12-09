-- =====================================================================
-- UniLib - Permissões do Painel Administrativo
-- O admin é o usuário do Auth cujo id está em public.admins.id.
-- Não altera tabelas: só adiciona políticas para os admins.
-- =====================================================================

-- O usuário logado é admin? (security definer: admins só mostra a própria linha)
create or replace function public.eh_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
    select exists (select 1 from public.admins where id = auth.uid());
$$;

revoke execute on function public.eh_admin() from public, anon;
grant  execute on function public.eh_admin() to authenticated;

-- Alunos: admin vê todos (contagem e nomes no painel)
create policy "Admin vê alunos"
    on public.alunos for select
    to authenticated
    using (public.eh_admin());

-- alunos_publicos (só id e nome) volta a ser legível por todos os
-- autenticados, como pretendido em 20261115000100_alunos.sql. Com
-- security_invoker=on (remote_schema) cada aluno só via o próprio nome.
alter view public.alunos_publicos set (security_invoker = off);

-- Produtos: admin cadastra itens da Universidade e edita qualquer item
create policy "Admin cadastra item da universidade"
    on public.produtos for insert
    to authenticated
    with check (public.eh_admin() and emprestado_por_aluno_id is null and emprestado = false);

create policy "Admin edita produtos"
    on public.produtos for update
    to authenticated
    using (public.eh_admin())
    with check (public.eh_admin());

-- Protocolos: admin lê todos
create policy "Admin vê protocolos"
    on public.protocolos for select
    to authenticated
    using (public.eh_admin());

-- Devolução: igual à original, mas o admin também pode registrar
create or replace function public.devolver_produto(p_produto_id uuid)
returns public.produtos
language plpgsql
security definer
set search_path = ''
as $$
declare
    v_produto public.produtos;
begin
    if auth.uid() is null then
        raise exception 'Não autenticado';
    end if;

    select * into v_produto from public.produtos where id = p_produto_id for update;
    if not found then
        raise exception 'Produto não encontrado';
    end if;
    if not v_produto.emprestado then
        raise exception 'Produto não está emprestado';
    end if;
    if v_produto.aluno_id is distinct from auth.uid()
       and v_produto.emprestado_por_aluno_id is distinct from auth.uid()
       and not public.eh_admin() then
        raise exception 'Sem permissão para devolver este produto';
    end if;

    update public.produtos
       set emprestado = false,
           aluno_id = null,
           data_entrega = null
     where id = p_produto_id
    returning * into v_produto;

    return v_produto;
end;
$$;
