// Ajan 5 — açılış ekranı → kabuk. MaterialApp'in home'u budur. Giriş noktası sabit.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../shell/app_shell.dart';

class AppEntry extends ConsumerWidget {
  const AppEntry({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => const AppShell();
}
