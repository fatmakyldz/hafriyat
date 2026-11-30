// Ajan 5 — yatay kabuk: üst şerit + sekme içeriği + alt simge menüsü. Ajan 0 tohumu.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(currentTabProvider);
    final pages = ref.watch(shellPagesProvider);
    return Scaffold(
      body: SafeArea(child: Builder(builder: pages[tab]!)),
    );
  }
}
