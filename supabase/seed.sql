-- Dados de exemplo para o UniLib.
-- Roda sozinho no `supabase db reset` (config.jsonc -> seed.sql_paths)
-- ou colado no SQL Editor do projeto. Pode rodar mais de uma vez.
--
-- Logins (senha de todos: Senha123):
--   ana@unilib.com     aluna
--   bruno@unilib.com   aluno
--   carla@unilib.com   aluna (bloqueada para empréstimos)
--   admin@unilib.com   admin do painel (flutter run -t lib/main_admin.dart)

-- 1. Usuários do Auth. O trigger handle_new_user cria a linha em public.alunos.
insert into auth.users (
    instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
    raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
    confirmation_token, recovery_token, email_change_token_new, email_change
)
select '00000000-0000-0000-0000-000000000000', u.id, 'authenticated', 'authenticated',
       u.email, extensions.crypt('Senha123', extensions.gen_salt('bf')), now(),
       '{"provider":"email","providers":["email"]}',
       jsonb_build_object('cpf', u.cpf, 'nome', u.nome), now(), now(),
       '', '', '', ''
from (values
    ('a0000000-0000-0000-0000-000000000001'::uuid, 'ana@unilib.com',   '52998224725', 'Ana Souza'),
    ('a0000000-0000-0000-0000-000000000002'::uuid, 'bruno@unilib.com', '11144477735', 'Bruno Lima'),
    ('a0000000-0000-0000-0000-000000000003'::uuid, 'carla@unilib.com', '12345678909', 'Carla Mendes'),
    ('a0000000-0000-0000-0000-0000000000ad'::uuid, 'admin@unilib.com', '98765432100', 'Admin Biblioteca')
) as u(id, email, cpf, nome)
on conflict (id) do nothing;

-- Sem a identity o login por e-mail/senha não funciona.
insert into auth.identities (provider_id, user_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
select u.id::text, u.id, jsonb_build_object('sub', u.id::text, 'email', u.email, 'email_verified', true),
       'email', now(), now(), now()
from auth.users u
where u.id::text like 'a0000000-%'
on conflict (provider_id, provider) do nothing;

update public.alunos set status = 'bloqueado' where id = 'a0000000-0000-0000-0000-000000000003';

insert into public.admins (id, cpf, email)
values ('a0000000-0000-0000-0000-0000000000ad', '98765432100', 'admin@unilib.com')
on conflict (id) do nothing;

-- 2. Produtos. emprestado_por_aluno_id nulo = acervo da universidade.
insert into public.produtos (id, nome, tipo, descricao, estado, emprestado_por_aluno_id, emprestado, aluno_id, data_entrega) values
    -- Universidade
    ('b0000000-0000-0000-0000-000000000001', 'Cálculo Volume 1 - Stewart',      'livro',        'Livro-texto de Cálculo I, 8ª edição.',            'bom',     null, false, null, null),
    ('b0000000-0000-0000-0000-000000000002', 'Algoritmos - Cormen',             'livro',        'Introduction to Algorithms, edição em português.', 'mediano', null, true,  'a0000000-0000-0000-0000-000000000001', current_date + 7),
    ('b0000000-0000-0000-0000-000000000003', 'Física Básica - Moysés',          'livro',        'Volume 1: Mecânica.',                             'pessimo', null, false, null, null),
    ('b0000000-0000-0000-0000-000000000004', 'Notebook Dell Latitude',          'eletronico',   'i5, 8 GB RAM, com carregador.',                   'bom',     null, true,  'a0000000-0000-0000-0000-000000000002', current_date - 3),
    ('b0000000-0000-0000-0000-000000000005', 'Calculadora HP 12C',              'eletronico',   'Calculadora financeira.',                         'bom',     null, false, null, null),
    ('b0000000-0000-0000-0000-000000000006', 'Projetor Epson',                  'eletronico',   'Projetor com cabo HDMI.',                         'pessimo', null, false, null, null),
    ('b0000000-0000-0000-0000-000000000007', 'Kit de jaleco e óculos',          'itens_gerais', 'Para uso nos laboratórios de química.',           'bom',     null, false, null, null),
    ('b0000000-0000-0000-0000-000000000008', 'Sala de Estudos 101',             'sala',         'Sala para até 6 pessoas, com quadro branco.',     'bom',     null, false, null, null),
    ('b0000000-0000-0000-0000-000000000009', 'Sala de Reunião 204',             'sala',         'Sala com TV e mesa para 10 pessoas.',             'mediano', null, false, null, null),
    -- Acervo dos alunos
    ('b0000000-0000-0000-0000-000000000010', 'Química Geral - Russell',         'livro',        'Emprestado pela Ana. Algumas anotações a lápis.', 'mediano', 'a0000000-0000-0000-0000-000000000001', false, null, null),
    ('b0000000-0000-0000-0000-000000000011', 'Arduino Uno + kit de sensores',   'eletronico',   'Emprestado pelo Bruno.',                          'bom',     'a0000000-0000-0000-0000-000000000002', true,  'a0000000-0000-0000-0000-000000000001', current_date + 10),
    ('b0000000-0000-0000-0000-000000000012', 'Esquadro e régua T',              'itens_gerais', 'Emprestado pelo Bruno.',                          'bom',     'a0000000-0000-0000-0000-000000000002', false, null, null)
on conflict (id) do nothing;

insert into public.favoritos (aluno_id, produto_id) values
    ('a0000000-0000-0000-0000-000000000001', 'b0000000-0000-0000-0000-000000000001'),
    ('a0000000-0000-0000-0000-000000000001', 'b0000000-0000-0000-0000-000000000008'),
    ('a0000000-0000-0000-0000-000000000002', 'b0000000-0000-0000-0000-000000000010')
on conflict do nothing;

-- 3. Fórum
insert into public.topicos_forum (id, nome, descricao, aluno_id) values
    ('c0000000-0000-0000-0000-000000000001', 'Wi-Fi da biblioteca cai toda hora',
     'Desde a semana passada o Wi-Fi da biblioteca desconecta a cada poucos minutos, principalmente à tarde. Fica difícil usar o computador para pesquisar ou baixar material. Mais alguém está com esse problema?',
     'a0000000-0000-0000-0000-000000000001'),
    ('c0000000-0000-0000-0000-000000000002', 'Grupo de estudos para a prova de Cálculo',
     'Estou montando um grupo para estudar para a P2 de Cálculo I. A ideia é nos encontrarmos na sala de estudos da biblioteca às terças e quintas, depois da aula. Quem quiser participar, comenta aqui!',
     'a0000000-0000-0000-0000-000000000002'),
    ('c0000000-0000-0000-0000-000000000003', 'Sugestão: abrir a biblioteca aos sábados',
     'Muita gente trabalha durante a semana e só consegue estudar no fim de semana. Seria ótimo se a biblioteca abrisse aos sábados de manhã, pelo menos em época de provas. O que vocês acham?',
     'a0000000-0000-0000-0000-000000000003')
on conflict (id) do update set descricao = excluded.descricao;

insert into public.topico_palavras (topico_id, palavra_id)
select t.topico_id::uuid, p.id
from (values
    ('c0000000-0000-0000-0000-000000000001', 'Tecnologia e Wi-Fi'),
    ('c0000000-0000-0000-0000-000000000001', 'Reclamações'),
    ('c0000000-0000-0000-0000-000000000002', 'Grupos de Estudo'),
    ('c0000000-0000-0000-0000-000000000002', 'Provas e Avaliações'),
    ('c0000000-0000-0000-0000-000000000003', 'Sugestões'),
    ('c0000000-0000-0000-0000-000000000003', 'Biblioteca')
) as t(topico_id, palavra)
join public.palavras_relacionadas p on p.nome = t.palavra
on conflict do nothing;

insert into public.comentarios (id, topico_id, aluno_id, comentario) values
    ('d0000000-0000-0000-0000-000000000001', 'c0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000002', 'Aqui também, principalmente no segundo andar.'),
    ('d0000000-0000-0000-0000-000000000002', 'c0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000003', 'Já abri um protocolo sobre isso.'),
    ('d0000000-0000-0000-0000-000000000003', 'c0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000001', 'Topo! Quinta às 18h na sala 101?')
on conflict (id) do nothing;

-- 4. Protocolos
insert into public.protocolos (id, titulo, mensagem, aluno_id) values
    ('e0000000-0000-0000-0000-000000000001', 'Livro com páginas faltando', 'O livro Física Básica está sem as páginas 40 a 52.', 'a0000000-0000-0000-0000-000000000001'),
    ('e0000000-0000-0000-0000-000000000002', 'Wi-Fi instável',             'A rede da biblioteca cai a cada 10 minutos.',       'a0000000-0000-0000-0000-000000000003')
on conflict (id) do nothing;
