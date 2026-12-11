import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:unilib/back_end/core/app_exception.dart';

//Aqui tenos um dos requisitos do sistema: ter a parte do relatório com as informações devidas a bibilioteca
class RelatorioService {
  RelatorioService({SupabaseClient? client}) : _client = client ?? Supabase.instance.client;
  final SupabaseClient _client;
/// Função de "Segurança", só libera o relatório se o login ainda estiver válido e se for admin
 Future<String> exigirAdmin() async{
    final id = _client.auth.currentUser?.id;
    if(id == null){
      throw const AppException("Usuário não authenticado");
    }
    final admin = await _client.from("admins").select("id").eq("id", id).maybeSingle();
    if(admin == null){
      throw const AppException("Você não é administrador");
    }
    return id;
 }
 //Esse pega os dados dos produtos que foram emprestados por alunos.
 Future<String> dadosAlunos() async{
  final emprestados = await _client.from("produtos").select("nome, emprestado_por_aluno_id").not("emprestado_por_aluno_id", "is", null);
  var produtos = "produtos emprestados por alunos: ";
  for(final produto in emprestados){
    produtos += produto["nome"] + ", ";
  }
  return produtos;
 }

///Esse vê quais foram os produtos que ainda estão emprestados pela biblioteca
 Future<String> estadoProdutosEmprestados() async{
  final emprestados = await _client
      .from("produtos")
      .select("nome, estado")
      .eq("emprestado", true)
      .isFilter("emprestado_por_aluno_id", null);

  var produtos = "estado dos produtos emprestados pela biblioteca: ";
  for(final produto in emprestados){
    produtos += '${produto["nome"]} (${produto["estado"]}), ';
  }
  return produtos;
 }

/// Quais produtos da biblioteca não estão em bom estado
 Future<String> produtosForaDoBomEstado() async{
  final ruins = await _client
      .from("produtos")
      .select("nome, estado")
      .isFilter("emprestado_por_aluno_id", null)
      .neq("estado", "bom");

  var produtos = "produtos da biblioteca fora do bom estado: ";
  for(final produto in ruins){
    produtos += '${produto["nome"]} (${produto["estado"]}), ';
  }
  return produtos;
 }

/// Quais prazos venceram e ainda estão emprestados, ou seja, atrasados
 Future<String> emprestimosAtrasados() async{
  final hoje = DateTime.now().toIso8601String().substring(0, 10);
  final atrasados = await _client
      .from("produtos")
      .select("nome, data_entrega")
      .eq("emprestado", true)
      .isFilter("emprestado_por_aluno_id", null)
      .lt("data_entrega", hoje);

  var produtos = "produtos da biblioteca com prazo vencido: ";
  for(final produto in atrasados){
    produtos += '${produto["nome"]} (${produto["data_entrega"]}), ';
  }
  return produtos;
 }

// tópicos do fórum com a quantidade de comentários
 Future<String> topicosForum() async{
  final topicos = await _client
      .from("topicos_forum")
      .select("nome, created_at, comentarios(count)");

  var forum = "tópicos do fórum: ";
  for(final topico in topicos){
    final comentarios = topico["comentarios"];
    var total = 0;
    if(comentarios is List && comentarios.isNotEmpty){
      total = (comentarios.first["count"] as num?)?.toInt() ?? 0;
    }
    forum += '${topico["nome"]} ($total comentário(s)), ';
  }
  return forum;
 }

 //  Esse fornece o relatório completo.
 Future<String> relatorioCompleto() async{
  await exigirAdmin();

  var relatorio = "relatório da biblioteca:\n";
  relatorio += '${await dadosAlunos()}\n';
  relatorio += '${await estadoProdutosEmprestados()}\n';
  relatorio += '${await produtosForaDoBomEstado()}\n';
  relatorio += '${await emprestimosAtrasados()}\n';
  relatorio += '${await topicosForum()}\n';
  return relatorio;
 }
}