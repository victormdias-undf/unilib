import 'package:flutter/material.dart';
import '../theme.dart';
import 'package:unilib/back_end/admin/admin_service.dart';
import 'package:unilib/back_end/core/alunos.dart';
import 'package:unilib/back_end/core/app_exception.dart';
import 'package:unilib/back_end/protocolo/protocolo_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _Protocolo {
  final String titulo;
  final String mensagem;
  final String aluno;
  final String data;
  final bool novo;
  const _Protocolo(this.titulo, this.mensagem, this.aluno, this.data, this.novo);
}

class ProtocolosPage extends StatefulWidget {
  const ProtocolosPage({super.key});

  @override
  State<ProtocolosPage> createState() => _ProtocolosPageState();
}

class _ProtocolosPageState extends State<ProtocolosPage> {
  int _selected = 0;

  List<_Protocolo> _protocolos = [];

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  // Para o admin, o RLS devolve os protocolos de todos os alunos.
  // "Novo" = enviado nas últimas 24 horas (a tabela não guarda se foi lido).
  Future<void> _carregar() async {
    try {
      final protocolos = await ProtocoloService().listarMeus();
      final nomes = await nomesDosAlunos(Supabase.instance.client);
      final ontem = DateTime.now().subtract(const Duration(hours: 24));
      if (!mounted) return;
      setState(() {
        _protocolos = [
          for (final p in protocolos)
            _Protocolo(
              p.titulo,
              p.descricao,
              nomes[p.autorId] ?? '',
              AdminService.formatarData(p.criadoEm.toIso8601String(), hora: true),
              p.criadoEm.isAfter(ontem),
            ),
        ];
      });
    } on AppException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.mensagem)));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Não foi possível carregar os protocolos.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Consulte os protocolos (mensagens) enviados pelos alunos para a biblioteca.',
            style: TextStyle(color: AdminTheme.textMuted),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth > 900;
                if (_protocolos.isEmpty) {
                  return const Center(child: Text('Nenhum protocolo recebido.'));
                }
                if (!wide) {
                  return _listOnly();
                }
                return Row(
                  children: [
                    SizedBox(width: 380, child: _listPane()),
                    const SizedBox(width: 16),
                    Expanded(child: _detailPane(_protocolos[_selected])),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _listOnly() {
    return ListView.separated(
      itemCount: _protocolos.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final p = _protocolos[i];
        return Card(
          child: ListTile(
            contentPadding: const EdgeInsets.all(14),
            leading: CircleAvatar(
              backgroundColor: AdminTheme.primaryLight,
              child: Text(p.aluno.substring(0, 1), style: const TextStyle(color: AdminTheme.primary, fontWeight: FontWeight.w700)),
            ),
            title: Row(
              children: [
                Expanded(child: Text(p.titulo, style: const TextStyle(fontWeight: FontWeight.w700))),
                if (p.novo) _badge('Novo', AdminTheme.primary),
              ],
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${p.aluno} · ${p.data}', style: const TextStyle(fontSize: 12, color: AdminTheme.textMuted)),
                  const SizedBox(height: 4),
                  Text(p.mensagem, maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            onTap: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.white,
              shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
              builder: (_) => Padding(padding: const EdgeInsets.all(20), child: _detailContent(p)),
            ),
          ),
        );
      },
    );
  }

  Widget _listPane() {
    return Card(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Expanded(child: Text('Caixa de protocolos', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
                _badge('${_protocolos.where((e) => e.novo).length} novos', AdminTheme.primary),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              itemCount: _protocolos.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final p = _protocolos[i];
                final selected = i == _selected;
                return InkWell(
                  onTap: () => setState(() => _selected = i),
                  child: Container(
                    color: selected ? AdminTheme.primaryLight.withOpacity(0.35) : null,
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                p.titulo,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontWeight: selected ? FontWeight.w700 : FontWeight.w600, color: AdminTheme.text),
                              ),
                            ),
                            if (p.novo) _badge('Novo', AdminTheme.primary),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(p.aluno, style: const TextStyle(fontSize: 12, color: AdminTheme.textMuted)),
                        const SizedBox(height: 2),
                        Text(p.mensagem, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: AdminTheme.text)),
                        const SizedBox(height: 4),
                        Text(p.data, style: const TextStyle(fontSize: 11, color: AdminTheme.textMuted)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailPane(_Protocolo p) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: _detailContent(p),
      ),
    );
  }

  Widget _detailContent(_Protocolo p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: AdminTheme.primaryLight,
              child: Text(p.aluno.substring(0, 1), style: const TextStyle(color: AdminTheme.primary, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.aluno, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  Text(p.data, style: const TextStyle(color: AdminTheme.textMuted, fontSize: 12)),
                ],
              ),
            ),
            if (p.novo) _badge('Novo', AdminTheme.primary),
          ],
        ),
        const SizedBox(height: 18),
        Text(p.titulo, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AdminTheme.text)),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AdminTheme.surfaceAlt, borderRadius: BorderRadius.circular(12)),
          child: Text(p.mensagem, style: const TextStyle(fontSize: 15, height: 1.5, color: AdminTheme.text)),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.reply_outlined),
              label: const Text('Responder (visual)'),
            ),
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.mark_email_read_outlined),
              label: const Text('Marcar como lido'),
            ),
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.archive_outlined),
              label: const Text('Arquivar'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(999)),
      child: Text(text, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }
}
