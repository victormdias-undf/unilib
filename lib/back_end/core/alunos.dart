import 'package:supabase_flutter/supabase_flutter.dart';


// Essa é uma forma rápida de acessar o banco público com os alunos
Future<Map<String, String>> nomesDosAlunos(SupabaseClient client) async {
  final dados = await client.from('alunos_publicos').select('id, nome');

  return {
    for (final a in dados)
      a['id'] as String: (a['nome'] as String).isEmpty
          ? 'Aluno ${(a['id'] as String).substring(0, 8)}'
          : a['nome'] as String,
  };
}
