import 'package:flutter/material.dart';

import 'main.dart' show iniciarSupabase;
import 'PainelAdm/pages/login_admin_page.dart';
import 'PainelAdm/theme.dart';

// Painel da biblioteca: flutter run -t lib/main_admin.dart
Future<void> main() async {
  await iniciarSupabase();
  runApp(MaterialApp(
    title: 'UniLib - Painel',
    debugShowCheckedModeBanner: false,
    theme: AdminTheme.theme,
    home: const LoginAdminPage(),
  ));
}
