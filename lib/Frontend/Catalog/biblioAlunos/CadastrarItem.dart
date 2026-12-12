import 'package:flutter/material.dart';
import 'package:unilib/back_end/core/app_exception.dart';
import 'package:unilib/back_end/produto/produto_service.dart';

/// Aluno coloca um item seu no acervo
class CadastrarItemPage extends StatefulWidget {
  const CadastrarItemPage({super.key});

  @override
  State<CadastrarItemPage> createState() => _CadastrarItemPageState();
}

class _CadastrarItemPageState extends State<CadastrarItemPage> {
  static const Color primaryColor = Color(0xFFD8D6FF);
  static const Color secondaryColor = Color(0xFF6650A4);

  // Mesmas categorias que aparecem no Acervo dos alunos
  static const _tipos = {
    'livro': 'Livros',
    'eletronico': 'Eletrônicos',
    'itens_gerais': 'Itens Gerais',
  };
  static const _estados = {
    'bom': 'Bom estado',
    'mediano': 'Estado mediano',
    'pessimo': 'Péssimo estado',
  };

  final nomeController = TextEditingController();
  final descricaoController = TextEditingController();
  String _tipo = 'livro';
  String _estado = 'bom';
  bool _salvando = false;

  Future<void> salvar() async {
    setState(() => _salvando = true);
    try {
      await ProdutoService().cadastrarNoAcervo(
        nome: nomeController.text,
        tipo: _tipo,
        estado: _estado,
        descricao: descricaoController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Item cadastrado no acervo!")));
      Navigator.pop(context, true);
    } on AppException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.mensagem)));
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  void dispose() {
    nomeController.dispose();
    descricaoController.dispose();
    super.dispose();
  }

  InputDecoration _decoracao(String label, [String? hint]) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: primaryColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: secondaryColor),
        title: const Text(
          "Cadastrar item",
          style: TextStyle(fontSize: 30, fontWeight: FontWeight.w500, color: secondaryColor, fontFamily: "Irish"),
        ),
      ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(context).padding.bottom),
        child: Column(
          children: [
            const Text(
              "Empreste um item seu para outros alunos!",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 20),
            TextField(controller: nomeController, decoration: _decoracao("Nome do item", "Ex.: Cálculo Volume 1")),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _tipo,
              decoration: _decoracao("Categoria"),
              items: _tipos.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
              onChanged: (v) => setState(() => _tipo = v ?? _tipo),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _estado,
              decoration: _decoracao("Estado"),
              items: _estados.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
              onChanged: (v) => setState(() => _estado = v ?? _estado),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descricaoController,
              maxLines: 4,
              decoration: _decoracao("Descrição", "Conte detalhes do item"),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 250,
              height: 50,
              child: ElevatedButton(
                onPressed: _salvando ? null : salvar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: secondaryColor,
                  disabledBackgroundColor: const Color.fromRGBO(126, 115, 159, 1),
                  disabledForegroundColor: Colors.white,
                ),
                child: Text(
                  _salvando ? "Salvando..." : "Cadastrar item",
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
