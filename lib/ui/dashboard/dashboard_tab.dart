// Ajan 5 — Merkez (dashboard) sekmesinin giriş noktası (Bölüm 16.1). Adı ve imzası sabit.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../kit/kit.dart';

class DashboardTabPage extends ConsumerWidget {
  const DashboardTabPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      const PanelLayout(main: SizedBox.expand(), panel: SizedBox.expand());
}
