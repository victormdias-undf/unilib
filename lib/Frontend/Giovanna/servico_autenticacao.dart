
import 'package:supabase_flutter/supabase_flutter.dart';

// Dados que a tela pode receber após o login.
class Usuario {
  final String cpf;
  final String email;

  const Usuario({
    required this.cpf,
    required this.email,
  });
}

// Possíveis resultados do cadastro.
enum ResultadoCadastro {
  sucesso,
  cpfInvalido,
  senhaCurta,
  emailInvalido,
  cpfJaCadastrado,
}

// Serviço responsável pelo cadastro e login.
// As contas ficam no Supabase Auth, que guarda a senha com hash
// (antes ficavam em memória, com hash PBKDF2 feito aqui).
class ServicoAutenticacao {
  // SENHA MÍNIMA: 4 CARACTERES
  // (o Supabase pode exigir mais; nesse caso o cadastro devolve senhaCurta)
  static const int minimoSenha = 4;

  // Só é lido quando precisa falar com o Supabase, assim as validações
  // funcionam sem o Supabase iniciado (testes).
  SupabaseClient get _cliente => Supabase.instance.client;

  // Remove pontos e traços do CPF.
  static String somenteNumeros(String texto) {
    return texto.replaceAll(RegExp(r'\D'), '');
  }

  // VERIFICA SE O CPF É VÁLIDO
  static bool cpfValido(String texto) {
    final cpf = somenteNumeros(texto);

    if (cpf.length != 11) {
      return false;
    }

    // Rejeita CPFs com todos os números iguais.
    if (cpf.split('').every(
      (digito) => digito == cpf[0],
    )) {
      return false;
    }

    // Calcula os dígitos verificadores.
    int digito(int quantidade) {
      var soma = 0;

      for (var i = 0; i < quantidade; i++) {
        soma += int.parse(cpf[i]) *
            (quantidade + 1 - i);
      }

      final resultado = (soma * 10) % 11;

      return resultado == 10 ? 0 : resultado;
    }

    return digito(9) == int.parse(cpf[9]) &&
        digito(10) == int.parse(cpf[10]);
  }

  // VERIFICA O FORMATO DO E-MAIL
  static bool emailValido(String texto) {
    final email = texto.trim();

    return RegExp(
      r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
    ).hasMatch(email);
  }

  // CADASTRA UM NOVO USUÁRIO
  Future<ResultadoCadastro> cadastrar({
    required String cpf,
    required String email,
    required String senha,
  }) async {
    final numero = somenteNumeros(cpf);

    // Verifica o CPF.
    if (!cpfValido(numero)) {
      return ResultadoCadastro.cpfInvalido;
    }

    // E-mail obrigatório.
    if (!emailValido(email)) {
      return ResultadoCadastro.emailInvalido;
    }

    // Senha com pelo menos 4 caracteres.
    if (senha.length < minimoSenha) {
      return ResultadoCadastro.senhaCurta;
    }

    // Salva o novo usuário no Supabase. O trigger handle_new_user
    // cria a linha em public.alunos com o CPF enviado em data.
    try {
      await _cliente.auth.signUp(
        email: email.trim(),
        password: senha,
        data: {'cpf': numero, 'nome': ''},
      );
    } on AuthWeakPasswordException {
      return ResultadoCadastro.senhaCurta;
    } on AuthException {
      // O banco recusa CPF repetido (alunos.cpf é unique).
      return ResultadoCadastro.cpfJaCadastrado;
    }

    return ResultadoCadastro.sucesso;
  }

  // REALIZA O LOGIN (o Supabase Auth entra por e-mail)
  Future<Usuario?> entrar({
    required String email,
    required String senha,
  }) async {
    try {
      final resposta = await _cliente.auth.signInWithPassword(
        email: email.trim(),
        password: senha,
      );

      final usuario = resposta.user;

      if (usuario == null) {
        return null;
      }

      // Retorna o usuário se a senha estiver correta.
      return Usuario(
        cpf: usuario.userMetadata?['cpf'] as String? ?? '',
        email: usuario.email ?? email.trim(),
      );
    } on AuthException {
      return null;
    }
  }

  // ENCERRA A SESSÃO
  Future<void> sair() => _cliente.auth.signOut();
}
