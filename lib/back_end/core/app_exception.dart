import 'package:supabase_flutter/supabase_flutter.dart';

///  Aqui é para caso dê um erro, possa ser exibido essa mensagem no front
class AppException implements Exception {
  const AppException(this.mensagem, [this.causa]);

  final String mensagem;
  final Object? causa;

  @override
  String toString() => mensagem;
}

/// Executa uma função e retorna a mensagem de erro.
Future<T> executar<T>(Future<T> Function() acao, String mensagemErro) async {
  try {
    return await acao();
  } on AppException {
    rethrow;
  } on PostgrestException catch (e) {
    throw AppException(mensagemErro, e);
  } on StorageException catch (e) {
    throw AppException(mensagemErro, e);
  } catch (e) {
    throw AppException(mensagemErro, e);
  }
}