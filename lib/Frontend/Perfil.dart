

import 'package:flutter/material.dart';

class PerfilPage extends StatelessWidget {
  const PerfilPage({super.key});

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
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("$opcao selecionado"),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            itemBuilder: (context) => [
              _menuItem("Universidade", Icons.account_balance, roxo),
              _menuItem("Acervo Alunos", Icons.groups, roxo),
              _menuItem("Fórum", Icons.forum, roxo),
              _menuItem("Protocolo", Icons.description, roxo),
              _menuItem("Perfil", Icons.person, roxo),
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
              _campoPerfil('Nome', 'Nome do usuário'),

              _campoPerfil('Senha', '••••••••',
                  mostrarBotao: true),

              _campoPerfil('E-mail', 'usuario@email.com'),

              _campoPerfil('Matrícula', '000000'),

              const SizedBox(height: 25),

              // Itens pendentes
              _secaoItens(context, 'Itens Pendentes'),

              const SizedBox(height: 25),

              // Itens favoritados
              _secaoItens(context, 'Itens Favoritados'),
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
                  onPressed: () {},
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


Widget _secaoItens(BuildContext context, String titulo) {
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
        children: List.generate(3, (index) {
          return GestureDetector(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Detalhes do item em breve'),
                ),
              );
            },
            child: Container(
              width: 90,
              height: 110,
              decoration: BoxDecoration(
                color: lilas.withOpacity(0.4),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: lilas),
              ),
              child: const Icon(
                Icons.image,
                color: roxo,
                size: 35,
              ),
            ),
          );
        }),
      ),
    ],
  );
}
}
