-- =====================================================================
-- UniLib - Descrição do tópico do fórum
-- O tópico tinha só o título (nome); agora tem o texto do que está
-- sendo discutido. Default '' para os tópicos que já existem.
-- =====================================================================

alter table public.topicos_forum
    add column descricao text not null default '';
