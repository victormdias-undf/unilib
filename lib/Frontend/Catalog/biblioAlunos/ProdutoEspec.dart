import 'package:flutter/material.dart';
import '../../../Assets/produto.dart';
import 'package:unilib/back_end/core/app_exception.dart';
import 'package:unilib/back_end/produto/produto_service.dart';
class ProdutoPage extends StatefulWidget {
  final Produto produto;
  const ProdutoPage({super.key, required this.produto});

  @override
  State<ProdutoPage> createState() => _ProdutoPageState();
}

class _ProdutoPageState extends State<ProdutoPage> {
  bool estaFavoritado = false;

  @override
  void initState() {
    super.initState();
    ProdutoService().ehFavorito(widget.produto.id).then((valor) {
      if (mounted) setState(() => estaFavoritado = valor);
    }).catchError((_) {});
  }

  void _aviso(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _favoritar() async {
    try {
      await ProdutoService().favoritar(widget.produto.id, !estaFavoritado);
      if (!mounted) return;
      setState(() {
        estaFavoritado = !estaFavoritado;
      });
    } on AppException catch (e) {
      if (mounted) _aviso(e.mensagem);
    }
  }

  Future<void> _reservar() async {
    final hoje = DateTime.now();
    final data = await showDatePicker(
      context: context,
      helpText: "Devolver até",
      initialDate: hoje.add(const Duration(days: 7)),
      firstDate: hoje,
      lastDate: hoje.add(const Duration(days: 90)), // shortcut: prazo máximo fixo; trocar se a biblioteca definir uma regra
    );
    if (data == null) return;
    try {
      await ProdutoService().reservar(widget.produto.id, data);
      if (!mounted) return;
      _aviso("Reservado! Devolva até ${data.day}/${data.month}/${data.year}.");
      Navigator.pop(context);
    } on AppException catch (e) {
      if (mounted) _aviso(e.mensagem);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFFD8D6FF);
    const Color secondaryColor = Color(0xFF6650A4);
    const String titleFont = "Irish";
    
    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryColor,
        elevation: 0,
        title: const Text(
          "Produto",
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w500,
            color: secondaryColor,
            fontFamily: titleFont
          ),
        ),

      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  widget.produto.nome,
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Image(image: widget.produto.imagem.startsWith('http') ? NetworkImage(widget.produto.imagem) : AssetImage(widget.produto.imagem)),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.produto.descricao,
                      style: const TextStyle(fontSize: 15),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.produto.estado,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight(600)),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Quantidade: ${widget.produto.quantidade}",
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight(600)),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Disponível: ${widget.produto.emprestado ? "Não" : "Sim"}",
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight(600)),
                    ),
                    const SizedBox(height: 20),
                    // Dados do aluno que está emprestando
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: primaryColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Aluno que está emprestando",
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: secondaryColor),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(Icons.person, color: secondaryColor),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  widget.produto.alunoNome,
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight(600)),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.phone, color: secondaryColor),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  widget.produto.alunoContato,
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight(600)),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Column(
                  children: [
                    TextButton(
                      onPressed: _favoritar,
                      style: TextButton.styleFrom(
                        foregroundColor: secondaryColor,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            "Favoritar",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            estaFavoritado ? Icons.star : Icons.star_border,
                            size: 22,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: widget.produto.emprestado ? null : _reservar,
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: secondaryColor,
                          textStyle: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: const Text("Reservar"),
                      ),
                    ),
                    SizedBox(height: 80,)
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
