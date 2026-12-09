class Topico {
  const Topico({
    required this.id,
    required this.autorId,
    required this.titulo,
    required this.descricao,
    required this.tema,
    required this.criadoEm,
    this.totalComentarios = 0,
  });

  final String id;
  final String autorId;
  final String titulo;
  final String descricao;
  final String tema;
  final DateTime criadoEm;
  final int totalComentarios;

  factory Topico.fromMap(Map<String, dynamic> map) {
    // Quando a consulta usa "comentarios(count)", o Supabase devolve
    // [{count: N}] dentro da chave "comentarios".
    var total = 0;
    final contagem = map['comentarios'];
    if (contagem is List && contagem.isNotEmpty) {
      total = (contagem.first['count'] as num?)?.toInt() ?? 0;
    }

    // O tema vem das palavras relacionadas: topico_palavras(palavras_relacionadas(nome)).
    final palavras = [
      for (final p in (map['topico_palavras'] as List? ?? const []))
        p['palavras_relacionadas']['nome'] as String,
    ];

    return Topico(
      id: map['id'] as String,
      autorId: map['aluno_id'] as String,
      titulo: map['nome'] as String,
      descricao: '', // a tabela topicos_forum não tem descrição
      tema: palavras.join(', '),
      criadoEm: DateTime.parse(map['created_at'] as String).toLocal(),
      totalComentarios: total,
    );
  }
}