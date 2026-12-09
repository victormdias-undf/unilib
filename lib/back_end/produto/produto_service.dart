import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:unilib/Assets/produto.dart';
import 'package:unilib/back_end/core/alunos.dart';
import 'package:unilib/back_end/core/app_exception.dart';

/// Back end do catálogo do aluno: itens da Universidade e do acervo dos
/// alunos, favoritos e reserva (empréstimo).
class ProdutoService {
  ProdutoService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  /// Nome da categoria nas telas -> valor de produtos.tipo no banco.
  static const tipos = {
    'Livros': 'livro',
    'Eletrônicos': 'eletronico',
    'Itens Gerais': 'itens_gerais',
    'Salas': 'sala',
  };

  static const _estados = {
    'bom': 'Bom estado',
    'mediano': 'Estado mediano',
    'pessimo': 'Péssimo estado',
  };

  /// Imagem usada quando o item não tem foto no Storage.
  static const imagemPadrao = 'assets/teste.jpeg';

  /// [daUniversidade]: true = itens da biblioteca (emprestado_por_aluno_id
  /// nulo); false = acervo dos alunos. [categoria] usa os nomes de [tipos].
  Future<List<Produto>> listar({required bool daUniversidade, String? categoria}) {
    return executar(() async {
      var consulta = _client.from('produtos').select();
      consulta = daUniversidade
          ? consulta.isFilter('emprestado_por_aluno_id', null)
          : consulta.not('emprestado_por_aluno_id', 'is', null);
      if (categoria != null) {
        consulta = consulta.eq('tipo', tipos[categoria] ?? categoria);
      }
      final dados = await consulta.order('nome');
      final nomes = daUniversidade ? <String, String>{} : await nomesDosAlunos(_client);

      return dados.map((p) {
        final caminho = p['imagem_path'] as String?;
        return Produto(
          id: p['id'] as String,
          nome: p['nome'] as String,
          descricao: p['descricao'] as String,
          preco: 0, // não existe preço no banco
          imagem: caminho == null
              ? imagemPadrao
              : _client.storage.from('produtos').getPublicUrl(caminho),
          estado: _estados[p['estado']] ?? p['estado'] as String,
          quantidade: 1, // cada linha de produtos é um item
          emprestado: p['emprestado'] as bool,
          alunoNome: nomes[p['emprestado_por_aluno_id']] ?? '',
          tipo: p['tipo'] as String,
        );
      }).toList();
    }, 'Não foi possível carregar os itens.');
  }

  Future<bool> ehFavorito(String produtoId) {
    return executar(() async {
      final dado = await _client
          .from('favoritos')
          .select('produto_id')
          .eq('produto_id', produtoId)
          .maybeSingle();
      return dado != null;
    }, 'Não foi possível carregar os favoritos.');
  }

  /// aluno_id é preenchido pelo banco (default auth.uid()).
  Future<void> favoritar(String produtoId, bool favoritar) {
    return executar(() async {
      if (favoritar) {
        await _client.from('favoritos').insert({'produto_id': produtoId});
      } else {
        await _client.from('favoritos').delete().eq('produto_id', produtoId);
      }
    }, 'Não foi possível atualizar os favoritos.');
  }

  /// Item do acervo dos alunos, emprestado pelo aluno logado.
  Future<void> cadastrarNoAcervo({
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
        'emprestado_por_aluno_id': _client.auth.currentUser?.id,
      }),
      'Não foi possível cadastrar o item.',
    );
  }

  /// Pega o item emprestado até [dataEntrega] (função emprestar_produto).
  Future<void> reservar(String produtoId, DateTime dataEntrega) async {
    try {
      await _client.rpc('emprestar_produto', params: {
        'p_produto_id': produtoId,
        'p_data_entrega': dataEntrega.toIso8601String().substring(0, 10),
      });
    } on PostgrestException catch (e) {
      // A função do banco já devolve a mensagem pronta (ex.: "Produto já está emprestado").
      throw AppException(e.message, e);
    } catch (e) {
      throw AppException('Não foi possível reservar o item.', e);
    }
  }
}
