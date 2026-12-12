import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:unilib/back_end/core/app_exception.dart';
import 'comentario.dart';
import 'topico.dart';

/// Esse aqui coordena o fórum 
class ForumService {
  ForumService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

/// Lista os tópicos do mais novo para o mais antigo + o  total de comentários
  Future<List<Topico>> listarTopicos() {
    return executar(() async {
      final dados = await _client
          .from('topicos_forum')
          .select('*, comentarios(count), topico_palavras(palavras_relacionadas(nome))')
          .order('created_at', ascending: false);
      return dados.map(Topico.fromMap).toList();
    }, 'Não foi possível carregar os tópicos.');
  }

/// Lista os comentários de um tópico em ordem de envio
  Future<List<Comentario>> listarComentarios(String topicoId) {
    return executar(() async {
      final dados = await _client
          .from('comentarios')
          .select()
          .eq('topico_id', topicoId)
          .order('created_at');
      return dados.map(Comentario.fromMap).toList();
    }, 'Não foi possível carregar os comentários.');
  }

/// Lista as palavras relacionadas (os temas) para escolher na hora de criar o tópico
  Future<Map<int, String>> listarPalavras() {
    return executar(() async {
      final dados = await _client
          .from('palavras_relacionadas')
          .select('id, nome')
          .order('nome');
      return {for (final p in dados) p['id'] as int: p['nome'] as String};
    }, 'Não foi possível carregar os temas.');
  }

/// Cria o tópico e já liga ele ao tema escolhido
  Future<void> criarTopico({required String nome, required String descricao, int? palavraId}) {
    if (nome.trim().length < 3) {
      throw const AppException('O título precisa ter ao menos 3 caracteres.');
    }
    if (descricao.trim().isEmpty) {
      throw const AppException('Escreva sobre o que é o tópico.');
    }
    return executar(() async {
      final topico = await _client
          .from('topicos_forum')
          .insert({'nome': nome.trim(), 'descricao': descricao.trim()})
          .select('id')
          .single();
      if (palavraId != null) {
        await _client
            .from('topico_palavras')
            .insert({'topico_id': topico['id'], 'palavra_id': palavraId});
      }
    }, 'Não foi possível criar o tópico.');
  }

/// Comenta em um tópico, o aluno_id e o created_at já são colocados pelo banco
  Future<Comentario> comentar(String topicoId, String texto) {
    if (texto.trim().isEmpty) {
      throw const AppException('Escreva um comentário.');
    }
    return executar(() async {
      final dado = await _client
          .from('comentarios')
          .insert({'topico_id': topicoId, 'comentario': texto.trim()})
          .select()
          .single();
      return Comentario.fromMap(dado);
    }, 'Não foi possível enviar o comentário.');
  }
}
