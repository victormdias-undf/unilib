class Protocolo {
  const Protocolo({
    required this.id,
    required this.autorId,
    required this.titulo,
    required this.descricao,
    required this.criadoEm,
  });

  final String id;
  final String autorId;
  final String titulo;
  final String descricao;
  final DateTime criadoEm;

  // Colunas reais da tabela protocolos: aluno_id, mensagem e created_at.
  factory Protocolo.fromMap(Map<String, dynamic> map) {
    return Protocolo(
      id: map['id'] as String,
      autorId: map['aluno_id'] as String,
      titulo: map['titulo'] as String,
      descricao: map['mensagem'] as String,
      criadoEm: DateTime.parse(map['created_at'] as String).toLocal(),
    );
  }
}
