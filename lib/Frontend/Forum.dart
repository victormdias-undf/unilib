
import 'package:flutter/material.dart';

import 'Catalog/BibliotecaUniversidade/Catalog.dart';
import 'Catalog/biblioAlunos/CatalogAlunos.dart';
import 'Perfil.dart';
import 'Protocolo.dart';
import 'Login.dart';
import 'package:unilib/back_end/auth/auth_service.dart';
import 'package:unilib/back_end/core/app_exception.dart';
import 'package:unilib/back_end/forum/forumservice.dart';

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
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const BibliotecaPage(),
      ),
      (route) => false,
    );
  } else if (opcao == 'Acervo Alunos') {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const AcervoAlunosPage(),
      ),
      (route) => false,
    );
  } else if (opcao == 'Fórum') {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const ForumPage(),
      ),
    );
  } else if (opcao == 'Perfil') {
    Navigator.pushReplacement(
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
  } else if (opcao == 'Sair') {
    AuthService().sair();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginPage(),
      ),
      (route) => false,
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
      _menuItem('Sair', Icons.logout, secondaryColor),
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

  List<Map<String, String>> publicacoes = [];

  String pesquisa = '';

  @override
  void initState() {
    super.initState();
    _carregarTopicos();
  }

  Future<void> _criarTopico() async {
    final tituloController = TextEditingController();
    final descricaoController = TextEditingController();
    int? palavraId;
    Map<int, String> temas = {};
    try {
      temas = await ForumService().listarPalavras();
    } catch (_) {}
    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Nova publicação'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: tituloController,
              decoration: const InputDecoration(hintText: 'Título'),
            ),
            TextField(
              controller: descricaoController,
              minLines: 3,
              maxLines: 6,
              decoration: const InputDecoration(hintText: 'Sobre o que é o tópico?'),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<int>(
              hint: const Text('Tema'),
              items: temas.entries
                  .map((t) => DropdownMenuItem(value: t.key, child: Text(t.value)))
                  .toList(),
              onChanged: (valor) => palavraId = valor,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await ForumService().criarTopico(
                  nome: tituloController.text,
                  descricao: descricaoController.text,
                  palavraId: palavraId,
                );
                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext);
                _carregarTopicos();
              } on AppException catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(e.mensagem)),
                );
              }
            },
            child: const Text('Publicar'),
          ),
        ],
      ),
    );
    // Sem dispose aqui: showDialog retorna antes da animação de saída terminar,
    // e o diálogo ainda redesenha os TextFields (ex.: botão voltar fecha o teclado).
  }

  // Busca os tópicos do banco
  void _carregarTopicos() {
    ForumService().listarTopicos().then((topicos) {
      if (!mounted) return;
      setState(() {
        publicacoes = [
          for (final t in topicos)
            {'id': t.id, 'titulo': t.titulo, 'tema': t.tema, 'descricao': t.descricao},
        ];
      });
    }).catchError((e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    });
  }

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
                          topicoId: publicacao['id']!,
                          titulo: publicacao['titulo']!,
                          tema: publicacao['tema']!,
                          descricao: publicacao['descricao']!,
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
        onPressed: _criarTopico,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ===============================
// DETALHES DA PUBLICAÇÃO
// ===============================

class ForumDetalhesPage extends StatefulWidget {
  final String topicoId;
  final String titulo;
  final String tema;
  final String descricao;

  const ForumDetalhesPage({
    super.key,
    required this.topicoId,
    required this.titulo,
    required this.tema,
    required this.descricao,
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
  void initState() {
    super.initState();
    // Carrega os comentários que já existem no tópico
    ForumService().listarComentarios(widget.topicoId).then((lista) {
      if (!mounted) return;
      setState(() {
        comentarios.addAll(lista.map((c) => c.texto));
      });
    }).catchError((_) {});
  }

  @override
  void dispose() {
    comentarioController.dispose();
    super.dispose();
  }

  Future<void> adicionarComentario() async {
    final texto = comentarioController.text.trim();

    if (texto.isEmpty) return;

    try {
      await ForumService().comentar(widget.topicoId, texto);
    } on AppException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.mensagem)),
      );
      return;
    }

    if (!mounted) return;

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
              child: Text(
                widget.descricao,
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.black87,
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
