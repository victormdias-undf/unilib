// Entity para o comentário do fórum
// Relacionada com o topico
class Comentario {
  const Comentario({
    required this.id,
    required this.topicoId,
    required this.autorId,
    required this.texto,
    required this.criadoEm,
  });

  final String id;
  final String topicoId;
  final String autorId;
  final String texto;
  final DateTime criadoEm;

  factory Comentario.fromMap(Map<String, dynamic> map) {
    return Comentario(
      id: map['id'] as String,
      topicoId: map['topico_id'] as String,
      autorId: map['aluno_id'] as String,
      texto: map['comentario'] as String,
      criadoEm: DateTime.parse(map['created_at'] as String).toLocal(),
    );
  }
}
