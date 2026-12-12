import 'package:flutter/material.dart';
import 'ProdutoEspec.dart';
import 'CadastrarItem.dart';
import '../../../Assets/produto.dart';
import '../../Login.dart';
import 'package:unilib/back_end/auth/auth_service.dart';
import 'package:unilib/back_end/produto/produto_service.dart';
import '../BibliotecaUniversidade/Catalog.dart';
import '../../Forum.dart';
import '../../Protocolo.dart';
import '../../Perfil.dart';
class AcervoAlunosPage extends StatelessWidget {
  const AcervoAlunosPage({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFFD8D6FF);
    const Color secondaryColor = Color(0xFF6650A4);
    const Color placeholderColor = Color.fromARGB(255, 167, 150, 239);
    const String titleFont = "Irish";
    return Scaffold(
      backgroundColor: Colors.white,

      floatingActionButton: FloatingActionButton(
        backgroundColor: secondaryColor,
        tooltip: "Cadastrar item",
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () async {
          final salvou = await Navigator.push<bool>(context, MaterialPageRoute(builder: (context) => const CadastrarItemPage()));
          // Reabre a página para a lista buscar o item novo
          if (salvou == true && context.mounted) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const AcervoAlunosPage()));
          }
        },
      ),

      appBar: AppBar(
        backgroundColor: primaryColor,
        elevation: 0,

        title: const Text(
          "Acervo dos alunos",
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w500,
            color: secondaryColor,
            fontFamily: titleFont
          ),
        ),

        actions: [
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.menu,
              color: secondaryColor,
              size: 30,
            ),
            color: primaryColor,
            onSelected: (opcao) {
              if (opcao == "Universidade") {
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const BibliotecaPage()));
              }else if(opcao == "Sair"){
                AuthService().sair();
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginPage()));
              } else if (opcao == "Fórum") {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ForumPage(),
                  ),
                );
              } else if (opcao == "Protocolo") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProtocoloPage(),
                    ),
                  );
              } else if (opcao == "Perfil") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PerfilPage(),
                    ),
                  );
              } else if (opcao != "Acervo Alunos") {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("$opcao em breve"),
                  ),
                );
              }
            },
            itemBuilder: (context) => [
              _menuItem("Universidade", Icons.account_balance, secondaryColor),
              _menuItem("Acervo Alunos", Icons.groups, secondaryColor),
              _menuItem("Fórum", Icons.forum, secondaryColor),
              _menuItem("Protocolo", Icons.description, secondaryColor),
              _menuItem("Perfil", Icons.person, secondaryColor),
              _menuItem("Sair", Icons.logout, secondaryColor),
            ],
          ),

          const SizedBox(width: 10),
        ],
      ),

      body: Column(
        children: [
          // Barra de pesquisa e filtro
          Container(
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F2F7),
              border: Border(
                bottom: BorderSide(
                  color: Colors.grey.shade300,
                ),
              ),
            ),

            child: Row(
              children: [
                const SizedBox(width: 12),

                Icon(
                  Icons.search,
                  color: Colors.grey.shade600,
                  size: 20,
                ),

                const SizedBox(width: 8),

                const Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: "Pesquisar...",
                      hintStyle: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),

                Container(
                  width: 1,
                  height: double.infinity,
                  color: Colors.grey.shade400,
                ),

                TextButton(
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      builder: (context) {
                        return const SafeArea(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Text(
                              "Opções de filtro",
                              style: TextStyle(
                                fontSize: 20,
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },

                  style: TextButton.styleFrom(
                    foregroundColor: Colors.grey.shade700,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                    ),
                  ),

                  child: const Text(
                    "Filtro",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Lista de categorias
          Expanded(
            child: ListView(
              padding: EdgeInsets.only(
                top: 8,
                bottom: 16 + MediaQuery.of(context).padding.bottom,
              ),

              children: [
                _buildCategory(
                  "Livros",
                  placeholderColor,
                ),

                _buildCategory(
                  "Eletrônicos",
                  placeholderColor,
                ),

                _buildCategory(
                  "Itens Gerais",
                  placeholderColor,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  PopupMenuItem<String> _menuItem(String texto, IconData icone, Color cor) {
    return PopupMenuItem<String>(
      value: texto,
      child: Row(
        children: [
          Icon(icone, color: cor),
          const SizedBox(width: 10),
          Text(texto, style: TextStyle(color: cor, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildCategory(String title, Color placeholderColor) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 18,
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
            ),

            child: Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black,
              ),
            ),
          ),

          const SizedBox(height: 5),

          SizedBox(
            height: 200,

            child: FutureBuilder<List<Produto>>(
              future: ProdutoService().listar(daUniversidade: false, categoria: title),
              builder: (context, snapshot) {
                if (snapshot.hasError) return Center(child: Text(snapshot.error.toString()));
                final produtos = snapshot.data ?? [];
                return ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
              ),

              itemCount: produtos.length,

              itemBuilder: (context, index) {
                return _item(produtos[index].imagem, produtos[index].nome, produtos[index], context);
              },
            );
              },
            ),
          ),
        ],
      ),
    );
  }
  Widget _item(String imagePath, String title, Produto produto, BuildContext context){
    return GestureDetector(
      onTap: (){
        // o produto já vem do Supabase (ProdutoService.listar)
        Navigator.push(context, MaterialPageRoute(builder: (context) =>  ProdutoPage(produto: produto,)));

      },
      child:SizedBox(
      width: 150,
      height: 200,
      child:Padding(padding: EdgeInsetsGeometry.all(5),
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          color: Color.fromARGB(255, 170, 177, 179)
        ),
        child: Center(
          child: Column(
          children: [
            Container(width: 150, height: 170, decoration: BoxDecoration(
              image: DecorationImage(image: imagePath.startsWith('http') ? NetworkImage(imagePath) : AssetImage(imagePath))
              ),
            ),
            Text(title)
            

          ],
        ),
        )
      ),
      )
    )
    );
  }
}