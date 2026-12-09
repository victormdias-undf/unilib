
import 'package:flutter/material.dart';
import 'package:unilib/Assets/produto.dart';
import 'package:unilib/back_end/produto/produto_service.dart';
import 'package:unilib/Frontend/Catalog/BibliotecaUniversidade/ProdutoEspec.dart';

class PaginaCatalogoCategoria extends StatefulWidget {
  final String categoria;

  const PaginaCatalogoCategoria({
    super.key,
    required this.categoria,
  });

  @override
  State<PaginaCatalogoCategoria> createState() =>
      _PaginaCatalogoCategoriaState();
}

class _PaginaCatalogoCategoriaState
    extends State<PaginaCatalogoCategoria> {

  String pesquisa = '';

  // Itens da Universidade nesta categoria, vindos do banco de dados.
  List<Produto> itens = [];

  @override
  void initState() {
    super.initState();
    ProdutoService().listar(daUniversidade: true, categoria: widget.categoria).then((produtos) {
      if (mounted) setState(() => itens = produtos);
    }).catchError((erro) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro.toString())));
    });
  }

  @override
  Widget build(BuildContext context) {

    // Filtra os itens pelo nome.
    final itensFiltrados = itens.where((item) {
      return item.nome.toLowerCase().contains(
        pesquisa.toLowerCase(),
      );
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,

      // CABEÇALHO
      appBar: AppBar(
        backgroundColor: const Color(0xFFDCD9FF),

        iconTheme: const IconThemeData(
          color: Color(0xFF493A80),
        ),

        title: Row(
          children: [
            Image.asset(
              'imagens/logo_unilib.png',
              width: 85,
              height: 35,
              fit: BoxFit.contain,
            ),

            const SizedBox(width: 10),

            Expanded(
              child: Text(
                widget.categoria,
                style: const TextStyle(
                  fontSize: 17,
                  color: Color(0xFF493A80),
                ),
              ),
            ),
          ],
        ),
      ),

      body: Column(
        children: [

          // campo pesquisa
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: (texto) {
                setState(() {
                  pesquisa = texto;
                });
              },

              decoration: InputDecoration(
                hintText: 'Pesquisar ${widget.categoria}...',
                prefixIcon: const Icon(Icons.search),

                filled: true,
                fillColor: const Color(0xFFF2F2F6),

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // lista de itens
          Expanded(
            child: itensFiltrados.isEmpty
                ? const Center(
                    child: Text(
                      'Nenhum item encontrado.',
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, tamanho) {

                      final colunas =
                          tamanho.maxWidth < 600 ? 3 : 4;

                      return GridView.builder(
                        padding: const EdgeInsets.all(12),

                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: colunas,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 14,
                          mainAxisExtent: 180,
                        ),

                        itemCount: itensFiltrados.length,

                        itemBuilder: (context, indice) {

                          final produto = itensFiltrados[indice];
                          final nome = produto.nome;

                          return InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => ProdutoPage(produto: produto)),
                              );
                            },

                            child: Column(
                              children: [

                                // IMAGEM DO ITEM
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: const Color.fromARGB(255, 223, 198, 195),
                                      borderRadius:
                                          BorderRadius.circular(4),
                                      image: DecorationImage(
                                        image: produto.imagem.startsWith('http') ? NetworkImage(produto.imagem) : AssetImage(produto.imagem),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 5),

                                // NOME
                                Text(
                                  nome,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),

                                const SizedBox(height: 3),

                                // DISPONIBILIDADE
                                Text(
                                  produto.emprestado ? 'Emprestado' : 'Disponível',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: produto.emprestado ? Colors.red : Colors.green,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
