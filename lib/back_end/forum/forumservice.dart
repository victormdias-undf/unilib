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
}
