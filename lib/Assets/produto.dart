class Produto {
  final String id; // uuid no Supabase
  final String nome;
  final String descricao;
  final double preco;
  final String imagem;
  final String estado;
  final int quantidade;
  final bool emprestado;
  // Usados apenas no Acervo Alunos
  final String alunoNome;
  final String alunoContato;
  // livro, eletronico, itens_gerais ou sala (coluna produtos.tipo)
  final String tipo;

  Produto({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.preco,
    required this.imagem,
    required this.estado,
    required this.quantidade,
    required this.emprestado,
    this.alunoNome = "",
    this.alunoContato = "",
    this.tipo = "",
  });
}
