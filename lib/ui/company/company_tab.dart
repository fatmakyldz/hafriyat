// Ajan 5 — Şirket sekmesi (kasa, seviye, sıralama, ayarlar, dil). Giriş noktası sabit.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../kit/kit.dart';

class CompanyTabPage extends ConsumerWidget {
  const CompanyTabPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      const PanelLayout(main: SizedBox.expand(), panel: SizedBox.expand());
}
