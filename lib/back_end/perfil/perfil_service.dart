import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:unilib/Assets/produto.dart';
import 'package:unilib/back_end/core/alunos.dart';
import 'package:unilib/back_end/core/app_exception.dart';

// Backend da tela de perfil: dados do aluno, itens que ele pegou e os favoritos
class PerfilService {
  PerfilService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  static const _estados = {
    'bom': 'Bom estado',
    'mediano': 'Estado mediano',
    'pessimo': 'Péssimo estado',
  };

  String _exigirLogin() {
    final id = _client.auth.currentUser?.id;
    if (id == null) {
      throw const AppException('Você precisa estar logado para continuar.');
    }
    return id;
  }

  /// Pega o nome, email e cpf do aluno logado (o RLS só deixa ver o próprio cadastro)
  Future<Map<String, dynamic>> meusDados() {
    final id = _exigirLogin();
    return executar(
      () => _client.from('alunos').select('nome, email, cpf').eq('id', id).single(),
      'Não foi possível carregar seus dados.',
    );
  }

  /// O aluno só tem permissão de alterar o nome, email e cpf ficam com a universidade
  Future<void> alterarNome(String nome) {
    final id = _exigirLogin();
    if (nome.trim().length < 3) {
      throw const AppException('O nome precisa ter ao menos 3 caracteres.');
    }
    return executar(
      () => _client.from('alunos').update({'nome': nome.trim()}).eq('id', id),
      'Não foi possível alterar o nome.',
    );
  }

  /// Troca a senha pelo próprio supabase auth, igual no cadastro
  Future<void> trocarSenha({required String senha, required String confirmacao}) {
    _exigirLogin();
    if (senha.length < 6) {
      throw const AppException('A senha precisa ter ao menos 6 caracteres.');
    }
    if (senha != confirmacao) {
      throw const AppException('As senhas não são iguais.');
    }
    return executar(
      () => _client.auth.updateUser(UserAttributes(password: senha)),
      'Não foi possível trocar a senha. Tente uma senha diferente da atual.',
    );
  }

  /// Itens que estão com o aluno agora (aluno_id é quem pegou emprestado)
  Future<List<Produto>> emPosse() {
    final id = _exigirLogin();
    return executar(() async {
      final dados = await _client
          .from('produtos')
          .select()
          .eq('aluno_id', id)
          .order('data_entrega');
      final nomes = await nomesDosAlunos(_client);
      return dados.map((p) => _paraProduto(p, nomes)).toList();
    }, 'Não foi possível carregar os itens em sua posse.');
  }

  /// Aqui ele busca os favoritos já com o produto junto (favoritos tem a FK pra produtos)
  Future<List<Produto>> favoritos() {
    _exigirLogin();
    return executar(() async {
      final dados = await _client
          .from('favoritos')
          .select('produtos(*)')
          .order('created_at', ascending: false);
      final nomes = await nomesDosAlunos(_client);
      return dados
          .map((f) => _paraProduto(f['produtos'] as Map<String, dynamic>, nomes))
          .toList();
    }, 'Não foi possível carregar seus favoritos.');
  }

  // Mesmo jeito que o ProdutoService monta o produto na listagem
  Produto _paraProduto(Map<String, dynamic> p, Map<String, String> nomes) {
    final caminho = p['imagem_path'] as String?;
    return Produto(
      id: p['id'] as String,
      nome: p['nome'] as String,
      descricao: p['descricao'] as String,
      imagem: caminho == null
          ? 'assets/placeholder.png'
          : _client.storage.from('produtos').getPublicUrl(caminho),
      estado: _estados[p['estado']] ?? p['estado'] as String,
      quantidade: 1,
      emprestado: p['emprestado'] as bool,
      alunoNome: nomes[p['emprestado_por_aluno_id']] ?? '',
      tipo: p['tipo'] as String,
    );
  }
}
