
import 'package:flutter/material.dart';

import 'Catalog/BibliotecaUniversidade/Catalog.dart';
import 'Catalog/biblioAlunos/CatalogAlunos.dart';
import 'Perfil.dart';
import 'Protocolo.dart';

const Color primaryColor = Color(0xFFD8D6FF);
const Color secondaryColor = Color(0xFF6650A4);

// ===============================
// MENU DE NAVEGAÇÃO
// ===============================

PopupMenuItem<String> _menuItem(
    String texto, IconData icone, Color cor) {
  return PopupMenuItem<String>(
    value: texto,
    child: Row(
      children: [
        Icon(icone, color: cor),
        const SizedBox(width: 10),
        Text(
          texto,
          style: TextStyle(
            color: cor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

void _navegarMenu(BuildContext context, String opcao) {
  if (opcao == 'Universidade') {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const BibliotecaPage(),
      ),
    );
  } else if (opcao == 'Acervo Alunos') {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const AcervoAlunosPage(),
      ),
    );
  } else if (opcao == 'Fórum') {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const ForumPage(),
      ),
    );
  } else if (opcao == 'Perfil') {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const PerfilPage(),
      ),
    );
  } else if (opcao == 'Protocolo') {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProtocoloPage(),
      ),
    );
  }
  }


Widget _menuForum(BuildContext context) {
  return PopupMenuButton<String>(
    icon: const Icon(
      Icons.menu,
      color: secondaryColor,
      size: 30,
    ),
    color: primaryColor,
    onSelected: (opcao) => _navegarMenu(context, opcao),
    itemBuilder: (context) => [
      _menuItem('Universidade', Icons.account_balance, secondaryColor),
      _menuItem('Acervo Alunos', Icons.groups, secondaryColor),
      _menuItem('Fórum', Icons.forum, secondaryColor),
      _menuItem('Protocolo', Icons.description, secondaryColor),
      _menuItem('Perfil', Icons.person, secondaryColor),
    ],
  );
}

// ===============================
// TELA INICIAL DO FÓRUM
// ===============================

class ForumPage extends StatefulWidget {
  const ForumPage({super.key});

  @override
  State<ForumPage> createState() => _ForumPageState();
}

class _ForumPageState extends State<ForumPage> {
  final TextEditingController pesquisaController =
      TextEditingController();

  final List<Map<String, String>> publicacoes = [
    {
      'titulo': 'Título',
      'tema': 'Tema',
    },
    {
      'titulo': 'Título',
      'tema': 'Tema',
    },
  ];

  String pesquisa = '';

  @override
  void dispose() {
    pesquisaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final publicacoesFiltradas = publicacoes.where((publicacao) {
      return publicacao['titulo']!
              .toLowerCase()
              .contains(pesquisa.toLowerCase()) ||
          publicacao['tema']!
              .toLowerCase()
              .contains(pesquisa.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: primaryColor,
        elevation: 0,
        title: const Text(
          'UniLib',
          style: TextStyle(
            color: secondaryColor,
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          _menuForum(context),
          const SizedBox(width: 15),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: pesquisaController,
                    onChanged: (valor) {
                      setState(() {
                        pesquisa = valor;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Pesquisar...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding:
                          const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                TextButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Filtro'),
                        content: const Text(
                          'Os filtros do fórum serão configurados posteriormente.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(context),
                            child: const Text('Fechar'),
                          ),
                        ],
                      ),
                    );
                  },
                  child: const Text(
                    'Filtro',
                    style: TextStyle(
                      color: secondaryColor,
                      fontSize: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView.builder(
              itemCount: publicacoesFiltradas.length,
              itemBuilder: (context, index) {
                final publicacao = publicacoesFiltradas[index];

                return InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ForumDetalhesPage(
                          titulo: publicacao['titulo']!,
                          tema: publicacao['tema']!,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    height: 190,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: primaryColor,
                          width: 1.5,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 115,
                          height: 145,
                          decoration: BoxDecoration(
                            color: primaryColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.image,
                            size: 40,
                            color: secondaryColor,
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            mainAxisAlignment:
                                MainAxisAlignment.start,
                            children: [
                              const SizedBox(height: 5),
                              Text(
                                publicacao['titulo']!,
                                style: const TextStyle(
                                  fontSize: 23,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 15),
                              Text(
                                publicacao['tema']!,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontStyle: FontStyle.italic,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryColor,
        foregroundColor: secondaryColor,
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Criação de publicação em breve'),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ===============================
// DETALHES DA PUBLICAÇÃO
// ===============================

class ForumDetalhesPage extends StatefulWidget {
  final String titulo;
  final String tema;

  const ForumDetalhesPage({
    super.key,
    required this.titulo,
    required this.tema,
  });

  @override
  State<ForumDetalhesPage> createState() =>
      _ForumDetalhesPageState();
}

class _ForumDetalhesPageState extends State<ForumDetalhesPage> {
  final TextEditingController comentarioController =
      TextEditingController();

  final List<String> comentarios = [];

  @override
  void dispose() {
    comentarioController.dispose();
    super.dispose();
  }

  void adicionarComentario() {
    final texto = comentarioController.text.trim();

    if (texto.isEmpty) return;

    setState(() {
      comentarios.add(texto);
      comentarioController.clear();
    });

    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: primaryColor,
        elevation: 0,
        title: const Text(
          'UniLib',
          style: TextStyle(
            color: secondaryColor,
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          _menuForum(context),
          const SizedBox(width: 15),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.titulo,
              style: const TextStyle(
                fontSize: 28,
                color: Colors.black87,
              ),
            ),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.4),
                border: Border.all(color: primaryColor),
              ),
              child: Text(
                widget.tema,
                style: const TextStyle(
                  fontSize: 18,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),

            const SizedBox(height: 15),

            Container(
              width: double.infinity,
              height: 230,
              color: primaryColor,
              child: const Center(
                child: Text(
                  'Foto caso desejado',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 27,
                    color: secondaryColor,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            Container(
              width: double.infinity,
              constraints: const BoxConstraints(
                minHeight: 180,
              ),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.08),
                border: Border.all(
                  color: Colors.grey.withOpacity(0.2),
                ),
              ),
              child: const Text(
                'Texto...',
                style: TextStyle(
                  fontSize: 22,
                  fontStyle: FontStyle.italic,
                  color: Colors.grey,
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Comentários existentes

            ...comentarios.map(
              (comentario) => Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.12),
                  border: Border.all(
                    color: Colors.grey.withOpacity(0.2),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CircleAvatar(
                      backgroundColor: primaryColor,
                      child: Icon(
                        Icons.person,
                        color: secondaryColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        comentario,
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Campo de comentário

            TextField(
              controller: comentarioController,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Comente',
                hintStyle: const TextStyle(
                  fontSize: 22,
                  fontStyle: FontStyle.italic,
                ),
                filled: true,
                fillColor: Colors.grey.withOpacity(0.12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: IconButton(
                  onPressed: adicionarComentario,
                  icon: const Icon(
                    Icons.send,
                    color: secondaryColor,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}
