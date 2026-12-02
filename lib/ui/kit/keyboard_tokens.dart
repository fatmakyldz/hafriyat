// Oyun içi klavye düzeni (Türkçe Q). Veri; metin değil.
abstract final class KeyboardTokens {
  static const rows = <List<String>>[
    ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'],
    ['q', 'w', 'e', 'r', 't', 'y', 'u', 'ı', 'o', 'p', 'ğ', 'ü'], // l10n-ok
    ['a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l', 'ş', 'i'], // l10n-ok
    ['z', 'x', 'c', 'v', 'b', 'n', 'm', 'ö', 'ç', '.', '&'], // l10n-ok
  ];

  /// Türkçe büyük harf: i → İ, ı → I.
  static String upper(String key) => switch (key) {
    'i' => 'İ', // l10n-ok
    'ı' => 'I', // l10n-ok
    _ => key.toUpperCase(),
  };

  static const keyHeight = 34.0;
  static const keyGap = 4.0;
  static const keyRadius = 6.0;
  static const keyText = 15.0;
  static const keyIcon = 18.0;
  static const actionFlex = 2;
  static const spaceFlex = 6;
  static const keyFlex = 1;
  static const previewText = 16.0;
  static const maxWidth = 760.0;
  static const padding = 8.0;
  static const space = ' ';
}
