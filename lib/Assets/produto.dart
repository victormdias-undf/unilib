// Classe que define a entidade do produto para que seja salvo no banco de dados

class Produto {
  final String id; //uuid no Supabase
  final String nome;
  final String descricao;
  final String imagem;
  final String estado;
  final int quantidade;
  final bool emprestado;
  // Aw for do acervo dos alunos
  final String alunoNome;
  final String alunoContato;
  final String tipo;

  Produto({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.imagem,
    required this.estado,
    required this.quantidade,
    required this.emprestado,
    this.alunoNome = "",
    this.alunoContato = "",
    this.tipo = "",
  });
}
