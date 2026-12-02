import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/l10n/app_localizations.dart';
import 'package:hafriyat_patronu/ui/kit/kit.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('oyun içi klavye: Türkçe büyük harf, boşluk, silme, sınır', (
    tester,
  ) async {
    final controller = TextEditingController();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('tr'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: Scaffold(
          body: GameKeyboard(controller: controller, maxLength: 6),
        ),
      ),
    );
    await tester.tap(find.text('İ')); // ilk harf otomatik büyük
    await tester.pump();
    await tester.tap(find.text('ş'));
    await tester.pump();
    await tester.tap(find.text('boşluk'));
    await tester.pump();
    await tester.tap(find.text('I'));
    await tester.pump();
    expect(controller.text, 'İş I');
    await tester.tap(find.byIcon(Icons.backspace_outlined));
    await tester.pump();
    expect(controller.text, 'İş ');
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.text(i == 0 ? 'A' : 'a'));
      await tester.pump();
    }
    expect(controller.text.length, 6);
  });
}
