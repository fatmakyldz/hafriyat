// Ajan 4 — İş Gücü sekmesinin giriş noktası (adı ve imzası sabit, lib/app bağlar).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../ui/kit/kit.dart';

class WorkforceTabPage extends ConsumerWidget {
  const WorkforceTabPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      const PanelLayout(main: SizedBox.expand(), panel: SizedBox.expand());
}
