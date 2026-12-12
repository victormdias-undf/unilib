
import 'package:flutter/material.dart';

import 'Catalog/BibliotecaUniversidade/Catalog.dart';
import 'Catalog/biblioAlunos/CatalogAlunos.dart';
import 'Perfil.dart';
import 'Forum.dart';
import 'Login.dart';
import 'package:unilib/back_end/auth/auth_service.dart';
import 'package:unilib/back_end/core/app_exception.dart';
import 'package:unilib/back_end/protocolo/protocolo_service.dart';

const Color primaryColor = Color(0xFFD8D6FF);
const Color secondaryColor = Color(0xFF6650A4);

// MENU DE NAVEGAÇÃO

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
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const ProtocoloPage(),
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

Widget _menuProtocolo(BuildContext context) {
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

// TELA DE PEDIDO

class ProtocoloPage extends StatefulWidget {
  const ProtocoloPage({super.key});

  @override
  State<ProtocoloPage> createState() => _ProtocoloPageState();
}

class _ProtocoloPageState extends State<ProtocoloPage> {
  final TextEditingController tituloController =
      TextEditingController();

  final TextEditingController descricaoController =
      TextEditingController();

  @override
  void dispose() {
    tituloController.dispose();
    descricaoController.dispose();
    super.dispose();
  }

  Future<void> fazerPedido() async {
    if (tituloController.text.trim().isEmpty ||
        descricaoController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preencha o título e a descrição.'),
        ),
      );
      return;
    }

    try {
      await ProtocoloService().enviar(
        titulo: tituloController.text,
        descricao: descricaoController.text,
      );
    } on AppException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.mensagem)),
      );
      return;
    }

    if (!mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          content: const Text(
            'Seu Pedido foi concluído com sucesso!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 25,
              fontStyle: FontStyle.italic,
              color: Colors.black87,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                'Ok',
                style: TextStyle(
                  fontSize: 23,
                  color: secondaryColor,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const BibliotecaPage(),
      ),
      (route) => false,
    );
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
          _menuProtocolo(context),
          const SizedBox(width: 15),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 12,
              ),
              child: const Text(
                'Pedir Item',
                style: TextStyle(
                  fontSize: 27,
                  color: Colors.black87,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                children: [
                  TextField(
                    controller: tituloController,
                    decoration: InputDecoration(
                      hintText: 'Título',
                      hintStyle: const TextStyle(
                        fontSize: 23,
                        fontStyle: FontStyle.italic,
                        color: Colors.grey,
                      ),
                      filled: true,
                      fillColor: primaryColor.withOpacity(0.45),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.all(18),
                    ),
                  ),

                  const SizedBox(height: 12),

                  TextField(
                    controller: descricaoController,
                    minLines: 8,
                    maxLines: 12,
                    decoration: InputDecoration(
                      hintText: 'Descrição...',
                      hintStyle: const TextStyle(
                        fontSize: 23,
                        fontStyle: FontStyle.italic,
                        color: Colors.grey,
                      ),
                      filled: true,
                      fillColor: primaryColor.withOpacity(0.45),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.all(18),
                    ),
                  ),

                  SizedBox(
                    width: double.infinity,
                    height: 65,
                    child: ElevatedButton(
                      onPressed: fazerPedido,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.black87,
                        elevation: 1,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            bottom: Radius.circular(25),
                          ),
                        ),
                      ),
                      child: const Text(
                        'Fazer Pedido',
                        style: TextStyle(fontSize: 25),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
