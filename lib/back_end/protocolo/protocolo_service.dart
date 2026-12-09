import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:unilib/back_end/core/app_exception.dart';
import 'protocolo.dart';

/// Back end do Protocolo (item 4): mensagem do aluno para a universidade,
/// com título e descrição.
class ProtocoloService {
  ProtocoloService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  static const _tituloMax = 150;
  static const _descricaoMax = 5000;

  String _exigirLogin() {
    final id = _client.auth.currentUser?.id;
    if (id == null) {
      throw const AppException('Você precisa estar logado para continuar.');
    }
    return id;
  }

  /// Registra um protocolo.
  Future<Protocolo> enviar({
    required String titulo,
    required String descricao,
  }) {
    _exigirLogin();

    final t = titulo.trim();
    final d = descricao.trim();

    if (t.length < 3) {
      throw const AppException('O título precisa ter ao menos 3 caracteres.');
    }
    if (t.length > _tituloMax) {
      throw const AppException('O título pode ter no máximo $_tituloMax caracteres.');
    }
    if (d.isEmpty) {
      throw const AppException('Escreva uma descrição.');
    }
    if (d.length > _descricaoMax) {
      throw const AppException('A descrição pode ter no máximo $_descricaoMax caracteres.');
    }

    return executar(() async {
      // aluno_id e created_at são definidos pelo banco.
      final dado = await _client
          .from('protocolos')
          .insert({
            'titulo': t,
            'mensagem': d,
          })
          .select()
          .single();
      return Protocolo.fromMap(dado);
    }, 'Não foi possível enviar o protocolo.');
  }

  /// Protocolos do usuário logado, do mais novo para o mais antigo.
  /// Para um admin, o RLS devolve os protocolos de todos os alunos.
  Future<List<Protocolo>> listarMeus() {
    _exigirLogin();
    return executar(() async {
      final dados = await _client
          .from('protocolos')
          .select()
          .order('created_at', ascending: false);
      return dados.map(Protocolo.fromMap).toList();
    }, 'Não foi possível carregar seus protocolos.');
  }

  Future<Protocolo> buscar(String id) {
    _exigirLogin();
    return executar(() async {
      final dado =
          await _client.from('protocolos').select().eq('id', id).single();
      return Protocolo.fromMap(dado);
    }, 'Não foi possível carregar o protocolo.');
  }
}
