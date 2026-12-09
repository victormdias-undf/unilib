import 'package:supabase_flutter/supabase_flutter.dart';

/// Mapa id do aluno -> nome, lido da visão pública (só id e nome).
/// shortcut: busca todos os alunos de uma vez; filtrar pelos ids se a base crescer muito.
Future<Map<String, String>> nomesDosAlunos(SupabaseClient client) async {
  final dados = await client.from('alunos_publicos').select('id, nome');
  // O cadastro não pede nome (alunos.nome tem default ''): mostra parte do id.
  return {
    for (final a in dados)
      a['id'] as String: (a['nome'] as String).isEmpty
          ? 'Aluno ${(a['id'] as String).substring(0, 8)}'
          : a['nome'] as String,
  };
}
