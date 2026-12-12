

import 'package:flutter/material.dart';
import '../Assets/produto.dart';
import 'Catalog/biblioAlunos/ProdutoEspec.dart' as alunos;
import 'Catalog/BibliotecaUniversidade/ProdutoEspec.dart' as universidade;
import 'package:unilib/back_end/core/app_exception.dart';
import 'package:unilib/back_end/perfil/perfil_service.dart';
import 'package:unilib/back_end/auth/auth_service.dart';
import 'Catalog/BibliotecaUniversidade/Catalog.dart';
import 'Catalog/biblioAlunos/CatalogAlunos.dart';
import 'Forum.dart';
import 'Protocolo.dart';
import 'Login.dart';

class PerfilPage extends StatefulWidget {
  const PerfilPage({super.key});

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  String nome = 'Carregando...';
  String email = '';
  String cpf = '';
  List<Produto> pendentes = [];
  List<Produto> favoritados = [];

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  // Busca os dados do aluno, os itens que estão com ele e os favoritos
  void _carregar() {
    PerfilService().meusDados().then((dados) {
      if (!mounted) return;
      setState(() {
        nome = (dados['nome'] as String).isEmpty ? 'Sem nome' : dados['nome'] as String;
        email = dados['email'] as String;
        // deixa no formato 000.000.000-00
        final c = dados['cpf'] as String;
        cpf = '${c.substring(0, 3)}.${c.substring(3, 6)}.${c.substring(6, 9)}-${c.substring(9)}';
      });
    }).catchError((_) {});
    PerfilService().emPosse().then((lista) {
      if (mounted) setState(() => pendentes = lista);
    }).catchError((_) {});
    PerfilService().favoritos().then((lista) {
      if (mounted) setState(() => favoritados = lista);
    }).catchError((_) {});
  }

  Future<void> _trocarSenha() async {
    final senhaController = TextEditingController();
    final confirmarController = TextEditingController();

    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Alterar senha'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: senhaController,
              obscureText: true,
              decoration: const InputDecoration(hintText: 'Nova senha'),
            ),
            TextField(
              controller: confirmarController,
              obscureText: true,
              decoration: const InputDecoration(hintText: 'Confirmar senha'),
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
                await PerfilService().trocarSenha(
                  senha: senhaController.text,
                  confirmacao: confirmarController.text,
                );
                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Senha alterada!')),
                );
              } on AppException catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(e.mensagem)),
                );
              }
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );

    senhaController.dispose();
    confirmarController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color roxo = Color(0xFF6750A4);
    const Color lilas = Color(0xFFD8D6FF);

    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: lilas,
        elevation: 0,
        title: const Text(
          'Meu Perfil',
          style: TextStyle(
            color: roxo,
            fontSize: 26,
          ),
        ),
      actions: [
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.menu,
              color: roxo,
              size: 30,
            ),
            color: lilas,
            onSelected: (opcao) {
              if (opcao == "Universidade") {
                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const BibliotecaPage()), (route) => false);
              } else if (opcao == "Acervo Alunos") {
                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const AcervoAlunosPage()), (route) => false);
              } else if (opcao == "Fórum") {
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ForumPage()));
              } else if (opcao == "Protocolo") {
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ProtocoloPage()));
              } else if (opcao == "Sair") {
                AuthService().sair();
                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginPage()), (route) => false);
              }
            },
            itemBuilder: (context) => [
              _menuItem("Universidade", Icons.account_balance, roxo),
              _menuItem("Acervo Alunos", Icons.groups, roxo),
              _menuItem("Fórum", Icons.forum, roxo),
              _menuItem("Protocolo", Icons.description, roxo),
              _menuItem("Perfil", Icons.person, roxo),
              _menuItem("Sair", Icons.logout, roxo),
            ],
          ),
          const SizedBox(width: 15),
        ],
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(
            children: [
              const SizedBox(height: 20),

              // Foto de perfil
              const CircleAvatar(
                radius: 55,
                backgroundColor: lilas,
                child: Icon(
                  Icons.person,
                  size: 65,
                  color: roxo,
                ),
              ),

              const SizedBox(height: 30),

              // Informações pessoais
              _campoPerfil('Nome', nome),

              _campoPerfil('Senha', '••••••••',
                  mostrarBotao: true),

              _campoPerfil('E-mail', email),

              _campoPerfil('CPF', cpf),

              const SizedBox(height: 25),

              // Itens pendentes
              _secaoItens(context, 'Itens Pendentes', pendentes),

              const SizedBox(height: 25),

              // Itens favoritados
              _secaoItens(context, 'Itens Favoritados', favoritados),
            ],
          ),
        ),
      ),
    );
  }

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

  Widget _campoPerfil(
    String titulo,
    String valor, {
    bool mostrarBotao = false,
  }) {
    const Color roxo = Color(0xFF6750A4);
    const Color lilas = Color(0xFFD8D6FF);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: lilas.withOpacity(0.35),
        borderRadius: BorderRadius.circular(12),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              color: roxo,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: Text(
                  valor,
                  style: const TextStyle(fontSize: 16),
                ),
              ),

              if (mostrarBotao)
                TextButton(
                  onPressed: _trocarSenha,
                  child: const Text(
                    'Alterar',
                    style: TextStyle(color: roxo),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }


Widget _secaoItens(BuildContext context, String titulo, List<Produto> itens) {
  const Color roxo = Color(0xFF6750A4);
  const Color lilas = Color(0xFFD8D6FF);

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: Text(
          titulo,
          style: const TextStyle(
            color: roxo,
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      const SizedBox(height: 15),

      Wrap(
        spacing: 15,
        runSpacing: 15,
        children: List.generate(itens.length, (index) {
          final item = itens[index];
          return GestureDetector(
            onTap: () async {
              // alunoNome vazio quer dizer que o item é da universidade
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => item.alunoNome.isEmpty
                      ? universidade.ProdutoPage(produto: item)
                      : alunos.ProdutoPage(produto: item),
                ),
              );
              _carregar();
            },
            child: Container(
              width: 90,
              height: 110,
              decoration: BoxDecoration(
                color: lilas.withOpacity(0.4),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: lilas),
                image: DecorationImage(
                  fit: BoxFit.cover,
                  image: item.imagem.startsWith('http')
                      ? NetworkImage(item.imagem)
                      : AssetImage(item.imagem),
                ),
              ),
            ),
          );
        }),
      ),
    ],
  );
}
}
