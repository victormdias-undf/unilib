import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:unilib/back_end/core/alunos.dart';
import 'package:unilib/back_end/core/app_exception.dart';

// Aqui é definido o funcionamento todas as funções possíveis do admin (biblioteca).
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

// Essa função é para definir a data da forma UTC (pegada do computador), para como é lido para nossa linguagem
  static String formatarData(String iso, {bool hora = false}) {
    final d = DateTime.parse(iso).toLocal();
    String dois(int n) => n.toString().padLeft(2, '0');
    final data = '${dois(d.day)}/${dois(d.month)}/${d.year}';
    return hora ? '$data ${dois(d.hour)}:${dois(d.minute)}' : data;
  }

// Essa função lista os produtos e indica organiza a table como forma de organizar se o produto foi emprestado 
/// por aluno ou não (será vazio se for emprestado pela universidade)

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
// Total de alunos registrados
  Future<int> totalAlunos() {
    return executar(() => _client.from('alunos').count(), 'Não foi possível contar os alunos.');
  }

/// Aqui registramos os items da universidade, caso em chegada de novos items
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
/// Em caso de devolução, temos uma atualização para que o produto seja marcado como devolvido
  Future<void> devolver(String produtoId, String estado) {
    return executar(
      () async {
        await _client.rpc('devolver_produto', params: {'p_produto_id': produtoId});
        await _client.from('produtos').update({'estado': estado}).eq('id', produtoId);
      },
      'Não foi possível registrar a devolução.',
    );
  }

/// Se o admin marcar como resolvido o estado de um produto antes danificado, esse produto é marcado como "bom" novamente
  Future<void> marcarResolvido(String produtoId) {
    return executar(
      () => _client.from('produtos').update({'estado': 'bom'}).eq('id', produtoId),
      'Não foi possível atualizar o item.',
    );
  }
}
