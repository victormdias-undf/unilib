import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:unilib/back_end/core/alunos.dart';
import 'package:unilib/back_end/core/app_exception.dart';

/// Back end do Painel Administrativo. As permissões de admin vêm da
/// migration 20261209000100_admin_permissoes.sql (função eh_admin()).
class AdminService {
  AdminService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  static const tipos = {
    'livro': 'Livro',
    'eletronico': 'Eletrônico',
    'itens_gerais': 'Itens gerais',
    'sala': 'Sala',
  };

  static const estados = {
    'bom': 'Bom',
    'mediano': 'Mediano',
    'pessimo': 'Péssimo',
  };

  /// "2026-11-18T09:12:00Z" -> "18/11/2026" (ou "18/11/2026 09:12" com [hora]).
  static String formatarData(String iso, {bool hora = false}) {
    final d = DateTime.parse(iso).toLocal();
    String dois(int n) => n.toString().padLeft(2, '0');
    final data = '${dois(d.day)}/${dois(d.month)}/${d.year}';
    return hora ? '$data ${dois(d.hour)}:${dois(d.minute)}' : data;
  }

  /// Todos os produtos, com 'aluno_nome' (quem pegou) e 'dono_nome'
  /// (aluno que disponibilizou; vazio = Universidade).
  Future<List<Map<String, dynamic>>> produtos() {
    return executar(() async {
      final dados = await _client.from('produtos').select().order('created_at', ascending: false);
      final nomes = await nomesDosAlunos(_client);
      return [
        for (final p in dados)
          {
            ...p,
            'aluno_nome': nomes[p['aluno_id']] ?? '',
            'dono_nome': nomes[p['emprestado_por_aluno_id']] ?? '',
          },
      ];
    }, 'Não foi possível carregar os itens.');
  }

  Future<int> totalAlunos() {
    return executar(() => _client.from('alunos').count(), 'Não foi possível contar os alunos.');
  }

  /// Item da Universidade (emprestado_por_aluno_id fica nulo).
  Future<void> registrarItem({
    required String nome,
    required String tipo,
    required String estado,
    required String descricao,
  }) {
    if (nome.trim().isEmpty) {
      throw const AppException('Informe o nome do item.');
    }
    return executar(
      () => _client.from('produtos').insert({
        'nome': nome.trim(),
        'tipo': tipo,
        'estado': estado,
        'descricao': descricao.trim(),
      }),
      'Não foi possível registrar o item.',
    );
  }

  Future<void> devolver(String produtoId) {
    return executar(
      () => _client.rpc('devolver_produto', params: {'p_produto_id': produtoId}),
      'Não foi possível registrar a devolução.',
    );
  }

  /// Item consertado: volta ao estado "bom".
  Future<void> marcarResolvido(String produtoId) {
    return executar(
      () => _client.from('produtos').update({'estado': 'bom'}).eq('id', produtoId),
      'Não foi possível atualizar o item.',
    );
  }
}
