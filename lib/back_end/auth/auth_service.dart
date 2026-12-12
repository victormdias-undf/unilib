import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:unilib/back_end/admin/relatorio_service.dart';
import 'package:unilib/back_end/core/app_exception.dart';

/// Aqui implementamos: Login, cadastro e saída (Supabase Auth).
class AuthService {
  AuthService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  /// Aqui ele cria a conta.
  /// true se já ficou logado; 
  /// false se o Supabase exigir confirmação por e-mail antes do primeiro login.
  /// Aqui são métodos prontos do supabase auth, por isso não há uma interação direta com o banco
  Future<bool> cadastrar({
    required String nome,
    required String email,
    required String cpf,
    required String senha,
  }) {
    return executar(() async {
      final resposta = await _client.auth.signUp(
        email: email.trim(),
        password: senha,
        data: {'cpf': cpf.replaceAll(RegExp(r'\D'), ''), 'nome': nome.trim()},
      );
      return resposta.session != null;
    }, 'Não foi possível criar a conta. Confira se o CPF ou o e-mail já foram cadastrados.');
  }

  Future<void> entrar({required String email, required String senha}) {
    return executar(
      () => _client.auth.signInWithPassword(email: email.trim(), password: senha),
      'E-mail ou senha incorretos.',
    );
  }

  ///Login do painel: só passa quem for admin (Essa função é mais para demonsttração que de fato para uso, já  que a intenção
  /// seria a biblioteca ter sua própria página de acesso)
  Future<void> entrarAdmin({required String email, required String senha}) async {
    await entrar(email: email, senha: senha);
    try {
      await RelatorioService(client: _client).exigirAdmin();
    } catch (_) {
      await _client.auth.signOut();
      throw const AppException('Este usuário não é administrador da biblioteca.');
    }
  }

  /// true se o usuário logado está na table pública de admins
  Future<bool> ehAdmin() async {
    try {
      await RelatorioService(client: _client).exigirAdmin();
      return true;
    } catch (_) {
      return false;
    }
  }
/// Aqui ele recupera a senha por email de recuperação de senha do próprio supabase

  Future<void> recuperarSenha(String email) {
    return executar(
      () => _client.auth.resetPasswordForEmail(email.trim()),
      'Não foi possível enviar o e-mail de recuperação.',
    );
  }

  Future<void> sair() => _client.auth.signOut();
}
